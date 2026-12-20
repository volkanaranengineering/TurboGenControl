# Software high-level verification procedures

[Requirements](software.md) · [Common test protocol](README.md)

Drive the software interface with a deterministic clock, calibrated input records and a receiver observing validity independently. Use H at 43,000 rpm and 150 kW unless stated. Perturb one field at a time, then pair faults with a reset and a large tracking demand. Restore the baseline and clear test instrumentation between procedures. Retain input/output vectors, state transitions and actual versus expected timestamps.

Test | Stimulus and procedure | Acceptance and retained evidence
---|---|---
TH-01 | Prefill memory with nonzero patterns. Start C and H with warm discrete false then true and valid data. | Invalid until enabled. First states match MPC-01 exactly regardless of memory pattern.
TH-02 | For each input inject missing, unhealthy, NaN, ±Inf, sequence repeats and reversal. Exercise ages −1 µs, 0, 2499, 2500 and 2501 µs. | Only healthy finite ordered frames aged 0…2500 µs pass. Record rejection mask.
TH-03 | Load known good set, swap C/H, change units, corrupt a coefficient, truncate the grid and cross each approved domain edge by one input count. | Only approved intact in-domain sets enable control. Archive manifest comparison. Final domain and integrity scheme pending A3.
TH-04 | Hold current inputs fixed while changing later knots beyond the current interpolation interval. Then vary n alone and r alone. | No preview effect. Only n changes scheduling at fixed r,P. Match independent trim and gain calculations.
TH-05 | Sweep both profiles at trim and ±100 rpm error. Compare raw command with an independent scalar quadratic minimization. | Unique positive curvature, correct 50 ms endpoint and raw within common tolerance. Retain costs and minimizing input.
TH-06 | Sweep raw through both ceilings, valve minimum and maximum, including ties and a crossed interval. | Nearest feasible command for each valid interval. Invalid interval produces TRIP. Retain active-bound table.
TH-07 | Apply ±0.001 and ±0.010 lbm/s steps about a midpoint with both lags. Capture model derivative and prediction coefficients. | Derivative matches MPC-14, bounded by R. Prediction uses 30 ms in both runs.
TH-08 | Force upper and lower clipping and slew saturation for 100 ms each, reverse error and release. Run C and H. | Every derivative follows MPC-15 or MPC-16 including immediate permitted unwinding. Save b and lost.
TH-09 | Inject invalid divisor, overflow, inverted interval and NaN after trim. Snapshot controller memory before and after. | No candidate state or valid demand committed. TRIP and first-cause mask published.
TH-10 | Run maximum platform load with diagnostics, worst branches and interrupts. Delay one frame past deadline and halt producer. | One coherent output per healthy frame by 2.5 ms. External detection on omission, SYS-11 response within one further frame. Retain timing analysis and measurements.
TH-11 | Inject two simultaneous failures, then another fault, reset while faulty, clear, reset synchronized and submit next valid frame. | Original mask retained through fault. TRIP then INHIBIT then RUN only in qualified order.
TH-12 | Replay H events and synthetic equal caps, plus threshold excursions without clipping. Decode all recorder packets. | Match SYS-14 fields and sequence exactly for discrete data. No inferred physical violation from clipping alone.
TH-13 | Assert independent inhibit simultaneously with maximum positive error, reset and a valid computed demand. Remove inhibit without reset. | Normal authority suppressed in that transaction and remains latched until qualified recovery.
TH-14 | Apply position residual of both signs at tolerance and one count above. Interrupt persistence one frame early then hold through dwell. | No trip at equality or interrupted dwell. Fault on first sustained qualifying dwell. Record timer reset and fault time. Blocked by A2–A3.
