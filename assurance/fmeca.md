# TG200 failure modes, effects and criticality analysis

[Package](README.md) · [Fault trees](fta.md) · [Verification matrix](trace.csv)

## Scope and ranking

The analysis starts in warm synchronized operation, includes demand transients and recovery, and ends at shaft, gas path and DC load effects. Installation redundancy, vehicle energy storage and crew response are unknown. The rows are engineering hypotheses. Only the observations explicitly linked to the [test results](evidence.md) were exercised. No measured failure frequencies, diagnostic coverage, exposure distributions or aircraft classifications are available.

Impact I3 indicates potential machinery damage or uncontrolled energy. I2 indicates lost or degraded generation requiring system mitigation. I1 indicates reduced observability. Detection D3 means no demonstrated independent detection, D2 means detectable in recorded signals with analysis, D1 means directly annunciated by a verified independent path. Set priority P1 for any I3 or I2/D3, P2 for other I2 or latent loss of assurance, P3 for remaining I1. Resolve P1 before powered hardware trials and P2 before relying on the affected evidence. This qualitative criticality scheme prioritizes action without assigning probabilities. No row has D1 credit.

## Failure register

ID | Item and failure mechanism | Local effect → end effect | Detection and existing control | Impact / detection / priority | Recommended action and verification | Tree events
---|---|---|---|---|---|---
F01 | Speed channel biased low or frozen during unloading | Positive error drives extra fuel → overspeed and thermal exposure | Speed-based caps share the bad input. Cross-check against independent tachometer absent | I3 D3 P1 | Systems team to allocate diverse tachometer and freeze monitor, SYS-13 TS-13 and TH-02 plus slow drift injection | N, X
F02 | Speed biased high or unit mismatch | Fuel driven down → torque deficit and loss of generation | Tracking error visible in simulation, plausible bias can pass validity | I2 D3 P1 | Interface team to add independent speed plausibility and unit tests under HLR-03 TH-03 | B
F03 | Load estimate wrong or stale after load rejection | Trim too high → excess accelerating torque | V7/V8 test bias only. No timestamp protection | I3 D3 P1 | Software team to implement HLR-02 TH-02, repeat TS-04 with sudden load loss | L
F04 | Singular local dynamics, overflow or corrupted coefficient | Undefined prediction → erroneous demand in either direction | TM-07 and TM-18 expose nonfinite intermediates. Saturation can mask the source | I3 D3 P1 | Numerical design team to implement stable kernels and transactional rejection under HLR-09 TH-09 | Q
F05 | Corrupt grid, wrong atmosphere or reversed fuel limits | Permissive ceiling → excessive T4 or reduced margin | Nominal map checks are offline. TM-12 and TM-13 expose missing rejection | I3 D3 P1 | Calibration team to bind profile and validate every entry, HLR-03 TM-12 TM-13 | K
F06 | Metering valve jammed open or moving too slowly after unload | Flow persists after command decreases → overspeed or heating | Slew model limits normal response. Actual position monitoring absent | I3 D3 P1 | Propulsion team to verify independent isolation and jam response, SYS-15 TS-15 and TS-13 | J, Z
F07 | Metering valve stuck closed or fuel pressure lost | Torque collapses → power shortfall | DC mismatch observable offline, no proven recovery | I2 D2 P2 | Power team to define load transfer, SYS-09 TS-09 plus total supply interruption | V
F08 | Primary processor stalls or repeats a command | Stale command persists during changing load → uncontrolled speed | Solver timestamps cannot detect a real processor stall | I3 D3 P1 | Platform team to implement independent watchdog, SYS-11 TH-10 | W
F09 | Unvalidated compressor boundary or inlet distortion | Nominal margin looks acceptable → physical instability possible | TS-05 sensitivity exposes disagreement. No measured onset line | I3 D3 P1 | Gas-path team to correlate dynamic map and validate independent protection, SYS-13 TS-13 | M, Y
F10 | Burner temperature sensor biased low or thermal estimate delayed | Excess temperature remains undetected → hot-section damage | T4 logged from plant, no independent temperature shutdown in control loop | I3 D3 P1 | Instrumentation team to characterize lag and bias through TS-13 including ramps | T
F11 | Integral accumulates at limits or reset restores old bias | Persisting overfuel on release → overspeed | Nominal windup logic exercised by TM-15/16. Reset logic absent | I3 D2 P1 | Controls team to test memory corruption and recovery, TH-08 TH-11 | I
F12 | Independent shutdown unavailable on demand | Protective intervention lost → existing excursion persists | Proposed monitor has no demonstrated availability or test interval | I3 D3 P1 | Safety team to define proof test, independent energy and final action, SYS-13 TS-13 | O, T, S
F13 | Spurious trip or false disagreement | Authority removed in healthy operation → generation interrupted | No demonstrated arbitration with power manager | I2 D3 P1 | Systems team to allocate continuity requirement and verify nuisance trip recovery, TS-12 TS-15 | F
F14 | Common power, clock, calibration or sensor failure | Primary and protection fail together → uncontrolled energy or total power loss | No independence evidence | I3 D3 P1 | Architecture team to separate supplies and references and inject common failures, TS-11 TS-13 | X, Y, Z, P
F15 | Logger drops or mislabels frames | Excursion hidden during review → invalid acceptance decision | Runner checks grid and finite values only | I1 D2 P2 | Verification team to reconcile bus and recorder, SYS-14 TS-14 | D
F16 | Sudden loss of electrical absorption | Load torque disappears → shaft accelerates despite valid command | H unloads only to 150 kW | I3 D3 P1 | Electrical team to simulate full disconnection and verify trip time, SYS-13 TS-13 | A

## Disposition

All actions remain open. F04 and F05 have direct component counterexamples. F09 has a sensitivity finding, not an observed compressor event. Neither the absence of excursions on a finite cycle nor a valid diagnostic trace removes a failure mode. The safety review must add requirements for plausible in-range bias, full load loss, alternate energy supply and latent protection failures. The proposed invalid-frame logic alone does not address those cases.
