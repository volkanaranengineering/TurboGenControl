# Second edition • review resolutions

The [first review](round-1.md) examined the evidence before drafting. The [second review](round-2.md) examined the complete draft. Both were conducted in a separate AI review session. This is an internal technical review. It does not imply academic peer review, certification or a hardware test.

| Finding | Applied change | Evidence |
|---|---|---|
| Margin interpretation | Abstract and Sections 3, 8 and 11 separate screening, command limiting and alternate-curve violations. | six_cases.csv and stress_results.csv |
| Ranking by time window | Section 8 separates average, worst full-window error, peak and worst error after two seconds. The latter can still contain residual mismatch. | six_summary.csv |
| In-sample selection and revisions | Sections 6, 7, 9 and 10 disclose reused waveforms, the original governor failure and common integration change. | more6.log, lag_check.csv and stress_pilot/stress2.log |
| Equation signs and scales | Sections 2–6 separate sensor feedback from shaft scoring, actual lag from predicted lag, governor fractions from feedback and the ESO gain fit from speed interpolation. | six_speed.m, new_laws.m and stress_speed.m |
| Trimmed versus fitted fuel | Section 3.3 now uses independently solved Y in the global caps and Section 6.4 retains the fitted F for the local governor. | calibrate200.m and new_laws.m |
| Log-gain parameters and units | Sections 5–6 give derivative, integral and adaptation units and explain the exponential gain transformation. | configure_six.m |
| Pilot schedule coverage and peak language | Sections 10 and 12 give the lookup interval, retained log, limits of attribution and separate positive and absolute peak conclusions. | stress_bounds.csv and pilot.csv |
| Reproducibility | The [guide](../REPRODUCE.md) includes T-MATS source dependencies, MEX commands, clean-run order, file selection and data-only checks. | [Audit log](../tools/data_check.log) and [replay log](replay.log) |

The post-review rebuild compiled the local MEX sources and replayed mode 1 on the aggressive cycle from the archived stress setup. All 17 recorded trace columns matched the archived array exactly at all 6,001 timestamps on this installation. This spot check does not cover all controller combinations. MATLAB warned about the local MinGW version. The archived audit compared selected metrics rather than every printed field.

The corrected equations and interpretation did not require changing the archived simulation results. The remaining major uncertainty is the compressor boundary. Neither modeled line has been verified against a measured surge line.
