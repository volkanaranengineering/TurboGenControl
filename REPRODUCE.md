# Reproduction and data guide

Mode 1 now installs the [native Simulink controller](controllers200/NATIVE.md) in memory. Run [verification](assurance/verification.md) in fresh directories. The comparison runners regenerate mode 1 MAT files. Use revision 2 for historical S-function replay.

## Inspect the saved study

The [thesis](thesis/TurboGenControl.pdf) and [second technical review](reviews/round-2.md) accompany the MATLAB sources and results. This is a TG200 control study. The refined plant is supplied as an input. Unrelated TG400 designs, other vehicle studies, earlier mechanical optimization stages, local compiler products and simulation caches are outside the archive.

From MATLAB R2018b, start in the repository root and run the following to recompute selected metrics without rerunning Simulink. This writes the adaptive diagnostic traces and pilot summary from their saved MAT files.

~~~matlab
cd tools
audit_data
cd ..
~~~

The check reads 54 comparison rows, 18 tuning rows (including the same six nominal winners), three stress histories, two additional adaptive lag runs, the pilot and the baseline mission. It compares speed errors and selected extrema to the exported tables. See [audit source](tools/audit_data.m) and [recorded output](tools/data_check.log). An earlier or interrupted result file with the same name could be mistaken for a cached run. Use a fresh copy for simulations.

## Build the plant

Use MATLAB R2018b, Simulink, a compatible MEX C compiler and [T-MATS v1.3.3](https://github.com/nasa/T-MATS/releases). Build the upstream library per its instructions. Set the environment variable TMATS_ROOT to the absolute path of its Trunk folder containing TMATS_Library and TMATS_Tools. No API keys, GitHub credentials or other private configuration are required to simulate. Start from the root of this repository.

~~~matlab
cd TG200
build_properties_revb
build_nozzle_benchmark
load_design
assert(D.electrical_W == 200000)
cd ..
~~~

The tests used Windows and a MinGW64 installation that produced an unsupported-version warning in R2018b. The local wrappers compiled successfully. Use a supported compiler for a new installation. The Simulink preload callback loads final_design.mat. Generated MAT files may retain legacy local path fields. The setup routine resolves libraries from TMATS_ROOT. Do not run plant redesign scripts against this snapshot.

## Regenerate without overwriting archived experiments

Make a disposable working copy. Keep the TG200 directory, the mission30 scripts and all controller sources. Start the simulation copy with no MAT files in controllers200. The existing case filenames are an intentional resume mechanism. The source snapshot can also be used to rerun a single stress law with run_stress(1) in controllers200, which overwrites stress1.mat in that copy. The pilot and superseded governor files are historical evidence. The final code generates the revised configuration only.

From the repository root in fresh MATLAB sessions as needed, first generate the mission and common trim. The full mission replay is optional for the shorter control studies. The generator uses only the TG200 branch when passed 200.

~~~matlab
cd mission30
screen30(200)
replay30(200)
compare30(200)
cd ../controllers200
calibrate200
compare200
summarize200
six_run(4:6,0,1:3)
j = six_summary(true)
for m = 1:6
    six_run(m,1:8,j(m))
end
six_run(2,3,1:2)
lag_check
six_summary
build_stress
run_stress
stress_report
~~~

The study selected trials [3 3 2 3 3 3]. Codes 1–6 denote MPC, adaptive, PI+DOB, H-infinity, inverse+ESO and governed PI. Case 0 denotes the tuning cycle. Cases 1–8 follow Table 3's test protocol in Section 8. Mode 6 uses governed_TRIAL_CASE.mat. The original six_6_* files are excluded. The [stress event codes](controllers200/stress_notes.md) differ from variation cases.

Full-resolution short-run MAT arrays store time, delivered load, speed reference, shaft speed, signed error, fuel in kg/s, T4 in K, nominal and alternate margin in percent, bus voltage, normalized compressor speed, pressure ratio and corrected flow. Stress arrays add raw fuel, surge cap, thermal cap and selected command in lbm/s. CSVs label fields explicitly. Controller code uses lbm/s and the kg conversion factor is 0.45359237.

## Rebuild the publication

Use Python 3 with NumPy 2, Pillow and ReportLab plus Windows Segoe UI and Cambria fonts. From the repository root, after the data audit, run

~~~text
python controllers200/six_plot.py
python controllers200/stress_plot.py
python tools/plots.py
python tools/publish.py
python tools/plots_tr.py
python tools/publish.py --tr
~~~

The first two scripts check exported summaries against selected traces. The English publishing command reads [study.txt](thesis/study.txt) and generates the [PDF](thesis/TurboGenControl.pdf), [full Markdown thesis](thesis/THESIS.md) and [English README](README.en.md). The final two commands use the same simulation data and [Turkish source](thesis/study.tr.txt) to generate localized figures, the [Turkish PDF](thesis/TurboGenControl-TR.pdf) and [full text](thesis/TEZ.md). The [Turkish repository overview](README.md) is maintained separately because it also covers the later MPC corrections, verification trials and safety analyses. Regenerating figures on other platforms may change fonts and antialiasing. Keep the archived pilot files available to audit the original design.

## Provenance

The TG200 model is adapted from the T-MATS example. See the [upstream license](TG200/LICENSE-TMATS.txt) and [source modification notes](TG200/native_nozzle/README.md). This repository does not include a MATLAB installation or the full upstream toolbox. The upstream license applies to its covered components. No separate license for original study materials is granted here.

For independent margin rescoring, link checks and PDF validation, install pypdf alongside NumPy and run python tools/check.py from the repository root.
