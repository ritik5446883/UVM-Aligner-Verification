# UVM Aligner Verification

A course-based digital design verification project focused on building a module-level SystemVerilog/UVM 1.2 testbench for a configurable data aligner IP.

> **Project status:** All three supplied UVM tests completed with zero UVM warnings, errors, and fatals on Cadence Xcelium 25.09-s009 using UVM 1.2. Per-test functional coverage has been collected; cumulative coverage, coverage closure and code coverage remain open. The uploaded simulation logs and waveforms record the lab execution.

## Learning objectives and portfolio scope

This is an educational, course-based verification exercise, not a claim of independently designing the supplied aligner IP or all of the supplied UVM components. The repository documents the lab execution, local simulation setup, automated regression wrapper, waveform inspection and recorded functional coverage. The original course components and DUT are attributed below.

## Device under test

The aligner converts an unaligned incoming data stream into an aligned outgoing stream for downstream memory writes. The reference design includes receive and transmit controllers, FIFOs, alignment control logic, and an APB register interface.

| Parameter | Default |
| --- | --- |
| Data width | 32 bits |
| FIFO depth | 8 entries |

The design exposes an AMBA 3 APB register interface and receive/transmit data interfaces with ready/valid handshakes.

## Verification scope

- APB register read/write, configuration, status and interrupt behavior
- Data alignment, including different input offsets and transfer sizes
- Flow control and backpressure on receive and transmit interfaces
- Randomized transactions and error scenarios
- Automatic comparison of expected and actual DUT outputs
- Functional coverage and reproducible regression testing

## High-level UVM environment

```mermaid
flowchart LR
    T[UVM test and virtual sequences] --> A[APB agent]
    T --> R[RX data agent]
    T --> X[TX data agent]
    A --> D[DUT: data aligner]
    R --> D
    D --> X
    A --> P[Register model and predictor]
    R --> M[Reference model]
    P --> M
    M --> S[Scoreboard]
    X --> S
    A --> C[Functional coverage]
    R --> C
    X --> C
```

This is a conceptual data-flow diagram, rather than an exact depiction of every UVM TLM connection.

## Repository layout

```text
rtl/       RTL design files
tb/        UVM packages, interfaces, environment, sequences and tests
docs/      Course reference materials and verification notes
sim/       Simulator configuration and regression scripts
results/   Recorded verification evidence
  screenshots/ SimVision captures
  waveforms/   VCD waveform databases
  logs/        UVM simulation logs
  coverage/    Per-test functional coverage logs
```

## Tools and methodology

- Verilog and SystemVerilog
- Universal Verification Methodology (UVM 1.2)
- Cadence Xcelium 25.09-s009 (64-bit) for the recorded simulations
- EDA Playground (course development platform)
- UVM Register Abstraction Layer (RAL)
- Constrained-random verification, scoreboarding and functional coverage

## Run the regression

Prerequisites: a licensed Cadence Xcelium installation, `xrun` in `PATH`, and the `CDNS-1.2` UVM library. Configure the tool and license environment according to your site; no institutional path or licensing information is required by the repository scripts.

```bash
# Run all the tests
bash sim/run_regression.sh

# Or run a single test
bash sim/run_regression.sh reg_access
bash sim/run_regression.sh random
bash sim/run_regression.sh random_rx_err
```

Each invocation creates a unique directory under `sim-output/`, with a per-test log, functional coverage database, coverage text extract, VCD waveform and a `summary.tsv` report. A test is marked PASS only when the simulator finishes successfully and the report shows zero errors and fatals. The script's shell logic was checked with a mock simulator and subsequently validated on the licensed Xcelium 25.09-s009 installation. The automated regression summary reported `PASS` for all three tests on 29 December 2026; the archived detailed logs below came from the earlier manual runs.

### Manual single-test command

From the repository root:

```bash
mkdir -p results
xrun -64bit -sv -uvm -uvmhome CDNS-1.2 \
     -timescale 1ns/1ps \
     +incdir+rtl +incdir+tb \
     rtl/design.sv tb/testbench.sv \
     -top testbench -access +rwc \
     +UVM_TESTNAME=cfs_algn_test_reg_access \
     -l results/reg_access.log
```

The RTL and testbench entry points include their dependencies. To select a different test, change the value of `+UVM_TESTNAME`. The testbench produces `dump.vcd`; save it under a unique filename before the next run to avoid overwriting a waveform.

To collect functional coverage with a per-test database, add `-coverage u`, a unique `-covtest` name, and `'+uvm_set_verbosity=*,COVERAGE,UVM_DEBUG,report'` to the command. Select a unique output log for each run.

