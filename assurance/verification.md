# Verification execution record and reproduction

[Results](evidence.md) · [Summary](README.md) · [Traceability](trace.csv)

## Baseline and procedure

The control, plant and calibration baseline is [215b0f1](https://github.com/volkanaranengineering/TurboGenControl/tree/215b0f1037c008edffeb4774a5982b21bc1559c6). Use Windows MATLAB R2018b, Simulink, the [TG200 build procedure](../REPRODUCE.md) and T-MATS v1.3.3. The earlier local MEX build used a compiler that produced an unsupported-version warning. This is a research environment.

1. Prepare the plant and libraries. Keep the versioned setup MAT files. Do not reuse prior case files. From the repository root start two clean MATLAB processes. In each run the following and retain its distinct absolute output path.

~~~matlab
addpath(fullfile(pwd,'assurance'))
folder = run_model
~~~

2. Require SIMULATIONS COMPLETE from both processes. In a MATLAB session with the same assurance directory on the path, pass those two absolute paths as folderA and folderB.

~~~matlab
score_model(folderA,folderB)
component_tests
~~~

3. Require SCORE COMPLETE and COMPONENTS COMPLETE. Inspect controller exceptions before accepting any output. From the repository root run the following with Python 3. The report program rewrites requirement result columns, trace.csv and evidence.md. The [cross-check](check.py) verifies trace links and compares four metrics per case against the thesis records. Review differences under change control. It does not authorize release.

~~~text
python assurance/report.py
python assurance/check.py
~~~

[run_model.m](run_model.m) creates empty directories alongside TG200, copies MATLAB source and both setups, then calls [six_run](../controllers200/six_run.m) and [run_stress](../controllers200/run_stress.m). Fresh runs use the six-controller mode 1 trial 3 implementation for both nominal and perturbed climb cases. The earlier nominal tuning record used speed200. Both runners use fixed-step ode4 at 2.5 ms. The [transcript](runs.txt) retains the run sequence with local paths removed. Clock readings come from the host. Each set contains 150,010 samples.

[score_model.m](score_model.m) requires identical arrays between repeats, recomputes both margin curves, speed error, valve bounds, rate, load mismatch, threshold counts and H selector consistency. Case IDs 0, 1–8 and 9 denote C, V and H respectively. Non-H selector fields are placeholders of zero. The table uses seconds relative to each run, rpm, kelvin, percent, watts, lbm/s and lbm/s². The transient files stay in the simulation directories. The versioned [model results](model.csv) store extrema and scalar checks. The original [climb history](../controllers200/MPC.csv) and [hot history](../controllers200/stress_MPC.csv) remain separate study records.

## Component harness and tolerances

[component_tests.m](component_tests.m) extracts the initialization and mode equations from the MATLAB S-functions into temporary functions, replacing the Simulink block with a structure. It exposes intermediate values and permits optional substitution of S, y, raw and lost immediately before use. It also extracts the offline flag equations without the whole-cycle assertion requiring both guards to occur. The synthetic vectors test individual branches, not an engine operating point. This harness depends on the baseline source layout. Review extraction and injection sites after source changes.

Use absolute tolerance 1e−10 plus 1e−9 times the absolute expected value for component floating-point comparisons unless a test specifies a different threshold. Require exact Boolean flags, array lengths and discrete decisions. Independent quadrature and matrix exponentials use MATLAB double precision. Timing and map residual checks are implemented in the runners. Grid and recorded error tolerances are 1e−8 in the respective units, margin reconstruction tolerance 1e−7 percentage points and maximum gas-path residual 1e−9. No tolerance relaxes the 15% or 1350 K decision.

The baseline returns no rejection or validity field. An invalid vector that returns an ordinary demand or nonfinite raw value without explicit rejection fails the corresponding negative test. A finite clipped number is insufficient evidence of correct fault handling. A harness exception halts the run and requires investigation. The procedure must be adapted to any future supervisor interface before retesting.

## Limits on evidence

- The [component table](components.csv) groups several inputs in some rows. A zero denotes a counterexample. The [report script](report.py) propagates selected failures to affected parents. It checks test identifiers and parents. Human review is still needed for allocation completeness.
- TS-01 uses repeated fresh starts, not a retained-memory hardware restart. TS-06 uses each runner’s station-4 conversion. TS-07 and TS-09 cover model portions only. TH-04 through TH-09 use component evidence and integrated runs where available. Tests targeting absent functions remain open or partial.
- TM-05 checks the fixture against the runner horizon. TM-08 uses the exact matrix exponential as a second prediction method. TM-09 checks two analytic solutions. TM-18 uses representative invalid parameters and overflow. Unexecuted boundary combinations, recovery sequences, hardware and independent reviews remain in the procedure set.
- Neither the independent protection path nor a digital target is present. No real fault was imposed on hardware. The observations cannot establish fault rates, safe failure behavior, intersample extrema or certification compliance.

[Input fingerprints](inputs.sha256) identify the selected model, controller, map and setup files on the execution host. Both working copies matched the listed controller inputs byte for byte. Text file hashes can change with checkout line endings.
