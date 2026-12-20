# TG200 fuel-to-speed control

Tracking and protection in a 200 kW turbogenerator

[Thesis PDF](thesis/TurboGenControl.pdf) · [Full text](thesis/THESIS.md) · [Reproduction guide](REPRODUCE.md) · [Second review](reviews/round-2.md) · [Corrections](reviews/resolution.md) · [MPC requirements, verification and safety analyses](assurance/README.md)

Which fuel controller tracks a changing shaft-speed command most closely, and what changes when thermal and compressor limits restrict fuel? This study compares six laws on one 40 s climb segment and three of them on a separate 15 s acceleration. A 30-minute synthetic mission supplies the climb commands and the baseline operating context.

Scheduled linear model predictive control (MPC) recorded the lowest nominal climb RMSE at 0.1299 rpm. Quadratic feedforward with PI and a disturbance observer (DOB) minimized the worst full-window RMSE across eight variations at 2.252 rpm. Scheduled H∞ minimized the largest absolute excursion at 31.03 rpm. For five designs that excursion occurred within 0.12 s of applying a heating-value mismatch at initialization.

During aggressive acceleration, all three tested controllers limited fuel first for compressor margin and then for burner exit temperature. All stayed above the assumed 15% nominal margin floor and below 1,350 K. The alternate compressor curve placed every design below the floor for more than 5.5 s. The simulations demonstrate selector operation. Physical surge protection remains unverified.

![TG200 recovery](figures/recovery.png)

The same fuel ceilings produce similar initial speed deficits but different recovery trajectories. The red speed line marks the 45,000 rpm command. Time is local to the stress test.

## 7   Nominal climb results

Each architecture contributed three settings. Selection minimizes RMSE among settings passing the nominal checks. The six selected runs are included in the 18 tuning trials. They also appear in the 54-row comparison. These counts must not be added as independent observations.

|Controller|Trial 1|Trial 2|Trial 3|Selected
|---|---|---|---|---
|Scheduled MPC|0.14972|0.13542|0.12991|3
|Adaptive quadratic|0.14904|0.13479|0.13228|3
|Quadratic PI + DOB|0.15673|0.14184|0.16701|2
|Scheduled H∞|0.25356|0.16744|0.14797|3
|Inverse + ESO|0.18422|0.14791|0.14025|3
|Governed PI|0.15519|0.13725|0.13334|3

*Table 1. Climb RMSE in rpm. Five settings lie on an edge of the search grid, so further improvement outside the tested grid remains possible.*

|Controller|RMSE|Peak|Bias|Min SM %|Max T4 K
|---|---|---|---|---|---
|Scheduled MPC|0.1299|0.3131|+0.1247|24.774|1041.01
|Adaptive quadratic|0.1323|0.5443|+0.1250|24.764|1041.01
|Quadratic PI + DOB|0.1418|0.8102|+0.1261|24.767|1041.01
|Scheduled H∞|0.1480|0.3865|+0.0907|24.782|1041.01
|Inverse + ESO|0.1403|0.7174|+0.1247|24.768|1041.01
|Governed PI|0.1333|0.5398|+0.1267|24.766|1041.01

*Table 2. Winners on mission seconds 218–258. The first three metrics use shaft rpm. SM uses the nominal modeled peak line.*

The MPC advantage over adaptive quadratic is 0.00237 rpm in RMSE but 0.231 rpm in peak magnitude. H∞ illustrates why a small peak need not minimize integrated error. It ranks second on peak and sixth on RMSE. Similar fuel use of about 0.97145 kg and nearly identical T4 indicate that all six serve essentially the same load.

The nominal margin screen has ample clearance for this segment. The alternate curve instead yields minima near 9.4%. The climb cannot validate physical surge protection.

## 8.2   Where the ranking changes

![8.2   Where the ranking changes](controllers200/six_comparison.png)

*Figure 4. Columnwise shading compares controllers within one scenario. The displayed green minimum is specific to that column. LHV denotes lower heating value.*

PI + DOB yields the smallest mean and worst full-window RMSE. H∞ has the smallest worst peak and the smallest peak with noise. MPC is strongest on the tested inertia variations and the noise RMSE. The best design therefore depends on how long deviations matter and how much weight is placed on a single extreme.

Five controllers see their worst peak 0.078–0.118 s after the low-LHV start. For that scenario MPC drops from 2.458 rpm full-window RMSE to 0.167 after two seconds. PI + DOB drops from 2.252 to 0.145. Over all eight late windows, MPC has the smallest worst RMSE. Changing the scoring window changes the question.

