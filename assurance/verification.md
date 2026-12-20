# Verification execution record and reproduction

[Results](evidence.md) · [Summary](README.md) · [Traceability](trace.csv)

## Baseline and procedure

The original plant and calibration baseline is [215b0f1](https://github.com/volkanaranengineering/TurboGenControl/tree/215b0f1037c008edffeb4774a5982b21bc1559c6). Use the revised controller files in this checkout. Use Windows MATLAB R2018b, Simulink, the [TG200 build procedure](../REPRODUCE.md) and T-MATS v1.3.3. The earlier local MEX build used a compiler that produced an unsupported-version warning. This is a research environment.

1. Prepare the plant and libraries. Keep the versioned setup MAT files. Do not reuse prior case files. From the repository root start two clean MATLAB processes. In each run the following and retain its distinct absolute output path.

~~~matlab
addpath(fullfile(pwd,'assurance'))
folder = run_model
~~~

2. Require SIMULATIONS COMPLETE from both processes. In a MATLAB session with the same assurance directory on the path, pass those two absolute paths as folderA and folderB.

~~~matlab
score_model(folderA,folderB)
native_tests
native_boundaries
component_tests
frame_tests
capture_model
~~~

3. Require NATIVE TESTS COMPLETE, BOUNDARIES COMPLETE, capture completion, SCORE COMPLETE, COMPONENTS COMPLETE and FRAMES COMPLETE. Inspect controller exceptions before accepting any output. From the repository root run the following with Python 3. The report program rewrites requirement result columns, trace.csv and evidence.md. The [cross-check](check.py) verifies trace links and compares four metrics per case against the thesis records. Review differences under change control. It does not authorize release.

~~~text
python assurance/report.py
python -X utf8 assurance/publish_trace.py
python assurance/check.py
~~~

[run_model.m](run_model.m) creates empty directories alongside TG200, copies the SLX, MATLAB source and both setups, then calls [six_run](../controllers200/six_run.m) and [run_stress](../controllers200/run_stress.m). Fresh runs use the six-controller mode 1 trial 3 implementation for both nominal and perturbed climb cases. The earlier nominal tuning record used speed200. Both runners use fixed-step ode4 at 2.5 ms. The [transcript](runs.txt) retains the run sequence with local paths removed. Clock readings come from the host. Each set contains 150,010 samples.

[score_model.m](score_model.m) requires identical arrays between repeats, recomputes both margin curves, speed error, valve bounds, rate, load mismatch, threshold counts and H selector consistency. Case IDs 0, 1–8 and 9 denote C, V and H respectively. Non-H selector fields are placeholders of zero. The table uses seconds relative to each run, rpm, kelvin, percent, watts, lbm/s and lbm/s². The transient files stay in the simulation directories. The versioned [model results](model.csv) store extrema and scalar checks. The original [climb history](../controllers200/MPC.csv) and [hot history](../controllers200/stress_MPC.csv) remain separate study records.

## Component harness and tolerances

[component_tests.m](component_tests.m) uses the historical MATLAB sampling adapter and reference law directly for ordinary and rejection vectors. The state initialization is extracted from each S-function. A disposable copy of the law supports internal injection of S, y, Q, raw and lost immediately before use. It also extracts the offline flag equations without the whole-cycle assertion requiring both guards to occur. The synthetic vectors test individual branches, not an engine operating point. This harness depends on the baseline source layout. Review extraction and injection sites after source changes.

Use absolute tolerance 1e−10 plus 1e−9 times the absolute expected value for component floating-point comparisons unless a test specifies a different threshold. Require exact Boolean flags, array lengths and discrete decisions. Independent quadrature and matrix exponentials use MATLAB double precision. Timing and map residual checks are implemented in the runners. Grid and recorded error tolerances are 1e−8 in the respective units, margin reconstruction tolerance 1e−7 percentage points and maximum gas-path residual 1e−9. No tolerance relaxes the 15% or 1350 K decision.

The [receiver harness](frame_tests.m) calls the separate MATLAB receiver with synthetic packets. Inspect [all vectors](frames.csv), including omitted output and phase offsets, first-fault retention, sequential recovery and independent least squares. A rejected computation must raise a trip, clear validity, return NaN as an unusable command sentinel and release no derivatives. A NaN in the calibration fails profile comparison before the arithmetic stage. A separate finite extreme coefficient exercises downstream overflow.

### Revision 3 execution notes

The model-level runner now substitutes the [SLX controller](../controllers200/NATIVE.md) for mode 1. The original ten-state initialization remains a reference test. The SLX initializes its two active integrators under BLK-02. The separate receiver was not inserted into the continuous-time loop.

The [direct harness](native_tests.m) instruments the saved model in memory, taps both state derivatives and checks its first evaluation against the MATLAB reference. The [boundary harness](native_boundaries.m) copies named subsystems into disposable Simulink harnesses and applies time series. These isolate individual blocks from the gas path. Some unobserved outputs and inherited sample times produce harness warnings. The first preflight test expected a different MATLAB assertion identifier for a rejected nonfinite fit. The loader now uses a consistent assertion. An earlier injection also exposed a NaN lookup warning. A dedicated index guard now supplies a finite index on that inactive path while the validity gate rejects the original speed.

Two original native series used separate empty folders. After the index guard was added, the final ten cases were run across three fresh folders. Use run_model(1), run_model(2), run_model(3) for C and V1–4, V5–8, and H respectively, or run_model without arguments for a single full series. For the [extended comparison](audit_native.m), pass the final folder, both initial native folders and an archived revision 2 simulation directory. Each may be a three-element cell array of split folders. An earlier revision can be rerun in a separate [revision 2 checkout](https://github.com/volkanaranengineering/TurboGenControl/tree/1fdab557e7a74a14c71011f9d5291dfdcdf19f4d). The [replay table](native_replay.csv) compares every sample. TB-12 separately checks four aggregate metrics against [revision 2](v2/model.csv).

### Isolating the last noise interval

In a fresh process with assurance on the path, call `check_endpoint(nativeV6Dir,revision2V6Dir)`. Supply the two run directories containing six_1_3_6.mat, with revision 2 runner sources and setup.mat in the latter. The [experiment](check_endpoint.m) patches a disposable copy of the old noise adapter only. It asserts that exactly the final row exceeds 1e−6 in the original comparison and checks every column after correction. Time in [endpoint.csv](endpoint.csv) includes the 218 s mission offset. The [reference adapter](../controllers200/mpc_sample.m) also corrects the analogous upper index for the last C load interval (40 instead of 39 for 41 inputs). The production simulation fixture uses native lookup blocks in both cases. BLK-03 covers interpolation and BLK-12 retains the original four metric thresholds.

## Limits on evidence

- The [component table](components.csv) groups several inputs in some rows. A zero denotes a counterexample. The [report script](report.py) propagates selected failures to affected parents. It checks test identifiers and parents. Human review is still needed for allocation completeness.
- TS-01 uses repeated fresh starts, not a retained-memory hardware restart. TS-06 uses each runner’s station-4 conversion. TS-07 and TS-09 cover model portions only. TH-04 through TH-09 use component evidence and integrated runs where available. Tests targeting absent functions remain open or partial.
- TM-05 checks the fixture against the runner horizon. TM-08 uses the exact matrix exponential as a second prediction method. TM-09 checks two analytic solutions. TM-18 uses representative invalid parameters and overflow. Unexecuted boundary combinations, recovery sequences, hardware and independent reviews remain in the procedure set.
- Neither the independent protection path nor a digital target is present. No real fault was imposed on hardware. The observations cannot establish fault rates, safe failure behavior, intersample extrema or certification compliance.

[Input fingerprints](inputs.sha256) identify the selected model, controller, map and setup files on the execution host. The hashes describe the final files. These identify the final native build. The two preliminary native runs preceded the NaN index guard. Text file hashes can change with checkout line endings.
