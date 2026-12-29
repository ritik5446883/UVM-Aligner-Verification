#!/usr/bin/env bash
# Run the course Aligner UVM tests with Cadence Xcelium and UVM 1.2.
# Usage: bash sim/run_regression.sh [all|reg_access|random|random_rx_err]
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v xrun >/dev/null 2>&1; then
    echo "xrun not found. Configure your licensed Xcelium environment first." >&2
    exit 2
fi

if [[ $# -gt 1 ]]; then
    echo "Usage: $0 [all|reg_access|random|random_rx_err]" >&2
    exit 2
fi
case "${1:-all}" in
    all) tests=(reg_access random random_rx_err) ;;
    reg_access|random|random_rx_err) tests=("$1") ;;
    *) echo "Unknown test: $1" >&2; exit 2 ;;
esac

mkdir -p "$root/sim-output"
run_root="$(mktemp -d "$root/sim-output/regression-$(date +%Y%m%d-%H%M%S)-XXXXXX")"
printf 'test\tresult\n' > "$run_root/summary.tsv"
failed=0

for test in "${tests[@]}"; do
    run_dir="$run_root/$test"
    mkdir -p "$run_dir"
    log="$run_dir/xrun.log"
    echo "Running cfs_algn_test_$test"

    if (
        cd "$run_dir"
        xrun -64bit -sv -uvm -uvmhome CDNS-1.2 \
            -timescale 1ns/1ps \
            "+incdir+$root/rtl" "+incdir+$root/tb" \
            "$root/rtl/design.sv" "$root/tb/testbench.sv" \
            -top testbench -access +rwc \
            -coverage u -covtest "$test" \
            "+UVM_TESTNAME=cfs_algn_test_$test" \
            '+uvm_set_verbosity=*,COVERAGE,UVM_DEBUG,report' \
            -input "$root/sim/run.tcl" \
            -l "$log"
    ) && [[ -s "$log" ]] \
      && grep -Eq '^UVM_ERROR[[:space:]]*:[[:space:]]*0[[:space:]]*$' "$log" \
      && grep -Eq '^UVM_FATAL[[:space:]]*:[[:space:]]*0[[:space:]]*$' "$log" \
      && grep -q 'Simulation complete' "$log"; then
        result=PASS
    else
        result=FAIL
        failed=1
    fi

    if [[ -f "$run_dir/dump.vcd" ]]; then
        mv "$run_dir/dump.vcd" "$run_dir/$test.vcd"
    fi

    if [[ -f "$log" ]]; then
        awk '/\[COVERAGE\] Coverage: / { capture=1 }
             capture && /^UVM_INFO/ && !/\[COVERAGE\] Coverage: / { capture=0 }
             capture { print }' "$log" > "$run_dir/functional_coverage.txt"
    fi
    printf '%s\t%s\n' "$test" "$result" | tee -a "$run_root/summary.tsv"
done

echo "Reports and waveforms: $run_root"
exit "$failed"