All 54 rows satisfy the nominal 15% and 1,350 K criteria. The minimum nominal margin is 21.40% and maximum T4 is 1,101.83 K. On the alternate line 53 rows fall below 15% throughout, and one falls below for 14,764 of 16,001 samples. No common cap contact was logged on the climb.

## 11.3   Stress scores

|Controller|RMSE|Peak deficit|Positive peak|Final error
|---|---|---|---|---
|MPC|252.44|1433.49|180.87|−0.172
|PI + DOB|253.76|1438.09|180.53|+0.002
|H∞|253.02|1436.95|65.46|−6.330

*Table 4. All entries in rpm. Positive peak measures the largest actual speed above its instantaneous reference. The deficit is shown as a magnitude.*

|Controller|SM min %|T4 max K|Surge s|Thermal s|Alt. low s
|---|---|---|---|---|---
|MPC|15.495|1343.82|0.6675|0.7050|5.6375
|PI + DOB|15.493|1343.82|0.6575|0.5450|5.6475
|H∞|15.494|1343.82|0.6600|0.5000|5.5050

*Table 5. Surge and thermal columns count selector activity. The last column counts time below the floor under alternate scoring. Each final run has zero nominal margin and temperature violations.*

MPC has the smallest RMSE and absolute peak. The spread between the largest and smallest RMSE is only 1.32 rpm, about 0.52% of MPC's score. H∞ reduces the positive peak by about 64% relative to MPC, at the cost of a larger terminal deviation. The three maximum deficits are all about 3.2% of the 45,000 rpm command.

The numerical result answers two different design questions. A tight speed-error objective favors MPC on the tested acceleration. An objective that penalizes positive overspeed more heavily could favor H∞. A terminal-error requirement would reward PI + DOB. No single scalar score captures all three priorities.

### 11.4   Matched scope

Only these three controllers ran the aggressive cycle. The valve and sensor dynamics were shared, but the local fits, limits and integration rule differ from the climb. Comparing an absolute RMSE between the two waveforms would confound changes in demand, available power, pressure altitude and controller calibration.

## 12   Conclusions and next experiments

### 12.1   Controller choice

For a next simulated prototype, retain scheduled MPC as the nominal tracking reference and PI + DOB as the full-window robustness reference. H∞ has the smallest worst absolute peak across the eight climb variations and the smallest positive peak on the rapid ramp. MPC has the smallest absolute peak on that ramp. The evidence supports this shortlist under the tested conditions. It does not justify a flight-control release.

On the climb, a long dwell gives bias a large weight. On the rapid ramp, the large initial speed deficit coincides with common fuel limiting. These tests do not isolate the ceiling from valve or sensor dynamics. These mechanisms explain why a low nominal RMSE alone poorly predicts large-disturbance performance. The adaptive comparison also shows that selection against nominal RMSE can favor a tuning that tolerates little additional delay.

### 12.2   What could change this decision

First obtain measured compressor speed lines, with uncertainty in corrected flow and pressure ratio. Recompute both the allowable fuel and margin from those lines, then repeat the transient simulations. A post hoc change to the margin score alone leaves the fuel commands unchanged and cannot quantify the trajectory under a different compressor.

Separate sudden heating-value mismatch from operation on a different fuel. For the latter, re-trim each initial state and repeat the same demand changes. Use a separate waveform for validation, several noise seeds and a joint sweep of inertia, heating value, sensor delay and valve lag. Record all internal controller requests, governor fractions and saturation states on every run.

Finally, compare time-step convergence, discrete implementation delay and execution time on the intended processor. Include load shedding, thermal management and bus constraints in a system-level objective before optimizing allowable reference slew. Validate actuator dynamics and gas-path measurements before relying on the modeled guards.

### 12.3   Limit of this review

The review checks arithmetic, definitions, source alignment and experiment provenance. It does not replace hardware data, independent certification or peer review. The publication audit recomputes selected metrics. One rebuilt MPC stress replay matched all 17 archived columns. The audit did not repeat the full campaign. The archived time histories are the primary numerical evidence.

## Data and code

[Mission](mission30/) · [Plant and component source](TG200/) · [Controller code and traces](controllers200/) · [All 54 comparisons](controllers200/six_cases.csv) · [Stress scores](controllers200/stress_results.csv) · [References](thesis/TurboGenControl.pdf#page=28)

This page is generated from the thesis source by tools/publish.py.
