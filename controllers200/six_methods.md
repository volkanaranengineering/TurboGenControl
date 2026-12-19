# TG200 six-controller benchmark

## Reproduce

Use the R2018b and T-MATS setup in [the original study](methods.md). Run in this folder. The native model is modified only in memory. Keep the original run1_1.mat through run3_3.mat or regenerate those with calibrate200, compare200 and summarize200 before starting. Each simulation represents the same 40 s of mission time.

~~~matlab
six_run(4:6,0,1:3)
chosen=six_summary(true)
for m=1:6
    six_run(m,1:8,chosen(m))
end
six_run(2,3,1:2)
lag_check
six_summary
~~~

Run `python six_plot.py` with NumPy, Pillow and Segoe UI to verify the CSVs and create the scorecard and six_summary.csv. The long simulation calls can be split across fresh sessions. Existing six_MODE_TRIAL_CASE.mat files (governed_TRIAL_CASE.mat for the revised mode 6) are reused by name. Start in a clean copy without these cached files if changing controller code or parameters. Each file contains trace, controller configuration, case identifiers and maximum flow residual. Column order in trace matches the nominal CSVs. Cases 1 through 8 are specified in six_run.m. The per-process cache directories can be ignored.

## Experiment

All six modes use the same power request, speed schedule, ambient profile, initialization, quadratic trim feedforward, fuel amplitude and slew limits, 20 ms speed sensor and 2.5 ms solver step. Temperature and margin constraints use the original local model and limits in [methods.md](methods.md). Speed error uses actual shaft speed, including when noise is injected into controller feedback. The first three nominal sets come from the original study. The six-mode runner preserves those equations and adds perturbations. Each of the 18 tuning trials is ranked within its own architecture by full-cycle speed RMSE subject to the nominal screens. The 54 comparison rows consist of six winners and 48 perturbed replays. The extra valve trials are diagnostic and excluded from ranking.

## New control laws

**4. Scheduled structured H-infinity.** At the midpoint speed and plus or minus 125 rpm, the frozen feedback model is g / [(s-a)(1+0.03s)(1+0.02s)] using the calibrated local shaft derivatives. The controller structure is Kp + Ki/s + Kd s/(1+0.01s). Derivative action uses measured speed to avoid setpoint kick. Positive gains minimize the peak Euclidean norm of the stack [(0.35+w/s) S, 2200 K S, (0.3+s/65) T], where S and T are sensitivity and complementary sensitivity. The tuning weights w are 8, 18 and 32 rad/s. A local log-gain search rejects unstable linear closed loops, evaluates 450 log frequencies and checks the resulting gains on 30,000 points from 1e-5 to 1e6 rad/s. The gains interpolate with measured speed. The grid peak in hinf_gains.csv is a numerical estimate for each frozen feedback loop. It provides no certificate for the nonlinear scheduled plant.

**5. Nonlinear dynamic inversion with ESO.** The inverse uses the calibrated quadratic steady fuel surface, with its local slope converting requested shaft acceleration to equivalent generator load. The underlying acceleration gain comes from rematching net shaft power at each trim and dividing by J times angular speed. The controller evaluates the quadratic fuel change at the equivalent load increment clipped to +/-50 kW. This is a local inverse, with extrapolation possible outside the 180-200 kW calibration band. The two observer states are speed and lumped acceleration disturbance. The innovation gains are 2w and w squared. Feedback and observer bandwidth pairs are (10,12), (18,18) and (26,24) rad/s, with integral correction. See new_laws.m.

**6. Scheduled PI with reference governor and min-max protection.** The proportional gain is the chosen bandwidth (12, 22 or 32 rad/s) divided by scheduled acceleration gain. Ki is four times Kp. The governor predicts the fuel state 120 ms ahead with frozen speed, constant error and valve lag. It clips the error fraction against the bound in the direction of the predicted move. This cannot guarantee feasibility when the free prediction is outside the band. Min-max selection applies local estimated T4 and margin limits, a +/-1000 rpm/s model-based acceleration envelope, physical fuel bounds and anti-windup. The nominal global caps apply to all six. Neither the hypothetical margin line nor measured T4 is fed back directly. Protection relies on local estimates.

**Governor revision.** The initial +/-300 rpm/s envelope failed the map check at 95% LHV (more6.log). The approximate 5% fuel correction alone corresponds to about 650 rpm/s in the nominal shaft model, beyond that design's authority. The final envelope was widened to +/-1000 rpm/s and the full mode 6 tuning and robustness sweep repeated with unchanged T4 and surge floors. The original six_6_* files are excluded. Because this revision used knowledge of the low-LHV case, the robustness results are engineering tests, not independent validation.

## Robustness protocol

Each replay changes one factor. Controller gains and nominal prediction models stay fixed. The actual plant uses 80% or 120% total shaft inertia, a doubled valve time constant (60 ms), or 95% or 105% burner lower heating value (LHV). For sensor noise, one seeded Gaussian vector with zero sample mean and exactly 2 rpm RMS is linearly interpolated between solver timestamps after the speed sensor. For load estimate bias, the controller load estimate (also used in the NDI gain fit) is scaled to 95% or 105% while the generator follows the original demand. All perturbations apply from the first instant without retrimming. Initial mismatches therefore contribute to full-cycle metrics. late_RMSE_rpm starts at 220 s, after two seconds, and includes both load ramps. It is a diagnostic only.

The nominal 15% surge floor is an assumed screening criterion. The alternate compressor peak line re-scores the same flow, pressure ratio and corrected speed at every timestamp. It does not change the plant or predictions. Neither line has rig validation. The common fuel cap sample count records actual valve flow at the shared ceiling and cannot establish whether every internal governor bound was inactive. No combined uncertainty, other mission segments, hardware noise spectrum or hardware-in-the-loop tests are included. The results describe this tuning cycle only.

