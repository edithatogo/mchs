using Test
using NationalWeightedActivityUnitWrapper

@testset "command assembly" begin
    adapter = CliFileAdapter(python = "python", cli_module = "nwau_py.cli.main")
    argv = NationalWeightedActivityUnitWrapper._build_argv(
        "acute";
        input_csv = "input.csv",
        output_csv = "output.csv",
        year = 2025,
        params_dir = "archive/sas/2025",
        adapter = adapter,
    )

    @test argv == [
        "python",
        "-m",
        "nwau_py.cli.main",
        "acute",
        "input.csv",
        "--output",
        "output.csv",
        "--params",
        "archive/sas/2025",
        "--year",
        "2025",
    ]
end

@testset "CLI defaults resolve at adapter construction" begin
    withenv("NWAU_PYTHON" => "first interpreter", "NWAU_MODULE" => "first.module") do
        first = CliFileAdapter()
        @test (first.python, first.cli_module) == ("first interpreter", "first.module")
        withenv("NWAU_PYTHON" => "second interpreter", "NWAU_MODULE" => "second.module") do
            second = CliFileAdapter()
            @test (second.python, second.cli_module) == ("second interpreter", "second.module")
            @test (first.python, first.cli_module) == ("first interpreter", "first.module")
            explicit = CliFileAdapter(python="explicit", cli_module="explicit.module")
            @test (explicit.python, explicit.cli_module) == ("explicit", "explicit.module")
            @test CliFileAdapter(python="explicit").cli_module == "second.module"
            @test CliFileAdapter(cli_module="explicit.module").python == "second interpreter"
        end
    end
    withenv("NWAU_PYTHON" => nothing, "NWAU_MODULE" => nothing) do
        fallback = CliFileAdapter()
        @test (fallback.python, fallback.cli_module) == ("python3", "nwau_py.cli.main")
    end
end

@testset "contract command assembly" begin
    adapter = CliFileAdapter(python = "python", cli_module = "nwau_py.cli.main")
    @test NationalWeightedActivityUnitWrapper._build_contract_argv(adapter) == [
        "python",
        "-m",
        "nwau_py.cli.main",
        "interop",
        "contract",
    ]
end

@testset "missing input guard" begin
    @test_throws ArgumentError calculate(
        "acute";
        input_csv = "does-not-exist.csv",
        output_csv = "out.csv",
    )
end

@testset "unsupported command guard" begin
    @test_throws ArgumentError NationalWeightedActivityUnitWrapper._build_argv(
        "made-up";
        input_csv = "input.csv",
        output_csv = "output.csv",
    )
end

@testset "cli result captures success and diagnostics" begin
    python = get(ENV, "NWAU_TEST_PYTHON", something(Sys.which("python3"), Sys.which("python"), ""))
    isempty(python) && error("Python interpreter required for synthetic CLI fixture")
    fixture_dir = joinpath(@__DIR__, "fixtures")
    mktempdir(; prefix="cli fixture ") do scratch
        input_csv = joinpath(scratch, "input with spaces.csv")
        output_csv = joinpath(scratch, "output with spaces.csv")
        write(input_csv, "case_id,value\n1,2\n")
        adapter = CliFileAdapter(python=python, cli_module="cli_boundary")
        result = withenv("PYTHONPATH" => fixture_dir,
                         "PYTHONNOUSERSITE" => "1",
                         "PYTHONDONTWRITEBYTECODE" => "1",
                         "NWAU_EXPECTED_COMMAND" => "acute") do
            calculate("acute"; input_csv=input_csv, output_csv=output_csv, adapter=adapter)
        end
        @test result isa CalculationResult
        @test result.success
        @test result.exit_code == 0
        @test result.output_csv == output_csv
        @test isfile(output_csv)
        @test read(output_csv, String) == read(input_csv, String)
        @test occursin("synthetic success", result.stdout)
        @test occursin("synthetic diagnostic", result.stderr)
    end
end

@testset "service request guard" begin
    adapter = ServiceAdapter("http://127.0.0.1:1")
    @test_throws ArgumentError execute_service_request(
        adapter;
        request_json = "does-not-exist.json",
    )
end