## Regression results

Recorded on 29 December 2026 with Cadence Xcelium 25.09-s009 and UVM 1.2.

| UVM test | Simulation time (ns) | Warnings | Errors | Fatals | Result |
| --- | ---: | ---: | ---: | ---: | --- |
| `cfs_algn_test_reg_access` | 19,295 | 0 | 0 | 0 | PASS |
| `cfs_algn_test_random` | 15,315 | 0 | 0 | 0 | PASS |
| `cfs_algn_test_random_rx_err` | 39,745 | 0 | 0 | 0 | PASS |

All three tests passed for the recorded runs. The 3/3 pass rate is not a measure of functional coverage.

### Functional coverage (individual tests)

| Test | APB `cover_item` | MD RX `cover_item` | MD TX `cover_item` | Aligner `cover_split` |
| --- | ---: | ---: | ---: | ---: |
| Register access | 85.00% | 0.00% | 0.00% | 0.00% |
| Random functional | 54.64% | 84.85% | 62.42% | 53.17% |
| Random RX error | 54.64% | 56.52% | 0.00% | 0.00% |

Each value is the reported result of the named covergroup in one test run, not the aggregate coverage of the DUT. Zero scores for non-targeted data-stream or alignment covergroups are expected for the register-only and illegal-RX tests. Reset covergroup coverage was 50% for APB, MD RX, and MD TX in the recorded reports.

The randomized functional test reported 2.38% aligner cross coverage. The `cfs_algn_coverage.sv` coverage component contains a TODO for excluding additional impossible cross combinations; determining which bins are truly reachable is part of future coverage closure. Coverage databases were produced, but IMC was not found in the checked installation paths, so merged coverage has not been measured. Code coverage is also not reported.

## Simulation evidence

The recorded logs, coverage reports and VCD files are available in the results folders:

| Test | Simulation log | Functional coverage log | VCD |
| --- | --- | --- | --- |
| Register access | [Log](results/logs/reg_access.log) | [Coverage](results/coverage/reg_access_coverage.log) | [Waveform](results/waveforms/reg_access.vcd) |
| Random functional | [Log](results/logs/random_test.log) | [Coverage](results/coverage/functional_coverage.log) | [Waveform](results/waveforms/random_test.vcd) |
| Random RX error | [Log](results/logs/random_rx_err.log) | [Coverage](results/coverage/rx_err_coverage.log) | [Waveform](results/waveforms/random_rx_err.vcd) |

### APB register access

![APB register access waveform](results/screenshots/apb_register_access.png)

The waveform shows the setup and access phases, normal register writes, and APB error responses.

### Random data alignment

![Zoomed data alignment waveform](results/screenshots/random_alignment_detail.png)

The RX and TX ready/valid handshakes, byte offsets, sizes, and output data show alignment behavior and backpressure. [View the complete random-test waveform screenshot](results/screenshots/random_test_full_waveform.png).

### Illegal RX transactions

![RX error handling waveform](results/screenshots/rx_error_handling.png)

The displayed receive transactions assert the RX error response without producing valid TX output in the shown interval.

## Verification results and reproducibility notes

The recorded test execution demonstrates a learning foundation in UVM agents, RAL, virtual sequences, reference modeling and analysis ports. The three-test regression is a smoke/functional baseline, not a claim of exhaustive verification. The existing course framework is preserved; coverage closure and code coverage are future learning opportunities.

## Progress

- [x] Organize the 10 RTL and 36 verification/configuration files
- [x] Document simulator entry points and test commands
- [x] Run register access, randomized functional and RX error tests
- [x] Collect and record per-test functional coverage
- [x] Upload the simulation logs, VCD waveforms, coverage logs and SimVision screenshots
- [x] Add a batch regression script and Tcl run command
- [x] Validate the automated regression wrapper on a licensed Xcelium installation (3/3 tests passed)
- [ ] Analyze reachable bins and coverage closure
- [ ] Measure merged functional and code coverage with suitable tools

## References and attribution

This learning project follows course materials and the Aligner Datasheet v1.0 by Cristian Slav. It also uses the Accellera UVM 1.2 User's Guide and Class Reference Manual as study references.

Original course design and verification material remain attributed to their respective authors. Use the respective terms of the course materials and Accellera publications; public redistribution permission should be verified separately. The portfolio contribution described here is the local execution, organization, regression automation and recorded results, rather than a claim that every supplied source file was authored independently.
