# Revision 2 · MPC correction and regression assessment

[Summary](README.md) · [Comparison](evidence.md) · [Original revision](https://github.com/volkanaranengineering/TurboGenControl/tree/29480c9bd2fb8eb2642a3dca19fc3a47f9b80f0d/assurance)

The requirement statements, performance thresholds, plant, tuning and calibration data are unchanged. [Original dispositions](before/trace.csv), [component failures](before/components.csv), [model metrics](before/model.csv), [input identities](before/inputs.sha256) and [transcript](before/runs.txt) are preserved. All statuses apply only to the exercised scope.

## Eleven failed allocations

Requirement | Revision 1 observation | Revision 2 implementation and test
---|---|---
SYS-10 | Invalid data could produce fuel authority | TS-10 checks cold inhibit, healthy synchronization and invalid startup with the logical receiver.
SYS-11 | No explicit request on invalid data | TS-11 exercises invalid speed, missing output and arithmetic overflow at −1, 0 and +1 µs relative to a logical deadline. The receiver trips on its first detection tick. The longest simulated delay from injection is 2499 µs.
HLR-02 | A nonfinite speed or reference could reach selection | TH-02 checks each data channel, health, timestamp age, monotonic time and sequence order.
HLR-03 | A corrupted map could be used | TH-03 compares the complete supplied profile to the separately loaded reference and tests units, dimensions, corruption and operating edges.
HLR-05 | The solution was undefined at singular local coefficients | TH-05 independently minimizes the augmented least squares problem at three errors per profile. TM-07 checks coefficient limits by quadrature.
HLR-06 | A crossed interval returned the minimum | TM-13 retains projection tests and now requires rejection when the lower limit exceeds either cap.
HLR-09 | Nonfinite intermediate could leave a usable demand | TH-09 checks rejection before derivative release. The caller receives invalid output, a trip request and zero candidate derivatives.
MPC-07 | Cancellation and division by zero | TM-07 exercises both exact limits and both sides of each singularity in C and H.
MPC-12 | Grid defects and speeds outside H were accepted | TM-12 covers out-of-range speed, missing, shifted, repeated and nonfinite entries.
MPC-13 | A 0.014 ceiling with 0.015 minimum returned 0.015 | TM-13 now returns invalid with no numerical command on that vector.
MPC-18 | Zero lag and unbounded arithmetic were accepted | TM-18 covers invalid lag and rate, overflow, nonfinite gains and denominator cases at 999999 and 1000000.

## Architecture and evidence boundary

The [shared law](../controllers200/mpc_law.m) returns a complete candidate or rejects it. The three MATLAB S-functions call the [continuous adapter](../controllers200/mpc_sample.m). A rejected evaluation stops the simulation with TG200:MPCTrip before derivative assignment. This avoids inventing physical fallback commands. The [frame receiver](../controllers200/mpc_frame.m) calls the same law using current packet values. It is a separately exercised software model. The continuous solver has no packet bus or hardware watchdog. The receiver must be integrated and tested on the target before operational use.

The [profile loader](../controllers200/mpc_profile.m) builds reference data from a controlled setup. The comparison detects divergence from that copy. It cannot detect identical corruption of both copies or establish authenticity. Bench domains are C power estimate 171–210 kW including bias tests, reference within 125 rpm of the C centre, H demand 150–200 kW and 43000–45000 rpm, sensed H speed 42660–45540 rpm. These are study ranges pending installation approval. The C gain coordinate saturates. A plausible but biased speed remains a hazard.

The receiver needs a trusted caller to invoke it at each deadline, passing an empty packet on omission. Timestamp and sequence counters are nonnegative integer-valued doubles, strictly increasing with no wrap in the test window. The first failing mask is latched. Bits 1, 2, 4, 8, 16, 32, 64 and 128 denote incomplete packet, configuration mismatch, unhealthy data, chronology, protection or invalid reset, synchronization loss, demand domain and computation rejection. Independent input checks can combine. Downstream computation is suppressed after an input failure. A healthy reset release followed by an explicit synchronized reset enters INHIBIT. Another valid fresh frame is required for RUN.

## Remaining work

Demonstrate independent action and response time with the real metering system, verify measured position and hardware deadlines, and obtain compressor and thermal data. The frame tests demonstrate logic under a simulated clock. They provide no execution-time, processor independence, structural coverage or physical recovery credit. The alternate surge curve still gives a materially different result. No failure frequency or assurance level has been inferred.
