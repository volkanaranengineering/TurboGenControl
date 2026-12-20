# TG200 control system requirements and allocation

[Package index](README.md) · [Verification procedures](system-tests.md) · [Software allocation](software.md)

## Boundary and acceptance basis

The controlled assembly comprises the speed sensor, fuel control computer, fuel metering actuator and synchronized gas generator driving an electrical load. The supervisory power manager supplies speed and load demand and accepts protection requests. A separate protective function is proposed. Independence, authority and response time remain open. Start, relight, shutdown sequencing, grid faults and dispatch with failed equipment are outside the simulated operating modes. An aircraft functional hazard assessment must address these interfaces before release.

C denotes the [40 s warm climb](../controllers200/MPC.csv) at mission seconds 218–258, including both endpoints. V denotes the [eight individual climb perturbations](../controllers200/six_cases.csv), mode 1 trial 3, IDs 1–8. H denotes the [15 s hot cycle](../controllers200/stress_cycle.csv) at 20,000 ft and ISA +20 °C. H changes demand from 43,000 to 45,000 rpm in 0.5 s while power rises from 150 to 170 kW. The later 200 kW loading and unloading exercise recovery. These are separate fixed configurations. No in-service transfer between calibrations is authorized.

Report physical speed N minus reference r in rpm. For m samples use RMSE = √(Σ(N−r)²/m) and peak = max abs(N−r). Late RMSE discards t < 2 s relative to case start. T4 is combustor exit temperature before bleed mixing. The nominal modeled margin is 100[(PRpeak/PR)(Wc/Wpeak)−1] percent, with independent linear interpolation of peak ratio and corrected flow at corrected speed from [the nominal curve](../TG200/peaks.csv). Report the [alternate curve](../TG200/peak_sensitivity.csv) separately.

## System requirements

Revision 2 shows the original disposition followed by the current result. SYS-10 through SYS-12 refer to [receiver simulation](changes.md). The physical supervisor and independent response have no hardware verification credit.

B denotes a study baseline. D denotes a derived proposal requiring validation by systems and safety engineering. Performance bands are rounded regression budgets chosen after seeing the results. They preserve sensitivity to tuning changes and have no aircraft acceptance authority. Methods are defined in the [index](README.md). Each row has one corresponding procedure with the same number.

ID | Basis | The control system shall | Allocation | MoC | Model result
---|---|---|---|---|---
SYS-01 | B | Enter synchronized operation at the selected warm trim with initial speed error ≤0.01 rpm and initial metered flow within 1e−7 lbm/s of trim. | Plant and software | SIM REV | PASS → [PASS](evidence.md) · TS-01 · C/H first samples and repeated traces
SYS-02 | D | Track C with RMSE ≤0.20 rpm and peak ≤0.50 rpm. | Feedback loop | SIM ANA | PASS → [PASS](evidence.md) · TS-02 · C full trace
SYS-03 | D | Track H with RMSE ≤260 rpm, peak ≤1,500 rpm and absolute final error ≤1 rpm. | Feedback loop | SIM ANA | PASS → [PASS](evidence.md) · TS-03 · H full trace and terminal error
SYS-04 | D | Meet RMSE ≤2.6 rpm, peak ≤36 rpm and late RMSE ≤0.60 rpm in each V case. | Feedback loop | SIM ANA | PASS → [PASS](evidence.md) · TS-04 · V1–V8 scored individually
SYS-05 | B | Maintain nominal modeled margin ≥15% at every C, V and H sample, including endpoints. | Compressor and limiter | SIM ANA | PASS → [PASS](evidence.md) · TS-05 · Both curves rescored. Nominal criterion only
SYS-06 | B | Keep T4 ≤1,350 K at every C, V and H sample, including endpoints. | Burner and limiter | SIM ANA | PASS → [PASS](evidence.md) · TS-06 · Station 4 model output
SYS-07 | B | Constrain metered flow to the selected valve range and its absolute rate to the configured R in C, V and H. | Valve and software | SIM HIL | PASS → [PASS](evidence.md) · TS-07 · Grid rate and bounds only. Bench pending
SYS-08 | B | Exercise each fuel ceiling for a nonzero interval on H and release both by 15 s. | Limiter and recorder | SIM ANA | PASS → [PASS](evidence.md) · TS-08 · H left intervals and final release
SYS-09 | B | Deliver commanded DC load with absolute mismatch below 200 W and valid electrical feasibility flags on C and H. | Generator and power manager | SIM HIL | PASS → [PASS](evidence.md) · TS-09 · Runner flags and load error. Bench pending
SYS-10 | D | Withhold normal fuel authority until the selected configuration and all input channels are valid and synchronized. | Supervisor | FI HIL | FAIL → [PASS](evidence.md) · TS-10 · Warm synchronization and configuration gate
SYS-11 | D | Revoke normal command validity and assert a latched protection request within one 2.5 ms frame of detecting invalid data, arithmetic failure or missed output. | Computer and external watchdog | FI TIM HIL | FAIL → [PASS](evidence.md) · TS-11 · Logical receiver tick only. Platform timing pending
SYS-12 | D | Prevent automatic re-entry following a trip until an explicit reset, warm synchronization and fresh validation all occur. | Supervisor | FI HIL | OPEN → [PASS](evidence.md) · TS-12 · Qualified reset and fresh re-entry
SYS-13 | D | Provide an independently powered protective path that detects physical overspeed, excess temperature or compressor instability and executes the approved response within the allocated hazard time. | Independent monitor and final element | ANA FI HIL | OPEN → [OPEN](evidence.md) · TS-13 · Independent protection absent
SYS-14 | D | Report each frame’s mode, time, validity, raw and selected demand, both caps, active limits and fault reason to the verification interface. | Computer and recorder | REV HIL | PARTIAL → [PARTIAL](evidence.md) · TS-14 · H diagnostic subset only
SYS-15 | D | Detect persistent disagreement between actual valve position and commanded dynamic response and request protection before the actuator hazard deadline. | Actuator monitor | ANA FI HIL | OPEN → [OPEN](evidence.md) · TS-15 · Position monitor absent

SYS-13 and SYS-15 are blocked until the limits, dwell, uncertainty allowances, hazard times and physical response in [the open decisions](README.md) are allocated. A rejected command alone cannot determine whether fuel cutback, load shedding or continued operation is safer. SYS-05 and SYS-06 apply to grid samples only. Physical excursions between samples require separate assessment.
