# UVM Aligner Verification

A course-based digital design verification project focused on building a module-level SystemVerilog/UVM 1.2 testbench for a configurable data aligner IP.

> **Project status:** Repository setup in progress. RTL and testbench sources, simulation results, and measured coverage have not yet been added or validated.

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

## Planned UVM environment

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

This is a high-level planned architecture; exact connections will be checked against the source code.

## Repository layout (planned)

```text
rtl/       RTL design files
tb/        UVM packages, interfaces, environment, sequences and tests
docs/      Verification plan and architecture notes
sim/       Simulator configuration and regression scripts
results/   Selected waveform, log and coverage evidence
```

## Tools and methodology

- Verilog and SystemVerilog
- Universal Verification Methodology (UVM 1.2)
- EDA Playground
- UVM Register Abstraction Layer (RAL)
- Constrained-random verification, scoreboarding and functional coverage

## Progress

- [x] Create repository and define verification scope
- [ ] Review and organize source files
- [ ] Document compile order and simulator setup
- [ ] Run and debug register-access tests
- [ ] Run randomized data and error tests
- [ ] Measure functional coverage and record regression results

## References and attribution

This learning project follows course materials and the Aligner Datasheet v1.0 by Cristian Slav. It also uses the Accellera UVM 1.2 User's Guide and Class Reference Manual as study references.

Original course design and verification material remain attributed to their respective authors. Third-party source code and documents will only be included if redistribution is permitted. Personal contributions, modifications, and test results will be documented separately.
