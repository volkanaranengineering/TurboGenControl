# Reproducing the TG200 controller comparison

Use MATLAB R2018b with Simulink and the T-MATS installation described in [the refined design](../README.md). From this directory in a fresh session run

~~~matlab
calibrate200
compare200
summarize200
~~~

Run `python plot200.py` with NumPy, Pillow and Windows Segoe UI fonts for the comparison figure. Build the MEX components from source as described in the reproduction guide. Calibration regenerates setup.mat. Each run writes runMODE_TRIAL.mat, with the trace, controller parameters and largest flow residual. For one run after calibration use e.g. `compare200(1,3)`. The full summary expects all nine files. The model is closed without saving. The original TG200 and mission files are unchanged.

## Test

Seconds 218 through 258 inclusive of [the mission](../mission30/TG200_mission.csv) contain a typical climb rejection, dwell and recovery with a changing speed setpoint. The power ramps are 200 to 180 kW over 220-224 s and 180 to 200 kW over 252-255 s. The other inputs follow the original interpolation and ambient tables. The local clock starts at zero, with shaft speed, gas path, fuel and electrical states initialized from a fresh steady trim at second 218. This excludes accumulated prior tracking error. Commands are shared with the electrical load at the current time. No future power samples or reference fuel history feed the controllers.

The native TG200_Refined model uses fixed 2.5 ms steps. Only the fuel S-function is replaced, in memory. All variants share the original valve lag, slew rate and amplitude bounds. The controller computes continuous state derivatives at the solver stages. A common back-calculation term accounts for clipped or slew-limited commands. The signed error in the exports is measured minus commanded rpm. RMSE is the square root of mean squared error over 16,001 equally weighted timestamps, including both endpoints and the long dwell. Peak error is the maximum absolute value. Shed and pickup extrema cover [220,252) and [252,258] respectively.

## Controller definitions

The common steady fuel estimate in lbm/s is a least-squares quadratic in normalized bus demand and scheduled speed, fitted to the refined cycle at 180, 190 and 200 kW at the start, middle and end atmospheres. The regressors are 1, u, v, u squared, uv and v squared. Here u is (kW - 190)/10 and v is (rpm - midpoint rpm)/125. Shaft acceleration derivatives come from finite perturbations of 0.001 lbm/s and 25 rpm with gas path rematched at constant shaft load. A linear fit schedules both derivatives on measured speed within the local range. This calibration is specific to this climb.

1. **Speed-scheduled linear MPC** freezes the local speed and fuel gains and current reference, predicts speed and first-order valve response at ten equally spaced points, and solves a scalar quadratic program with one held fuel move. It minimizes summed squared speed errors plus 1e6 times squared deviation from bias-corrected trim. Projection enforces the fuel box. The physical valve applies the slew limit. Integral bias gain is 0.00020. Trial horizons are 140, 80 and 50 ms.
2. **Adaptive quadratic** means a self-tuning second-order fuel surface with proportional feedback. Six online coefficient corrections follow a normalized error gradient with leakage 0.02/s. The adaptation rate equals six times the proportional gain.
3. **Quadratic feedforward + PI + disturbance observer** estimates equivalent fuel disturbance from low-pass filtered speed derivative and fuel deviation using the scheduled shaft model. Observer time constant is 60 ms. Integral gain equals four times proportional gain.

For modes 2 and 3 proportional gains are 0.00005, 0.00009 and 0.00014 lbm/s per rpm. Each mode selects its lowest passing RMSE among the three trials, with no claim of a global optimum. The same cycle is used for tuning and scoring. The comparison excludes measurement noise, actuator uncertainty, off-cycle robustness and hardware validation.

## Protection and checks

The design supplies the T4 threshold of 1350 K. A nominal 15% margin floor is an engineering assumption for this study. At each trim, local T4 and nominal margin slopes versus fuel give linearized fuel ceilings with 10 K and two percentage points of reserve. The minimum across trims for each constraint is used throughout this short segment. These are local feedforward guards. They do not directly sense T4 or surge, and extrapolated ceilings are not guaranteed safe outside the evaluated trajectory.

The independent sample checks follow [the project audit](six_run.m). Corrected inlet flow Wc uses station 2 mass flow, temperature and pressure. Margin in percent equals 100 times (peak PR times Wc divided by operating PR and peak Wc, minus one), interpolating peak PR and flow separately at instantaneous corrected speed. The nominal curve is peaks.csv. The alternate peak_sensitivity.csv is reported separately and excluded from the nominal pass flag. Neither curve is a measured surge line.

The runner checks full time coverage, inlet temperature, flow convergence, compressor and turbine map coverage, electrical flags and power delivery. The summary screens nominal T4, margin, fuel bounds and slew before ranking. The CSV mode numbers follow the list above. The reported cap time measures actual valve fuel at the tighter protection ceiling.

