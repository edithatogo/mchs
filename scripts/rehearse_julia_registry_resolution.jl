# A disposable registry with only the two package versions; never modify General.
using Pkg
using TOML
using UUIDs

const NAME = "NationalWeightedActivityUnitWrapper"
const PACKAGE_UUID = UUID("58dad789-f56a-4ab3-a66f-c15139bf9cbe")
const REGISTRY_UUID = UUID("ddfd5d84-b8ac-4faa-96b0-b3d9658d7155")
const OLD_TREE = "bb22d4bd44689549064bd441092fd540b5d852cf"

function write_toml(path, data)
    open(path, "w") do io
        TOML.print(io, data; sorted=true)
    end
end

function main(args)
    length(args) == 6 || error("expected route, scratch, donor, fresh clone, candidate tree, receipt")
    route, scratch, donor, fresh, candidate_tree, receipt = args
    route in ("original", "relocated_old", "relocated_candidate", "restored_original") ||
        error("unknown route")
    @assert get(ENV, "JULIA_PKG_SERVER", "unset") == ""
    @assert occursin(r"^[0-9a-f]{40}$", candidate_tree)
    relocated = startswith(route, "relocated_")
    candidate = route == "relocated_candidate"
    version = candidate ? v"0.2.0" : v"0.1.0"
    expected_tree = candidate ? candidate_tree : OLD_TREE
    registry = joinpath(scratch, "registry")
    package_path = joinpath("N", NAME)
    package_dir = joinpath(registry, package_path)
    mkpath(package_dir)
    # Only local Git sources; General is neither read nor written by Pkg here.
    repo = "file://" * realpath(relocated ? fresh : donor)
    registry_data = Dict(
        "name" => "NwauHistoryRehearsal", "uuid" => string(REGISTRY_UUID),
        "repo" => "file://" * registry,
        "description" => "Disposable synthetic registry; not for distribution",
        "packages" => Dict(string(PACKAGE_UUID) => Dict("name" => NAME, "path" => package_path)),
    )
    package = Dict("name" => NAME, "uuid" => string(PACKAGE_UUID), "repo" => repo)
    versions = Dict("0.1.0" => Dict("git-tree-sha1" => OLD_TREE))
    compat = Dict("0.1" => Dict("julia" => "1.10.0 - 1"))
    if relocated
        package["subdir"] = "julia-binding"
        versions["0.2.0"] = Dict("git-tree-sha1" => candidate_tree)
        compat["0.2"] = Dict("julia" => "1.11.0 - 1", "Downloads" => "1")
        write_toml(joinpath(package_dir, "Deps.toml"), Dict("0.2" => Dict(
            "Downloads" => "f43a241f-c20a-4ad4-852c-f6b1247861c6",
            "Libdl" => "8f399da3-3557-5675-b5ff-fb832c97cbdb",
        )))
    end
    write_toml(joinpath(registry, "Registry.toml"), registry_data)
    write_toml(joinpath(package_dir, "Package.toml"), package)
    write_toml(joinpath(package_dir, "Versions.toml"), versions)
    write_toml(joinpath(package_dir, "Compat.toml"), compat)

    Pkg.activate(joinpath(scratch, "project"))
    Pkg.Registry.add(Pkg.RegistrySpec(path=registry))
    Pkg.add(Pkg.PackageSpec(name=NAME, uuid=PACKAGE_UUID, version=version))
    entry = only(TOML.parsefile(joinpath(scratch, "project", "Manifest.toml"))["deps"][NAME])
    @assert entry["uuid"] == string(PACKAGE_UUID)
    @assert entry["version"] == string(version)
    @assert entry["git-tree-sha1"] == expected_tree
    @assert !haskey(entry, "path") && !haskey(entry, "repo-url")
    info = Pkg.dependencies()[PACKAGE_UUID]
    relative_source = relpath(realpath(info.source), realpath(joinpath(scratch, "depot", "packages")))
    @assert !isabspath(relative_source) && relative_source != "." && first(splitpath(relative_source)) != ".."
    package_module = Base.require(Base.PkgId(PACKAGE_UUID, NAME))
    @assert Base.pkgversion(package_module) == version
    write_toml(receipt, Dict(
        "route" => route, "uuid" => string(PACKAGE_UUID), "version" => string(version),
        "git_tree_sha1" => expected_tree, "package_server_disabled" => true,
        "isolated_depot" => true, "load_passed" => true,
        "registry_mutation" => false, "actual_history_import" => false,
        "migration_accepted" => false,
    ))
end

main(ARGS)
