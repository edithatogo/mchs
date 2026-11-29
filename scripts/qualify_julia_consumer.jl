#!/usr/bin/env julia
# Installed-package evidence, using only synthetic CSV/process fixtures.
#
# julia --startup-file=no scripts/qualify_julia_consumer.jl registered RECEIPT.toml
# julia --startup-file=no scripts/qualify_julia_consumer.jl nwaucore RECEIPT.toml URL SHA TREE
# LIBNWAU_C_ABI_PATH=/path/to/library NWAU_NATIVE_SOURCE_REV=SHA NWAU_NATIVE_SHA256=HASH julia --startup-file=no \
#   scripts/qualify_julia_consumer.jl candidate RECEIPT.toml URL SHA SUBDIR_TREE
#
# Candidate mode first qualifies registered 0.1.0, then tests the candidate and
# restores the disposable baseline's exact Project/Manifest in a fresh process.
# A successful run records the declared contracts; it does not approve migration
# of real consumers or erase the intentionally observed API differences.

using Pkg
using SHA
using TOML
using Test
using UUIDs

const REGISTERED_NAME = "NationalWeightedActivityUnitWrapper"
const REGISTERED_UUID = UUID("58dad789-f56a-4ab3-a66f-c15139bf9cbe")
const REGISTERED_TREE = "bb22d4bd44689549064bd441092fd540b5d852cf"
const CANDIDATE_VERSION = "0.2.0"
const OLD_UUID = UUID("69dd8659-98b3-47a3-b428-c6dad20e2275")

function save_receipt(path, data)
    mkpath(dirname(path))
    open(path, "w") do io
        TOML.print(io, data; sorted=true)
    end
end

function contract_worker(package, mode, receipt_path)
    name = mode == "nwaucore" ? "NwauCore" : REGISTERED_NAME
    candidate = mode == "candidate"
    fixture = ENV["NWAU_PYTHON"]
    module_name = ENV["NWAU_MODULE"]
    mktempdir(pwd(); prefix="synthetic cases ") do fixtures
        input = joinpath(fixtures, "input with spaces.csv")
        failed_input = joinpath(fixtures, "failure.csv")
        params = joinpath(fixtures, "parameters with spaces")
        mkpath(params)
        write(input, "case_id,value\nsynthetic,2\n")
        cp(input, failed_input)
        options = candidate ? (; adapter=package.CliFileAdapter(python=fixture, cli_module=module_name)) :
                              (; python=fixture, cli_module=module_name)
        function invoke(command, path, output; extra...)
            withenv("NWAU_EXPECTED_COMMAND" => command) do
                package.calculate(
                    command; input_csv=path, output_csv=output, year=2025,
                    params_dir=params, options..., extra...,
                )
            end
        end

        @testset "installed $name $mode contract" begin
            for command in ("acute", "ed", "non-admitted")
                output = joinpath(fixtures, "nested output", "$command output.csv")
                result = invoke(command, input, output)
                @test read(output, String) == read(input, String)
                if candidate
                    @test result isa package.CalculationResult
                    @test result.success && result.exit_code == 0
                    @test result.output_csv == output
                    @test occursin("synthetic success", result.stdout)
                    @test occursin("synthetic diagnostic", result.stderr)
                else
                    @test result isa String
                    @test result == output
                end
            end
            @test_throws ArgumentError invoke("acute", joinpath(fixtures, "absent.csv"), joinpath(fixtures, "missing.csv"))
            failed_output = joinpath(fixtures, "failed output.csv")
            if candidate
                @test_throws ErrorException invoke("acute", failed_input, failed_output)
                result = invoke("acute", failed_input, failed_output; check=false)
                @test !result.success && result.exit_code == 23
                @test occursin("synthetic failure", result.stderr)
                @test_throws ArgumentError invoke("custom", input, joinpath(fixtures, "custom.csv"))
                @test_throws MethodError package.calculate(
                    "acute"; input_csv=input, python=fixture, cli_module=module_name,
                )
            else
                @test_throws Base.ProcessFailedException invoke("acute", failed_input, failed_output)
                @test invoke("custom", input, joinpath(fixtures, "custom.csv")) isa String
            end
            @test !isfile(failed_output)
        end

        # Legacy routes retain their observed behavior. The candidate must honor
        # the fresh process environment after separate strict precompilation.
        argv = package._build_argv("acute"; input_csv=input, output_csv=joinpath(fixtures, "environment.csv"))
        environment_refresh = argv[1] == fixture && argv[3] == module_name
        if candidate
            @testset "candidate runtime defaults after precompilation" begin
                @test environment_refresh
                output = joinpath(fixtures, "runtime default output.csv")
                result = withenv("NWAU_EXPECTED_COMMAND" => "acute") do
                    package.calculate("acute"; input_csv=input, output_csv=output,
                                      year=2025, params_dir=params)
                end
                @test result.success
                @test result.command[1] == fixture && result.command[3] == module_name
                @test read(output, String) == read(input, String)
            end
        end
        save_receipt(receipt_path, Dict(
            "synthetic_cli_checks" => "passed",
            "environment_override_after_precompile" => environment_refresh,
            "return_contract" => candidate ? "CalculationResult" : "String",
            "keyword_contract" => candidate ? "adapter" : "python,cli_module",
            "generic_commands" => candidate ? "allowlist" : "forwarded",
            "failure_contract" => candidate ? "ErrorException/check=false" : "ProcessFailedException",
            "source_file_sha256" => bytes2hex(sha256(read(pathof(package)))),
        ))
    end
