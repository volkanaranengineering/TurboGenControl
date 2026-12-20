# Software high-level requirements

[System allocation](system.md) · [Software tests](software-tests.md) · [MPC detail](mpc.md)

The software boundary accepts a coherent frame containing filtered speed n in rpm, commanded speed r in rpm, estimated load P in kW, channel health and timestamp, a warm synchronization discrete, reset and a calibration identity. It produces fuel demand in lbm/s, validity, a protection request and a diagnostic record. The simulation includes the valve state inside the S-function. A digital implementation must define a measured or reconstructed valve state and validate that interface. The current 20 ms speed filter belongs to the plant. Physical shaft speed N is reserved for scoring.

The proposed target state machine starts in INHIBIT. On successful checks it enters RUN. A fault overrides reset and sends RUN to TRIP. A qualified reset returns TRIP to INHIBIT for a separate check before RUN. No numerical value in an invalid output frame authorizes actuator movement. An independent receiver must enforce this contract even on processor loss.

ID | Parent | Software shall | Basis | MoC | Model result
---|---|---|---|---|---
HLR-01 | SYS-01 SYS-10 | Initialize the selected warm state, clear controller memory and publish invalid output until all enable conditions pass. | B+D | UT FI | PARTIAL → [PARTIAL](evidence.md) · TH-01 · Initialization and gate tested separately
HLR-02 | SYS-10 SYS-11 | Reject unhealthy, missing, nonfinite, future, repeated or out-of-sequence inputs and frames older than 2.5 ms at acquisition. | D | UT FI | PASS → [PASS](evidence.md) · TH-02 · Channel faults, age and ordering
HLR-03 | SYS-10 SYS-05 SYS-06 | Accept only the approved calibration identity, units, dimensions, integrity check and operating domain for the synchronized mode. | D | REV FI | PASS → [PASS](evidence.md) · TH-03 · Profile binding, units, shape and domain
HLR-04 | SYS-02 SYS-03 SYS-04 SYS-09 | Form trim using only present load estimate and reference, and schedule the local prediction model from sensed speed. | B | UT SIM | PASS → [PASS](evidence.md) · TH-04 · TM-02 through TM-04
HLR-05 | SYS-02 SYS-03 SYS-04 | Compute a unique regularized minimum for a single held fuel correction over a 50 ms prediction horizon. | B | ANA UT | PASS → [PASS](evidence.md) · TH-05 · Quadrature and independent least squares
HLR-06 | SYS-05 SYS-06 SYS-07 SYS-08 | Select the nearest admissible fuel demand under simultaneous amplitude, thermal and surge constraints. | B | UT SIM | PASS → [PASS](evidence.md) · TH-06 · Feasible projection and invalid interval rejection
HLR-07 | SYS-07 SYS-04 | Propagate the valve state with the configured physical lag and bounded rate while retaining nominal lag in prediction. | B | UT SIM | PASS → [PASS](evidence.md) · TH-07 · TM-14 and V3
HLR-08 | SYS-02 SYS-03 SYS-08 | Correct steady error using the selected configuration’s anti-windup rule at amplitude and rate limits. | B | UT SIM | PASS → [PASS](evidence.md) · TH-08 · TM-15 and TM-16
HLR-09 | SYS-11 | Invalidate the transaction and request TRIP on undefined arithmetic, invalid bounds or a nonfinite intermediate before committing any new state. | D | FI UT | PASS → [PASS](evidence.md) · TH-09 · Invalid command and zero derivative on rejection
HLR-10 | SYS-11 SYS-14 | Deliver one coherent sequence-numbered output by each 2.5 ms deadline or trigger the independent missed-frame response. | D | TIM HIL | OPEN → [OPEN](evidence.md) · TH-10 · No target timing evidence
HLR-11 | SYS-11 SYS-12 | Latch TRIP, retain the first failure reason and require an explicit healthy synchronized reset followed by a new valid frame before RUN. | D | FI HIL | PASS → [PASS](evidence.md) · TH-11 · First cause and recovery
HLR-12 | SYS-14 SYS-08 | Record SYS-14 fields with a frame sequence and distinguish limiter selection from measured threshold violations. | D | UT HIL | PARTIAL → [PARTIAL](evidence.md) · TH-12 · Offline flags only
HLR-13 | SYS-13 SYS-11 | Yield normal authority on assertion of the independent protection discrete, irrespective of tracking error or reset. | D | FI HIL | PASS → [PASS](evidence.md) · TH-13 · Protection discrete only. Physical path pending
HLR-14 | SYS-15 SYS-11 | Raise the actuator fault when absolute measured position residual exceeds the approved tolerance continuously for the approved dwell. | D | ANA FI HIL | OPEN → [OPEN](evidence.md) · TH-14 · No measured position interface

Revision 2 implements the [logical frame receiver](../controllers200/mpc_frame.m) with explicit validity, first-fault latching and qualified reset. B and D identify requirement origin. The receiver and continuous initialization were exercised separately. See [interface assumptions](changes.md) and [frame results](frames.csv). Physical intervention, position feedback, hardware timing and integration remain open.
