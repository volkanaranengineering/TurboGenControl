# TG200 MPC requirements and preliminary safety assessment

**Engineering review baseline · English · revision 3**

The [correction assessment](changes.md) links the eleven failed requirements to their fixes. The [comparison](evidence.md) shows the change in each disposition. **Retain the research model and withhold operational acceptance.** The command receiver is tested separately from the continuous Simulink loop. Physical shutdown authority, hardware deadlines and compressor correlation remain unresolved.

## Verification summary

Three native simulation series reproduced the climb, eight single-parameter changes and the hot cycle. All eleven prior failures passed the exercised model checks. Of 60 rows, 53 passed, three have partial evidence and four remain open. The [native model](../controllers200/NATIVE.md) passed [41 direct checks](native_tests.csv) and [13 subsystem sweeps](native_boundaries.csv). The component and logical receiver suites recorded [78 grouped component checks](components.csv) and [147 frame checks](frames.csv). The earlier [trace matrix](before/trace.csv) is retained.

Climb RMSE was 0.130 rpm. The largest variation RMSE was 2.458 rpm at 95% heating value. Hot-cycle RMSE reached 252.44 rpm with a peak absolute error of 1433.49 rpm. The nominal minimum margin was 15.495% and maximum T4 was 1343.82 K. The alternative curve fell to 2.859%, leaving physical surge protection unresolved.

## Report register

[Turkish requirements-to-model report](IZLENEBILIRLIK.md) · [Annotated Simulink views (PDF)](TG200-Izlenebilirlik.pdf) · [Block paths, source lines and evidence](model_trace.csv)

Level | Requirements with results | Test definitions | Supporting evidence
---|---|---|---
Control system | [15 system requirements](system.md) | [TS procedures](system-tests.md) | [Closed-loop metrics](model.csv)
Software | [14 high-level requirements](software.md) | [TH procedures](software-tests.md) | [Combined trace matrix](trace.csv)
MPC component | [19 detailed requirements](mpc.md) | [TM procedures](mpc-tests.md) | [Injected vectors and observations](components.csv)
Native MPC | [12 derived requirements](block.md) | [TB procedures](block-tests.md) | [Sample comparison](native_replay.csv) and [V6 endpoint](endpoint.csv)
Verification | [Results and findings](evidence.md) | [Execution guide](verification.md) | [Simulation transcript](runs.txt)
System safety | [16-mode FMECA](fmeca.md) | [Five fault trees and cut sets](fta.md) | [Technical baseline](../thesis/THESIS.md)

## How to interpret a result

PASS means the exercised model criteria passed. FAIL means at least one test or directly allocated counterexample contradicted the requirement. PARTIAL identifies supporting data with an untested function. OPEN means no applicable execution evidence. These are model dispositions. The tests describe intended full verification, including steps unavailable on the research model. A failure propagated from a lower level is counted again at its parent, so row counts are not independent defect counts.

The [matrix](trace.csv) pairs each requirement with its parent, proposed means of compliance (MoC), procedure, acceptance criteria, status and scope. Filter Parents to follow allocations downward. The system level is the proposed starting point. No aircraft allocation was supplied. System and software safety decisions must review every derived requirement and record acceptance, rejection or replacement.

## Proposed means of compliance

Code | Method | Required completion evidence
---|---|---
REV | Requirements, interface and implementation review | Signed checklist with baseline identity, reviewer, findings, consistency and derived-requirement disposition
ANA | Engineering or mathematical analysis | Assumptions, equations, independent recalculation, uncertainty and margin review
SIM | Closed-loop model test | Frozen plant, controller and inputs, raw signals, checks, objectives and discrepancy record
UT | Component or interface test | Controlled input vectors, independent expected values and actual outputs linked to software version
FI | Robustness and fault injection | Fault site, onset, duration, detection and recovery trace including residual exposure
TIM | Timing and resource analysis | Worst-case path argument, scheduling interference, clock accuracy and target execution evidence
HIL | Hardware-in-the-loop integration | Calibrated bench, representative executable and hardware, synchronized physical I/O and test report

Codes are local verification methods, not regulatory finding codes. All listed methods contribute to closure. SIM and selected UT, FI and ANA steps were exercised. No formal review sign-off, target timing or HIL claim is made.

## Assurance position

The structure follows the separation between system needs, software high-level behavior, detailed design, requirements-based verification and feedback of derived requirements. [FAA AC 20-115D](https://www.faa.gov/airports/resources/advisory_circulars/index.cfm/go/document.information/documentNumber/20-115D) identifies DO-178C/ED-12C and the related model-based and tool qualification documents. Applicability of DO-331 and DO-330 depends on intended credit and tool use. No development assurance level, compliance finding or approved certification basis is assumed.

The project would still need an agreed certification plan, development and verification plans and standards, configuration control, quality assurance, problem reporting, independence appropriate to the assigned level, target integration, trace reviews, coverage analysis including applicable structural and coupling objectives, and controlled release records. No objective is closed solely by generating this matrix.

The safety reports draw on [IEC 60812](https://webstore.iec.ch/en/publication/26359) for failure modes and criticality and [IEC 61025](https://webstore.iec.ch/en/publication/4311) for fault-tree terminology. [FAA AC 25.1309-1B](https://www.faa.gov/documentLibrary/media/Advisory_Circular/AC_25.1309-1B.pdf) provides transport-airplane system safety context. The aircraft category and applicable rules remain undetermined.

## Open decisions

ID | Owner | Decision and exit evidence
---|---|---
A1 | Aircraft systems and safety | Define installation, mission exposure, failure conditions, severity, power continuity and software level through an approved functional hazard assessment.
A2 | Propulsion and safety | Establish measured surge boundary, physical shaft and thermal limits, uncertainty, damage times and safe responses for each operating mode.
A3 | Controls and platform | Approve calibration ranges and integrity, synchronization, actuator tolerance and dwell, deadlines, position sensing, watchdog and independent intervention architecture.
A4 | Software and verification | Integrate the corrected model on target, repeat fault injections, add unseen combined variations, validate discretization and complete target evidence.
A5 | Safety and reliability | Update the FMECA and trees with validated architecture, common-cause analysis, proof-test intervals, exposure and justified reliability data.
