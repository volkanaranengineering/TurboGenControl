# System verification procedures

[Requirements](system.md) · [Common test protocol](README.md) · [Archived evidence](evidence.md)

For C, V and H use the frozen MPC settings and [reproduction sequence](../REPRODUCE.md). Reset between cases. Export time, reference, physical and filtered speeds, metered flow, gas path, electrical outputs and limiter channels before scoring. Reject invalid runs using the runner checks. Use actual frame times for target tests. Begin fault injections on a protected bench with simulated actuators. A second operator records the independent monitor and actuator response.

Test | Stimulus and procedure | Acceptance and retained evidence
---|---|---
TS-01 | Initialize C and H twice, once after a disturbed run. Compare initial N, r and flow with their trim files before changing demand. | Both starts meet SYS-01 tolerances. Save first frames and state dumps.
TS-02 | Replay C at nominal settings. Recompute N−r across all 16001 samples including dwell. | RMSE ≤0.20 and peak ≤0.50 rpm. Save signed peak, time and residual plot.
TS-03 | Replay H including the 1–1.5 s acceleration and 7–7.3 s unloading. Score all 6001 samples. | RMSE ≤260, peak ≤1500 and final absolute error ≤1 rpm. Save peak time, sign and final sample.
TS-04 | Restore C before each change. Apply inertia ×0.8/1.2, valve 60 ms, heating value ×0.95/1.05, recorded 2 rpm RMS noise and load estimate ×0.95/1.05 separately. | For each case require ≤2.6, ≤36 and ≤0.60 rpm for full RMSE, peak and RMSE from 220 s. Retain all vectors and worst indices.
TS-05 | Rescore C, V and H from corrected flow, speed and pressure ratio. Check map coverage. Repeat with alternate peak data. | Zero nominal samples below 15%. Record both minima and durations separately. Flag alternate failures for model review.
TS-06 | Extract station 4 total temperature in Rankine, divide by 1.8, compare with CSV and count excursions in every case. | Zero samples above 1350 K and conversion discrepancy ≤1e−6 K. Save maxima and times.
TS-07 | Convert recorded flow to lbm/s. Check extrema and absolute first differences divided by elapsed time. Exercise upward and downward stops on a valve bench at both lags. | Within calibrated bounds and R with numerical allowances 1e−9 lbm/s and 1e−6 lbm/s² in simulation. Bench uncertainty envelope must lie inside limits. Retain calibration and traces.
TS-08 | Derive H flags independently from raw and paired caps per MPC-17. Sum left intervals and inspect the final frame. | Both durations positive, both flags clear at end. Save transition list and compare to logged flags exactly.
TS-09 | Sweep C and H load knots and intervening samples on model and generator emulator. Compare delivered watts with the interpolated demand and capture electrical validity bits. | Every absolute difference <200 W and all three feasibility bits true. Save worst mismatch and bit histories.
TS-10 | Inhibit one enable condition at a time at startup, then supply all together. Repeat with a mismatched profile. | No valid output before coherent approval. Only matching configuration enables RUN. Save enable truth table.
TS-11 | Inject stale speed, invalid trim arithmetic and a stopped processor separately just before and after a frame boundary. Measure from detection or deadline expiry. | Receiver rejects normal authority and latches protection within 2.5 ms in every case. Retain scope traces and timing uncertainty.
TS-12 | Trip while tracking, restore input without reset, reset under fault, reset unsynchronized, then reset healthy with a fresh frame. | Only the final sequence permits re-entry after revalidation. Save state trace.
TS-13 | With primary power removed, inject independent overspeed, thermal ramp and instability signatures separately and with a stuck primary valve. Sweep approved trip points and worst sensor errors. | Independent path completes approved physical response within each allocated time. Retain independent power, sensor and final-element records. Blocked by A1–A3.
TS-14 | Capture normal, clipped, tied, stale and trip frames with recorder backpressure. Compare sequence and every SYS-14 field against an independent bus capture. | No missing, torn or misattributed field. Retain decoded packets and differences.
TS-15 | Inject stuck-high, stuck-low and slow valve responses. Cross position tolerance by one instrument increment for dwell minus, equal to and plus one frame. | No early fault, latch at dwell for sustained excess and request protection within allocated deadline. Save residual and timing history. Blocked by A2–A3.