end

function prepare_fixtures(scratch)
    python = get(ENV, "NWAU_TEST_PYTHON", something(Sys.which("python3"), Sys.which("python"), ""))
    isempty(python) && error("Python interpreter required for synthetic CLI fixture")
    module_root = joinpath(scratch, "python modules")
    module_dir = joinpath(module_root, "synthetic")
    mkpath(module_dir)
    fixture = joinpath(@__DIR__, "..", "julia-binding", "test", "fixtures", "cli_boundary.py")
    write(joinpath(module_dir, "__init__.py"), "")
    for name in ("before", "after")
        cp(fixture, joinpath(module_dir, name * ".py"))
    end
    ENV["PYTHONPATH"] = module_root
    ENV["PYTHONNOUSERSITE"] = "1"
    ENV["PYTHONDONTWRITEBYTECODE"] = "1"
    # Distinct actual interpreter paths, including spaces, without shell shims.
    # --without-pip avoids network or package installation in either venv.
    function create_interpreter(name)
        dir = joinpath(scratch, name)
        run(Cmd([python, "-m", "venv", "--without-pip", dir]))
        exe = Sys.iswindows() ? joinpath(dir, "Scripts", "python.exe") : joinpath(dir, "bin", "python")
        isfile(exe) || error("synthetic interpreter missing: $exe")
        return exe
    end
    return create_interpreter("before precompile"), create_interpreter("after precompile")
end

function installed_evidence(mode, project, depot, expected_tree, script, after_fixture)
    name = mode == "nwaucore" ? "NwauCore" : REGISTERED_NAME
    uuid = mode == "nwaucore" ? OLD_UUID : REGISTERED_UUID
    entry = only(TOML.parsefile(joinpath(project, "Manifest.toml"))["deps"][name])
    info = Pkg.dependencies()[uuid]
    @assert entry["uuid"] == string(uuid)
    @assert entry["version"] == (mode == "candidate" ? CANDIDATE_VERSION : "0.1.0")
    @assert entry["git-tree-sha1"] == expected_tree
    @assert !haskey(entry, "path") && !info.is_tracking_path
    relative_source = relpath(realpath(info.source), realpath(joinpath(depot, "packages")))
    @assert !isabspath(relative_source) && relative_source != "." && first(splitpath(relative_source)) != ".."
    Pkg.precompile(; strict=true)
    ENV["NWAU_PYTHON"] = after_fixture
    ENV["NWAU_MODULE"] = "synthetic.after"
    Pkg.test(name; allow_reresolve=false, julia_args=["--startup-file=no"])
    worker_receipt = joinpath(project, "$mode-contract.toml")
    command = `$(Base.julia_cmd()) --startup-file=no --project=$project $script --worker $mode $worker_receipt`
    run(Cmd(command; dir=project))
    return merge(TOML.parsefile(worker_receipt), Dict(
        "package" => name,
        "uuid" => string(uuid),
        "version" => entry["version"],
        "git_tree_sha1" => entry["git-tree-sha1"],
        "manifest_entry" => entry,
        "installed_under_disposable_depot" => true,
        "pkg_test" => "passed",
    ))
end