@testset "c-abi acute calculation" begin
    input = NwauAbiEpisodeInput(
        NwauAbiStringView("801A"),
        10.0,
        0.0,
        0.0,
        0,
        0,
        0,
        0,
    )
    ref = NwauAbiReferenceRow(
        NwauAbiStringView("801A"),
        8.0,
        35.0,
        1.0,
        0,
        0,
        0.8654,
        0.2885,
        9.2472,
        0.2642,
        0.0,
    )
    adj = NwauAbiAdjustmentFactors(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    out = calculate_acute_c_abi(input, ref, adj)
    @test out.error_code == 0
    @test isapprox(out.nwau25, 9.2472; atol=1e-4)
end

@testset "c-abi emergency department calculation" begin
    input = NwauAbiEdInput(
        NwauAbiStringView("E0110A"),
        UInt32(3),
        UInt32(1),
        UInt32(2),
        UInt32(2),
        UInt32(0),
        0.0,
        0.0,
        0.0,
    )
    ref = NwauAbiEdReferenceRow(
        NwauAbiStringView("E0110A"),
        0.2837,
    )
    out = calculate_ed_c_abi(input, ref)
    @test out.error_code == 0
    @test isapprox(out.nwau, 0.2837; atol=1e-4)
end

@testset "c-abi mental health admitted calculation" begin
    input = NwauAbiMhInput(
        NwauAbiStringView("101A"),
        5.0,
        UInt8(0),
        UInt8(0),
        UInt8(1),
        0.0,
        0.0,
        1.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        UInt32(0),
    )
    ref = NwauAbiMhAdmittedReferenceRow(
        NwauAbiStringView("101A"),
        UInt32(1),
        2.0,
        10.0,
        0.5,
        0.1,
        1.2345,
        0.08,
    )
    out = calculate_mh_c_abi(input, ref)
    @test out.error_code == 0
    @test isapprox(out.nwau, 1.2345; atol=1e-4)
end

@testset "c-abi outpatients calculation" begin
    input = NwauAbiOutpatientInput(
        NwauAbiStringView("10.01"),
        UInt32(1),
        UInt8(0),
        UInt8(0),
        UInt8(1),
        0.0,
        1.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
    )
    ref = NwauAbiOutpatientReferenceRow(
        NwauAbiStringView("10.01"),
        0.1742,
        1.0,
    )
    out = calculate_outpatients_c_abi(input, ref)
    @test out.error_code == 0
    @test isapprox(out.nwau, 0.1742; atol=1e-4)
end

@testset "c-abi subacute calculation" begin
    input = NwauAbiSubacuteInput(
        NwauAbiStringView("5AA1"),
        10.0,
        UInt8(0),
        UInt8(0),
        UInt8(1),
        65.0,
        UInt8(1),
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        UInt32(0),
    )
    ref = NwauAbiSubacuteReferenceRow(
        NwauAbiStringView("5AA1"),
        UInt8(0),
        3.0,
        20.0,
        0.2,
        0.05,
        1.854,
        0.09,
    )
    out = calculate_subacute_c_abi(input, ref)
    @test out.error_code == 0
    @test isapprox(out.nwau, 1.854; atol=1e-4)
end

@testset "c-abi batch tabular evaluation" begin
    # ED batch table
    ed_table = (
        code = ["E0110A", "E0110B"],
        price_weight = [0.2837, 0.1542],
        classification_option = [3, 3],
        eligibility_option = [1, 1],
        compensable_status = [2, 2],
        dva_status = [2, 2],
    )
    original_ed_table = deepcopy(ed_table)
    ed_nwau = calculate_batch_c_abi(:ed, ed_table)
    @test length(ed_nwau) == 2
    @test isapprox(ed_nwau[1], 0.2837; atol=1e-4)
    @test isapprox(ed_nwau[2], 0.1542; atol=1e-4)

    @testset "ED batch metamorphic relations" begin
        # These are independent, eligible synthetic rows with fixed reference
        # weights. Reorder every column together, not the reference alone.
        take_rows(indices) = (
            code = ed_table.code[indices],
            price_weight = ed_table.price_weight[indices],
            classification_option = ed_table.classification_option[indices],
            eligibility_option = ed_table.eligibility_option[indices],
            compensable_status = ed_table.compensable_status[indices],
            dva_status = ed_table.dva_status[indices],
        )
        permutation = [2, 1]
        @test calculate_batch_c_abi(:ed, take_rows(permutation)) ≈ ed_nwau[permutation]
        first_batch = calculate_batch_c_abi(:ed, take_rows([1]))
        second_batch = calculate_batch_c_abi(:ed, take_rows([2]))
        @test vcat(first_batch, second_batch) ≈ ed_nwau
        repeated = [2, 1, 2]
        duplicate_batch = calculate_batch_c_abi(:ed, take_rows(repeated))
        @test length(duplicate_batch) == 3
        @test duplicate_batch ≈ ed_nwau[repeated]
        for i in eachindex(ed_nwau)
            code = ed_table.code[i]
            input = NwauAbiEdInput(
                NwauAbiStringView(code),
                UInt32(ed_table.classification_option[i]),
                UInt32(ed_table.eligibility_option[i]),
                UInt32(ed_table.compensable_status[i]),
                UInt32(ed_table.dva_status[i]),
                UInt32(0),
                0.0,
                0.0,
                0.0,
            )
            ref = NwauAbiEdReferenceRow(
                NwauAbiStringView(code),
                ed_table.price_weight[i],
            )
            scalar = GC.@preserve code calculate_ed_c_abi(input, ref)
            @test scalar.error_code == 0
            @test isapprox(scalar.nwau, ed_nwau[i]; atol=1e-12, rtol=1e-12)
        end
        @test ed_table == original_ed_table
    end

    # Acute batch table
    acute_table = (
        drg = ["801A"],
        los = [10.0],
        inlier_lower_bound = [8.0],
        inlier_upper_bound = [35.0],
        paediatric_multiplier = [1.0],
        same_day_list_flag = [0],
        bundled_icu_flag = [0],
        same_day_base_weight = [0.8654],
        same_day_per_diem = [0.2885],
        inlier_weight = [9.2472],
        long_stay_per_diem = [0.2642],
        private_service_adjustment = [0.0],
    )
    acute_nwau = calculate_batch_c_abi(:acute, acute_table)
    @test length(acute_nwau) == 1
    @test isapprox(acute_nwau[1], 9.2472; atol=1e-4)

    # Outpatients batch table
    op_table = (
        clinic_code = ["10.01"],
        price_weight = [0.1742],
        data_type = [1],
        inscope_flag = [1],
        paediatric_adjustment = [1.0],
    )
    op_nwau = calculate_batch_c_abi(:outpatients, op_table)
    @test length(op_nwau) == 1
    @test isapprox(op_nwau[1], 0.1742; atol=1e-4)

    # Subacute batch table
    subacute_table = (
        ansnap = ["5AA1"],
        los = [10.0],
        pw_inlier = [1.854],
        inlier_lower_bound = [3.0],
        inlier_upper_bound = [20.0],
        age = [65.0],
    )
    subacute_nwau = calculate_batch_c_abi(:subacute, subacute_table)
    @test length(subacute_nwau) == 1
    @test isapprox(subacute_nwau[1], 1.854; atol=1e-4)

    # Mental Health batch table
    mh_table = (
        amhcc = ["101A"],
        los = [5.0],
        inlier_weight = [1.2345],
        inlier_lower_bound = [2.0],
        inlier_upper_bound = [10.0],
        price_cat = [1],
    )
    mh_nwau = calculate_batch_c_abi(:mh, mh_table)
    @test length(mh_nwau) == 1
    @test isapprox(mh_nwau[1], 1.2345; atol=1e-4)
end

@testset "c-abi Rust bootstrap and diagnostics" begin
    # A non-contiguous view exercises the contiguous FFI copy. No Julia formula.
    parent_values = [99.0, 2.5, 99.0, 2.5]
    values = view(parent_values, 2:2:4)
    stats = bootstrap_cohort_c_abi(values; iterations=32)
    @test keys(stats) == (:mean, :std_err, :ci_lower_2_5, :median, :ci_upper_97_5)
    @test stats == (mean=2.5, std_err=0.0, ci_lower_2_5=2.5,
                    median=2.5, ci_upper_97_5=2.5)
    @test parent_values == [99.0, 2.5, 99.0, 2.5]

    mixed = bootstrap_cohort_c_abi([1, 2, 3]; iterations=128)
    @test all(isfinite, mixed)
    @test 1.0 <= mixed.mean <= 3.0
    @test mixed.std_err >= 0
    @test 1.0 <= mixed.ci_lower_2_5 <= mixed.median <= mixed.ci_upper_97_5 <= 3.0

    @test_throws ArgumentError bootstrap_cohort_c_abi(Float64[])
    @test_throws ArgumentError bootstrap_cohort_c_abi([NaN])
    @test_throws ArgumentError bootstrap_cohort_c_abi([Inf])
    @test_throws ArgumentError bootstrap_cohort_c_abi([1.0]; iterations=0)
    @test_throws ArgumentError bootstrap_cohort_c_abi([1.0]; iterations=-1)
    @test_throws ArgumentError verify_128bit_invariants_c_abi(0)
    @test_throws ArgumentError verify_128bit_invariants_c_abi(-1)
    @test verify_128bit_invariants_c_abi() == UInt64(0xED9A975B0552E7E0)
    @test !isempty(get_acceleration_backend_c_abi())
end
