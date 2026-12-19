# TG200 hot-altitude limit test

Run build_stress, run_stress and stress_report in this directory in a fresh MATLAB R2018b session with the [project dependencies](../README.md). Run python stress_plot.py with NumPy, Pillow and Segoe UI for the figure and independent CSV checks. stress_map.m is an optional exploratory check of the equal-speed boundary.

## Single cycle

The 15 s cycle uses a warm synchronized TG200 at 20,000 ft, ISA +20 C. It is a synthetic stress test. The solver runs at 400 Hz. The model interpolates between these knots. The full 6,001-sample schedule is in stress_cycle.csv.

| Time (s) | Command (rpm) | DC load (kW) |
|---:|---:|---:|
|0|43000|150|
|1|43000|150|
|1.5|45000|170|
|5|45000|170|
|5.3|45000|200|
|7|45000|200|
|7.3|45000|150|
|9|45000|150|
|12|43000|150|
|15|43000|150|

## Controller changes

The earlier climb's constant ceilings cannot independently constrain fuel. Here all three controllers use common speed-dependent limits computed by matching the refined gas path at fixed compressor Rline. At 90 rpm increments, the surge guard uses a 15.05% modeled margin and the thermal guard uses 1349 K. If the thermal target lies beyond the compressor map at low speeds, its nonbinding entry uses the valve maximum. Linear interpolation uses filtered speed. The two ceilings cross at about 43,790 rpm. Actual T4 and margin are assessed independently at the original 1350 K and 15% thresholds. The alternate peak curve is a sensitivity check only. Neither line establishes physical surge onset.

The common quadratic trim map and local acceleration derivatives are recalibrated at nine feasible hot-altitude operating points. The three feedback laws retain the previous tuning choices (MPC 50 ms horizon, PI proportional gain 0.00009 and 60 ms DOB, structured H-infinity weight 32 with resynthesis at 43000, 44000 and 45000 rpm). See [six-controller methods](six_methods.md) for the synthesis and original controller definitions. The model and the original climb control files remain unchanged.

The stress_pilot folder preserves preliminary runs on the same command with the previous tracking back-calculation. MPC and PI + DOB reached both ceilings. H-infinity reached only the surge guard, peaked at 44164 rpm, dropped below the calibrated ceiling schedule during deceleration and ended 383 rpm low. The final comparison applies identical conditional integration to all three controllers. The integral contribution freezes when it would push farther into saturation or a slew limit. These results therefore describe a common protection revision evaluated on the same test used to develop it.

## Reading the outputs

Speed error is actual minus commanded shaft rpm. RMSE uses the full 6,001 samples. The peak column reports maximum absolute error. An active guard means the raw request exceeds its fuel ceiling and that ceiling is the more restrictive one. The downstream valve retains its physical lag and rate limit. A violation means actual simulated T4 exceeds 1350 K or margin falls below 15%. Each duration counts left-endpoint states over 2.5 ms intervals. In stress_events.csv modes 1, 3 and 4 denote MPC, PI + DOB and H-infinity. Events 1 and 2 denote surge and temperature limiting, 3 and 4 denote their respective violations. Fuel diagnostic signals are in lbm/s. Actual fuel flow is in kg/s.

The runner checks time coverage, gas-path solver residual, compressor and turbine map coverage, electrical map and voltage feasibility, load delivery and inlet temperature. The report checks speed schedule coverage, the logged fuel selector and activation of both guards. This is one deterministic simulation at one atmosphere. It cannot verify hardware safety or general robustness.