function main(args)
    length(args) in (2, 5) || error("usage: registered RECEIPT | (nwaucore|candidate) RECEIPT URL SHA TREE")
    mode, receipt_path = args[1], abspath(args[2])
    mode in ("registered", "nwaucore", "candidate") || error("unknown route: $mode")
    length(args) == (mode == "registered" ? 2 : 5) || error("wrong argument count for $mode")
    script = abspath(@__FILE__)
    source = mode == "registered" ? "General" : (isdir(args[3]) ? abspath(args[3]) : args[3])
    revision = mode == "registered" ? "0.1.0" : args[4]
    expected_tree = mode == "registered" ? REGISTERED_TREE : args[5]
    occursin(r"^[0-9a-f]{40}$", expected_tree) || error("TREE must be an exact Git tree SHA")
    mode == "registered" || occursin(r"^[0-9a-f]{40}$", revision) || error("SHA must be an immutable commit")
    library = mode == "candidate" ? realpath(ENV["LIBNWAU_C_ABI_PATH"]) : ""
    if mode == "candidate"
        native_revision = get(ENV, "NWAU_NATIVE_SOURCE_REV", "")
        occursin(r"^[0-9a-f]{40}$", native_revision) || error("NWAU_NATIVE_SOURCE_REV must be an exact commit SHA")
        native_revision == revision || error("native library and installed candidate must identify the same source revision")
    end
    receipt = Dict{String,Any}(
        "mode" => mode, "julia_version" => string(VERSION), "platform" => Sys.MACHINE,
        "source" => source, "revision" => revision, "expected_tree" => expected_tree,
        "fixture_kind" => "synthetic", "migration_accepted" => false,
        "scope" => "installed package contracts; real-consumer migration and native distribution remain separate",
        "status" => "started",
    )
    try
        mktempdir(; prefix="nwau-installed-consumer-") do scratch
            depot, project = joinpath(scratch, "depot"), joinpath(scratch, "consumer")
            mkpath(depot)
            mkpath(project)
            empty!(DEPOT_PATH)
            push!(DEPOT_PATH, depot)
            # Keep Julia's bundled stdlib caches, while excluding the user depot.
            append!(DEPOT_PATH, [normpath(Sys.BINDIR, "..", "local", "share", "julia"),
                                 normpath(Sys.BINDIR, "..", "share", "julia")])
            separator = Sys.iswindows() ? ";" : ":"
            ENV["JULIA_DEPOT_PATH"] = depot * separator
            ENV["JULIA_LOAD_PATH"] = "@" * separator * "@stdlib"
            before_fixture, after_fixture = prepare_fixtures(scratch)
            ENV["NWAU_PYTHON"], ENV["NWAU_MODULE"] = before_fixture, "synthetic.before"
            if mode == "candidate"
                installed_library = joinpath(scratch, basename(library))
                cp(library, installed_library)
                ENV["LIBNWAU_C_ABI_PATH"] = installed_library
                native_hash = bytes2hex(sha256(read(installed_library)))
                expected_hash = get(ENV, "NWAU_NATIVE_SHA256", "")
                occursin(r"^[0-9a-f]{64}$", expected_hash) || error("NWAU_NATIVE_SHA256 must be an exact binary SHA-256")
                native_hash == expected_hash || error("native artifact digest mismatch")
                receipt["native_library_sha256"] = native_hash
                receipt["native_expected_sha256_verified"] = true
                receipt["native_library_outside_checkout"] = true
                receipt["native_build_revision"] = ENV["NWAU_NATIVE_SOURCE_REV"]
            end
            cd(project) do
                Pkg.activate(project)
                Pkg.Registry.add("General")
                if mode == "registered"
                    Pkg.add(PackageSpec(name=REGISTERED_NAME, uuid=REGISTERED_UUID, version=v"0.1.0"))
                elseif mode == "candidate"
                    Pkg.add(PackageSpec(name=REGISTERED_NAME, uuid=REGISTERED_UUID, version=v"0.1.0"))
                    receipt["baseline"] = installed_evidence("registered", project, depot, REGISTERED_TREE, script, after_fixture)
                    project_snapshot = read(joinpath(project, "Project.toml"))
                    manifest_snapshot = read(joinpath(project, "Manifest.toml"))
                    ENV["NWAU_PYTHON"], ENV["NWAU_MODULE"] = before_fixture, "synthetic.before"
                    Pkg.add(PackageSpec(url=source, rev=revision, subdir="julia-binding"))
                else
                    Pkg.add(PackageSpec(url=source, rev=revision))
                end
                receipt["installed"] = installed_evidence(mode, project, depot, expected_tree, script, after_fixture)
                if mode != "registered"
                    @assert receipt["installed"]["manifest_entry"]["repo-rev"] == revision
                end
                if mode == "candidate"
                    ENV["NWAU_PYTHON"], ENV["NWAU_MODULE"] = before_fixture, "synthetic.before"
                    write(joinpath(project, "Project.toml"), project_snapshot)
                    write(joinpath(project, "Manifest.toml"), manifest_snapshot)
                    Pkg.instantiate()
                    @assert read(joinpath(project, "Project.toml")) == project_snapshot
                    @assert read(joinpath(project, "Manifest.toml")) == manifest_snapshot
                    restored = installed_evidence("registered", project, depot, REGISTERED_TREE, script, after_fixture)
                    @assert read(joinpath(project, "Project.toml")) == project_snapshot
                    @assert read(joinpath(project, "Manifest.toml")) == manifest_snapshot
                    @assert !haskey(restored["manifest_entry"], "repo-url")
                    receipt["rollback_exact_environment"] = merge(restored, Dict(
                        "project_sha256" => bytes2hex(sha256(project_snapshot)),
                        "manifest_sha256" => bytes2hex(sha256(manifest_snapshot)),
                        "project_and_manifest_bytes_restored" => true,
                    ))
                end
            end
        end
        receipt["status"] = "declared_contracts_passed"
    catch failure
        receipt["status"] = "failed"
        receipt["failure"] = sprint(showerror, failure)
        rethrow()
    finally
        save_receipt(receipt_path, receipt)
    end
end

if !isempty(ARGS) && ARGS[1] == "--worker"
    length(ARGS) == 3 || error("internal worker arguments are invalid")
    worker_name = ARGS[2] == "nwaucore" ? "NwauCore" : REGISTERED_NAME
    worker_uuid = ARGS[2] == "nwaucore" ? OLD_UUID : REGISTERED_UUID
    worker_package = Base.require(Base.PkgId(worker_uuid, worker_name))
    Base.invokelatest(contract_worker, worker_package, ARGS[2], abspath(ARGS[3]))
else
    main(ARGS)
end
