# Verification results by requirement

[Package](README.md) · [Combined matrix](trace.csv) · [Full precision simulation metrics](model.csv) · [Component observations](components.csv)

## Decision

The reference model does not meet all proposed requirements. 27 PASS, 11 FAIL, 3 PARTIAL, 7 OPEN. Results refer to the exercised model scope only. A passing simulation does not close additional means of compliance.

## Closed-loop runs

Two independent MATLAB processes ran the same frozen inputs in fresh directories. Each produced nine 40 s climb traces and one 15 s hot trace. Corresponding trace arrays were exactly equal. This checks deterministic repeatability on one host. It does not provide independent implementation or test independence.

Case | Samples | RMSE rpm | Peak rpm | Peak time s | Late RMSE rpm | Min margin % | Max T4 K | Alternate min % | Load error W
---|---:|---:|---:|---:|---:|---:|---:|---:|---:
C | 16001 | 0.12991 | 0.31314 | 2.13750 | 0.13144 | 24.77449 | 1041.01122 | 9.42937 | 0.00000
V1 inertia 80% | 16001 | 0.13002 | 0.33278 | 2.12750 | 0.13153 | 24.77822 | 1040.94579 | 9.43260 | 0.00000
V2 inertia 120% | 16001 | 0.12997 | 0.29816 | 2.14750 | 0.13139 | 24.77081 | 1041.07665 | 9.42621 | 0.00000
V3 lag 60 ms | 16001 | 0.13667 | 0.52632 | 37.14000 | 0.13825 | 24.77180 | 1041.01115 | 9.42712 | 0.00000
V4 LHV 95% | 16001 | 2.45783 | 34.97927 | 0.08250 | 0.16739 | 23.88149 | 1043.90173 | 8.63014 | 0.00000
V5 LHV 105% | 16001 | 2.21720 | 32.29273 | 0.08000 | 0.16812 | 22.68998 | 1067.87550 | 7.60077 | 0.00000
V6 noise | 16001 | 0.54791 | 2.30262 | 25.03500 | 0.54812 | 24.61505 | 1043.30210 | 9.29215 | 0.00000
V7 estimate 95% | 16001 | 1.33779 | 18.84537 | 0.10000 | 0.19326 | 24.31343 | 1041.01135 | 9.01658 | 0.00000
V8 estimate 105% | 16001 | 1.36431 | 18.85233 | 0.10250 | 0.20679 | 23.77974 | 1049.15651 | 8.56005 | 0.00000
H | 6001 | 252.43928 | 1433.49156 | 1.50000 | 51.09006 | 15.49497 | 1343.81651 | 2.85896 | 0.00000

Times are relative to each start. H ended at -0.17188 rpm signed error. Surge limiting lasted 0.6675 s and thermal limiting 0.7050 s. Nominal low-margin and high-T4 counts summed over one series were 0 and 0. Alternate H margin was below 15% for 5.6375 s. The two curves lead to different decisions. Neither validates physical surge protection.

## Findings and scope

1. Invalid inputs can yield finite selected demands even when the raw value is NaN. Test validity before clipping. Implement explicit inhibition, transactional rejection and independent receiver handling before repeating TH-02 and TH-09.
2. Both profiles lose numerical accuracy near a = −1/τ. C also fails at a = 0. Use continuous limits and cancellation-resistant calculations before repeating TM-07. An infinite error entry represents any nonfinite result.
3. H accepts out-of-range speed and defective grids. Both profiles return 0.015 lbm/s against an infeasible 0.014 ceiling. Validate configuration and arbitrate an empty interval through the safety supervisor.
4. The threshold scoring tests exercise offline reporting. The controller has no demonstrated watchdog, independent trip, position monitoring or target output validity. No bench, HIL, aircraft or certification credit is claimed.

## Cross-reference

Requirement | Test | Model result | Evidence scope
---|---|---|---
SYS-01 | TS-01 | PASS | C/H first samples and repeated traces
SYS-02 | TS-02 | PASS | C full trace
SYS-03 | TS-03 | PASS | H full trace and terminal error
SYS-04 | TS-04 | PASS | V1–V8 scored individually
SYS-05 | TS-05 | PASS | Both curves rescored. Nominal criterion only
SYS-06 | TS-06 | PASS | Station 4 model output
SYS-07 | TS-07 | PASS | Grid rate and bounds only. Bench pending
SYS-08 | TS-08 | PASS | H left intervals and final release
SYS-09 | TS-09 | PASS | Runner flags and load error. Bench pending
SYS-10 | TS-10 | FAIL | Invalid speed still returns demand
SYS-11 | TS-11 | FAIL | No fault request on invalid input. Deadline untested
SYS-12 | TS-12 | OPEN | No trip state machine
SYS-13 | TS-13 | OPEN | Independent protection absent
SYS-14 | TS-14 | PARTIAL | H diagnostic subset only
SYS-15 | TS-15 | OPEN | Position monitor absent
HLR-01 | TH-01 | PARTIAL | Warm states only. No enable gate
HLR-02 | TH-02 | FAIL | NaN speed and infinite reference accepted
HLR-03 | TH-03 | FAIL | Malformed H grids accepted
HLR-04 | TH-04 | PASS | TM-02 through TM-04
HLR-05 | TH-05 | FAIL | Regular cases pass. Singular prediction fails
HLR-06 | TH-06 | FAIL | Feasible projections pass. Empty interval fails
HLR-07 | TH-07 | PASS | TM-14 and V3
HLR-08 | TH-08 | PASS | TM-15 and TM-16
HLR-09 | TH-09 | FAIL | Nonfinite raw output without rejection
HLR-10 | TH-10 | OPEN | No target timing evidence
HLR-11 | TH-11 | OPEN | No trip latch
HLR-12 | TH-12 | PARTIAL | Offline flags only
HLR-13 | TH-13 | OPEN | No independent inhibit
HLR-14 | TH-14 | OPEN | No measured position interface
MPC-01 | TM-01 | PASS | Two initial state patterns
MPC-02 | TM-02 | PASS | Interpolation and future-knot change
MPC-03 | TM-03 | PASS | Basis and fitted coefficients
MPC-04 | TM-04 | PASS | Five clipped points per profile
MPC-05 | TM-05 | PASS | Fixture and runner settings
MPC-06 | TM-06 | PASS | Regular integrals
MPC-07 | TM-07 | FAIL | Singular and near-singular failures
MPC-08 | TM-08 | PASS | Independent matrix exponential
MPC-09 | TM-09 | PASS | Two synthetic sensitivity vectors
MPC-10 | TM-10 | PASS | Nine C trim points
MPC-11 | TM-11 | PASS | H nodes and midpoints
MPC-12 | TM-12 | FAIL | Outside range and malformed grids accepted
MPC-13 | TM-13 | FAIL | Empty interval returned minimum
MPC-14 | TM-14 | PASS | Both lag settings
MPC-15 | TM-15 | PASS | Back-calculation signs
MPC-16 | TM-16 | PASS | Conditional threshold and signs
MPC-17 | TM-17 | PASS | Offline ties and H activation
MPC-18 | TM-18 | FAIL | Invalid parameters and nonfinite arithmetic
MPC-19 | TM-19 | PASS | Offline terminal flags and durations
