# Verification results by requirement

[Package](README.md) · [Combined matrix](trace.csv) · [Full precision simulation metrics](model.csv) · [Component observations](components.csv)

## Decision

Revision 2 model dispositions. 41 PASS, 0 FAIL, 3 PARTIAL, 4 OPEN. Results refer to the exercised model scope only. A passing simulation does not close additional means of compliance.

## Closed-loop runs

Two simulation series ran the same frozen inputs in fresh directories. Each produced nine 40 s climb traces and one 15 s hot trace. Corresponding trace arrays were exactly equal. This checks deterministic repeatability on one host. It does not provide independent implementation or test independence.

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

## Before and after

[Original matrix](before/trace.csv) · [Original model metrics](before/model.csv) · [Frame fault injections](frames.csv) · [Change assessment](changes.md)

Case | RMSE before → after (rpm) | Peak before → after (rpm) | Δ minimum margin (pp) | Δ T4 maximum (K)
---|---:|---:|---:|---:
C | 0.129909 → 0.129909 | 0.313143 → 0.313143 | +0 | +1e-11
V1 inertia 80% | 0.130022 → 0.130022 | 0.332776 → 0.332776 | +0 | +1e-11
V2 inertia 120% | 0.129971 → 0.129971 | 0.298164 → 0.298164 | +0 | -2e-11
V3 lag 60 ms | 0.136667 → 0.136667 | 0.526324 → 0.526324 | +0 | +1.1e-10
V4 LHV 95% | 2.457832 → 2.457832 | 34.979272 → 34.979272 | -7e-13 | +2e-11
V5 LHV 105% | 2.217201 → 2.217201 | 32.292730 → 32.292730 | +0 | +0
V6 noise | 0.547913 → 0.547913 | 2.302619 → 2.302619 | -7.99e-13 | -1e-11
V7 estimate 95% | 1.337792 → 1.337792 | 18.845373 → 18.845373 | +9.95e-14 | -1e-11
V8 estimate 105% | 1.364311 → 1.364311 | 18.852335 → 18.852335 | +0 | +0
H | 252.439285 → 252.439285 | 1433.491563 → 1433.491563 | +1.01e-13 | +0

## Cross-reference

Requirement | Test | Before | After | Evidence scope
---|---|---|---|---
SYS-01 | TS-01 | PASS | PASS | C/H first samples and repeated traces
SYS-02 | TS-02 | PASS | PASS | C full trace
SYS-03 | TS-03 | PASS | PASS | H full trace and terminal error
SYS-04 | TS-04 | PASS | PASS | V1–V8 scored individually
SYS-05 | TS-05 | PASS | PASS | Both curves rescored. Nominal criterion only
SYS-06 | TS-06 | PASS | PASS | Station 4 model output
SYS-07 | TS-07 | PASS | PASS | Grid rate and bounds only. Bench pending
SYS-08 | TS-08 | PASS | PASS | H left intervals and final release
SYS-09 | TS-09 | PASS | PASS | Runner flags and load error. Bench pending
SYS-10 | TS-10 | FAIL | PASS | Warm synchronization and configuration gate
SYS-11 | TS-11 | FAIL | PASS | Logical receiver tick only. Platform timing pending
SYS-12 | TS-12 | OPEN | PASS | Qualified reset and fresh re-entry
SYS-13 | TS-13 | OPEN | OPEN | Independent protection absent
SYS-14 | TS-14 | PARTIAL | PARTIAL | H diagnostic subset only
SYS-15 | TS-15 | OPEN | OPEN | Position monitor absent
HLR-01 | TH-01 | PARTIAL | PARTIAL | Initialization and gate tested separately
HLR-02 | TH-02 | FAIL | PASS | Channel faults, age and ordering
HLR-03 | TH-03 | FAIL | PASS | Profile binding, units, shape and domain
HLR-04 | TH-04 | PASS | PASS | TM-02 through TM-04
HLR-05 | TH-05 | FAIL | PASS | Quadrature and independent least squares
HLR-06 | TH-06 | FAIL | PASS | Feasible projection and invalid interval rejection
HLR-07 | TH-07 | PASS | PASS | TM-14 and V3
HLR-08 | TH-08 | PASS | PASS | TM-15 and TM-16
HLR-09 | TH-09 | FAIL | PASS | Invalid command and zero derivative on rejection
HLR-10 | TH-10 | OPEN | OPEN | No target timing evidence
HLR-11 | TH-11 | OPEN | PASS | First cause and recovery
HLR-12 | TH-12 | PARTIAL | PARTIAL | Offline flags only
HLR-13 | TH-13 | OPEN | PASS | Protection discrete only. Physical path pending
HLR-14 | TH-14 | OPEN | OPEN | No measured position interface
MPC-01 | TM-01 | PASS | PASS | Two initial state patterns
MPC-02 | TM-02 | PASS | PASS | Interpolation and future-knot change
MPC-03 | TM-03 | PASS | PASS | Basis and fitted coefficients
MPC-04 | TM-04 | PASS | PASS | Clipping and domain rejection
MPC-05 | TM-05 | PASS | PASS | Fixture and runner settings
MPC-06 | TM-06 | PASS | PASS | Regular integrals
MPC-07 | TM-07 | FAIL | PASS | Singular and near-singular quadrature
MPC-08 | TM-08 | PASS | PASS | Independent matrix exponential
MPC-09 | TM-09 | PASS | PASS | Two synthetic sensitivity vectors
MPC-10 | TM-10 | PASS | PASS | Nine C trim points
MPC-11 | TM-11 | PASS | PASS | H nodes and midpoints
MPC-12 | TM-12 | FAIL | PASS | Domain and grid rejection
MPC-13 | TM-13 | FAIL | PASS | Empty interval rejection and feasible bounds
MPC-14 | TM-14 | PASS | PASS | Both lag settings
MPC-15 | TM-15 | PASS | PASS | Back-calculation signs
MPC-16 | TM-16 | PASS | PASS | Conditional threshold and signs
MPC-17 | TM-17 | PASS | PASS | Offline ties and H activation
MPC-18 | TM-18 | FAIL | PASS | Invalid parameters and nonfinite arithmetic
MPC-19 | TM-19 | PASS | PASS | Offline terminal flags and durations
