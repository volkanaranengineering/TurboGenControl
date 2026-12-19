## TG200 fuel-to-speed control

### Tracking and protection in a 200 kW turbogenerator

A simulation thesis on six controller designs, eight parameter variations and a hot-altitude acceleration test.

![TG200 fuel-to-speed control](../figures/recovery.png)

*The same fuel ceilings produce similar initial speed deficits but different recovery trajectories. The red speed line marks the 45,000 rpm command. Time is local to the stress test.*

## Abstract

Which fuel controller tracks a changing shaft-speed command most closely, and what changes when thermal and compressor limits restrict fuel? This study compares six laws on one 40 s climb segment and three of them on a separate 15 s acceleration. A 30-minute synthetic mission supplies the climb commands and the baseline operating context.

Scheduled linear model predictive control (MPC) recorded the lowest nominal climb RMSE at 0.1299 rpm. Quadratic feedforward with PI and a disturbance observer (DOB) minimized the worst full-window RMSE across eight variations at 2.252 rpm. Scheduled H∞ minimized the largest absolute excursion at 31.03 rpm. For five designs that excursion occurred within 0.12 s of applying a heating-value mismatch at initialization.

During aggressive acceleration, all three tested controllers limited fuel first for compressor margin and then for burner exit temperature. All stayed above the assumed 15% nominal margin floor and below 1,350 K. The alternate compressor curve placed every design below the floor for more than 5.5 s. The simulations demonstrate selector operation. Physical surge protection remains unverified.

### Scope of inference

Selection and scoring used the same deterministic waveforms. Two design changes followed observed failures. The comparisons describe these particular implementations and initializations. Differences of thousandths of an rpm convey numerical rank only. No uncertainty interval for actual hardware can be inferred.

### Reading guide

Sections 1–3 trace the plant, cycle and calibration. Sections 4–6 specify the feedback equations. Sections 7–9 compare nominal and perturbed responses. Sections 10–12 examine protection and engineering decisions. The appendices identify evidence, reconstruction steps and references.

## 1   Plant and power balance

### 1.1   Single-shaft model

The refined TG200 couples compressor, burner, cooled turbine, exhaust nozzle and an electrical generator on a common shaft. The T-MATS component and matching framework follows [1–3]. The project supplies component maps and a custom electrical system informed by EMTAT [4]. The nominal DC bus is 400 V. The 200 kW rating denotes electrical output, so compressor work and electrical losses must be supplied in addition.

~~~text
ω = 2πN / 60                 J = 0.05438834 + 0.00672528 kg m²
J ω dω/dt = P_t − P_c − P_g − P_loss
dN/dt = (P_t − P_c − P_g − P_loss) / [J N (2π/60)²]
~~~

N is shaft rpm, J includes rotor and generator, P_g is extracted mechanical power and all powers in this equation are watts. The provisional loss law uses x = N / 45,000 and P_loss = 333.33 x² + 1,000 x³ W. Accelerating at 4,000 rpm/s near 44,000 rpm requires about 118 kW of additional shaft power before accounting for changes in gas-path load. That scale explains why a high speed request can encounter a fuel ceiling even below rated electrical output.

### 1.2   Gas path

The steady initializer solves for compressor Rline, turbine expansion ratio and fuel flow. Its residuals match corrected turbine flow, nozzle mass flow and shaft power. The dynamic model integrates speed and re-solves the flow constraints. In the following enthalpy balances, all quantities use consistent mass and energy units.

~~~text
h₃ = h₂ + (h₃s − h₂) / η_c         m_b = (1 − β) m_air
h₄ = (m_b h₃ + f η_b LHV) / (m_b + f)
h_mix = (m_air h₃ + f η_b LHV) / (m_air + f)
~~~

Here m denotes mass flow, β = 0.055 is cooling bleed and LHV is 18,400 BTU/lbm at nominal conditions. The code converts enthalpy and fuel-air ratio to temperature. T4 refers to the burner exit before bleed mixing. Using the mixed temperature for the 1,350 K check would overstate thermal headroom.

*Implementation evidence — TG200/cycle_400.m, shaft_loss_400.m, final_design.mat and TG200_Refined.mdl. The historical 400 suffix survives in shared functions.*

## 1.3   Electrical disturbance path

Power demand enters both the electrical load and the fuel schedule. Load rejection reduces shaft torque and can accelerate the rotor before fuel falls. Pickup reverses that sequence. Dynamic bus regulation and cable losses separate electrical demand from instantaneous shaft power.

~~~text
P_g = T_g ω           P_ac = η_g(N,T_g) P_g
P_src = η_r P_ac      P_src = V I + R I²
I = 2 P_src / [V + √(V² + 4 R P_src)]
C dV/dt = I − I_load − I_brake
~~~

T_g denotes extraction torque, η_g and η_r are generator and rectifier efficiencies, V is bus voltage, C is bus capacitance and R is cable resistance. The positive cable root avoids cancellation. The electrical solver clips torque, checks current and voltage feasibility and reduces the load below its operating voltage. Generator and rectifier temperatures each satisfy a lumped heat balance.

~~~text
C_th dT/dt = P_diss − (T − T_cool) / R_th
~~~

### 1.4   Numerical experiment

The R2018b Simulink model uses fixed-step ode4 with a 2.5 ms step. Continuous controller derivatives are evaluated at solver stages. The exported grid is 400 Hz. The 20 ms first-order speed sensor and 30 ms nominal valve lag remain in the feedback path. A time step is distinct from a controller update period on an embedded target.

The runners check timestamps, map coverage, flow residuals, electrical flags and delivery. The maximum accepted flow residual is 10⁻⁹. The load mismatch threshold is 200 W for the short comparisons. These checks test internal numerical consistency. They cannot establish model fidelity, actuator durability or compliance with an operating standard.

### 1.5   Attribution

NASA provides the modeling framework and example architecture. TG200 geometry, maps, schedules, losses, controller variants and assumptions belong to this simulation study. The generator and rectifier use local map code. The analysis does not imply NASA verification of the resulting design.

*Plant evidence — tg400_core.m, tg400_generator.m, tg400_rectifier.m, tg400_cable.m and the native_nozzle source notes.*

## 2   From mission to experiment

![2   From mission to experiment](../figures/mission.png)

*Figure 1. The whole-second display uses TG200_comparison.csv. The dynamic MAT file preserves the 720,001 timestamps needed for subsecond extrema.*

The synthetic mission begins warm at 50% load. It climbs to 20,000 ft, holds cruise altitude, descends, executes a go-around and returns to ground conditions. The schedule spans 100–200 kW. Its temperature offset rises from ISA at sea level to ISA +20 °C at the top. The waveform is an engineering exercise and has no certification status.

The baseline model delivered 76.64583 kWh and consumed 35.06509 kg of fuel. The steady estimate was 35.06358 kg. Dynamic peak T4 reached 1,211.92 K. The close integrated fuel totals can conceal differences in individual transients. Only the baseline ran the full mission.

## 2.1   Matched climb segment

The controlled comparison starts from a new warm trim at second 218. It ends at second 258. It omits accumulated tracking error from the earlier mission. This segment includes both signs of demand change while the scheduled shaft speed rises from about 42,183 to 42,423 rpm.

|Mission interval|DC load|Purpose
|---|---|---
|218–220 s|200 kW|Initial tracking
|220–224 s|200 to 180 kW|Load rejection at 5 kW/s
|224–252 s|180 kW|Dwell and residual bias
|252–255 s|180 to 200 kW|Pickup at 6.67 kW/s
|255–258 s|200 kW|Recovery

The mission generator linearly interpolates its command knots. With altitude h in feet, T₂ in degrees Rankine and T_ref the hot design inlet reference, its shaft schedule is

~~~text
r = 45,000 max[0.90, (0.90 + 0.10 h/20,000) √(T₂/T_ref)]
~~~

### 2.2   Definitions and scoring

The sensed speed n drives feedback. The logged physical speed N drives scoring. Positive reported error means overspeed. This distinction matters for sensor noise, sensor lag and derivative action.

~~~text
e = r − n                     ε = N − r
RMSE = √[Σ εᵢ² / M]          E_peak = max |εᵢ|
b = Σ εᵢ / M                  RMSE² = b² + Σ (εᵢ − b)² / M
~~~

M is 16,001 for the climb and 6,001 for the rapid ramp. Both endpoints are included. Each sample receives equal weight. Duration integrates the left endpoint over the M − 1 intervals. Fuel use integrates actual kg/s by the trapezoidal rule.

The 28 s dwell occupies 70% of the climb. MPC's signed mean error of +0.1247 rpm explains about 92% of its mean squared error. A 20 ms sensor following a 6 rpm/s ramp would lag by roughly 0.12 rpm. This gives a plausible scale for the bias without isolating its cause.

## 3   Calibration and fuel constraints

At each trim, the generator torque is solved for the specified DC demand. Rematching the gas path produces the fuel samples for a least-squares surface. Let P be the current load estimate in kW. The command, rather than a future load trajectory, supplies the estimate. Climb fit points combine 180, 190 and 200 kW with the start, middle and end atmospheres.

~~~text
u = (P − 190)/10                 v = (r − 42,303.183)/125
φ = [1, u, v, u², uv, v²]ᵀ       F = cᵀφ
c = arg min ||X c − Y||²         Xᵢ = φᵢᵀ
~~~

F is scheduled fuel in lbm/s. For the stress fit use u = (P − 175)/25 and v = (r − 44,000)/1,000. Three loads are fitted at each speed. They are 150/165/180 kW at 43,000 rpm, 150/170/190 at 44,000 and 150/175/200 at 45,000.

|Term|Climb c|Hot-altitude c
|---|---|---
|Constant|0.054495502|0.039842965
|u|0.001737661|0.004574641
|v|−0.000760312|−0.000427426
|u²|0.000025056|0.000251892
|uv|−0.000008254|−0.000546728
|v²|−0.000006017|0.000255124

### 3.1   Local shaft approximation

A positive fuel increment of 0.001 lbm/s on the climb or 0.0003 on the stress fit, and a separate 25 rpm perturbation, estimate the fuel and speed derivatives g and a at fixed shaft load. Each derivative is regressed on normalized speed. Use sensed speed for the clipped coordinate z in [−1,1].

~~~text
dδN/dt ≈ a δN + g δf         δN = N − r       δf = f − F
Climb    g = 232400.91 − 264.81 z       a = −0.04604 + 0.00417 z
Stress   g = 216219.21 + 16299.21 z     a = 0.04111 − 0.08618 z
~~~

The approximation freezes r. Its units are rpm/s per lbm/s for g and inverse seconds for a. The stress fit changes the sign of a within the schedule. The MPC implementation evaluates the zero-a limit explicitly.

## 3.2   Surge proxy and selection

The compressor boundary is a modeled pressure-ratio peak at the same corrected speed. The study interpolates peak pressure ratio Π_p and corrected flow W_p separately, then evaluates current compressor ratio Π and station-2 corrected flow W_c. P₂ is in psia and T₂ in degrees Rankine. W₂ is inlet mass flow in lbm/s.

~~~text
W_c = 0.45359237 W₂ √(T₂/518.67) / (P₂/14.695951)
SM = 100 [Π_p W_c / (Π W_p) − 1]
~~~

A positive margin measures separation under this convention. The nominal and alternative curves use different off-design loss assumptions. The latter changes only scoring. The low-flow peak can lie beyond the tabulated operating Rline range. Neither curve measures surge onset. Distinguish this uncertainty from the numerical interpolation check.

### 3.3   Fuel path and protection

On the climb, local positive temperature slopes dT/df and margin-loss slopes −dSM/df define upper bounds. The code floors both numerical divisors at one in their respective units. Yᵢ is independently trimmed fuel rather than the fitted F. The minimum across all nine trims defines each common cap. The 10 K and two percentage point reserves precede the 1,350 K and 15% screens.

~~~text
U_T = minᵢ [Yᵢ + (1340 − T4ᵢ) / max(1, T′ᵢ)]
U_S = minᵢ [Yᵢ + (SMᵢ − 17) / max(1, −SM′ᵢ)]
f_cmd = clip(f_raw, f_min, min(f_max, U_T, U_S))
df/dt = clip[(f_cmd − f)/τ_v, −R_f, R_f]
~~~

The valve range is 0.0149801–0.0898803 lbm/s and R_f = 0.066667 lbm/s². The climb tracking correction A below uses the actual lag τ_v, even in the slower-valve test. This gives the anti-windup path information about the realized rate. The MPC prediction still assumes 30 ms. Section 10 replaces these constant caps and this correction for the stress test [5,6].

~~~text
A = 10 [f + τ_v df/dt − f_raw]
~~~

*Evidence — calibrate200.m, six_speed.m, TG200/peaks.csv and peak_sensitivity.csv. SM is in percent. Differences in SM are in percentage points.*

## 4   Scheduled linear MPC

### 4.1   Prediction

The implementation solves a one-dimensional quadratic program at each evaluation. It uses ten horizon points, one constant future valve command and a frozen model. The state consists of speed error and valve fuel. Integral bias I shifts the assumed equilibrium to F + I. With h denoting each prediction time and τ = 0.03 s, the local speed response to a held increment Δ follows by integrating the exponential valve response.

~~~text
hⱼ = j H/10,  j = 1,…,10           L(h) = [exp(ah) − 1]/a
B(h) = [exp(ah) − exp(−h/τ)] / (a + 1/τ)
y₀(h) = −exp(ah) e + g B(h) [f − F − I]
S(h) = g [L(h) − B(h)]              y(h) = y₀(h) + S(h) Δ
~~~

At a = 0, L(h) = h. The first term propagates the present signed measured deviation. B multiplies the decaying initial fuel departure. The remaining convolution multiplies the held move.

### 4.2   Scalar minimizer

~~~text
J(Δ) = Σ [y₀(hⱼ) + S(hⱼ) Δ]² + ρ Δ²
Δ* = −Sᵀ y₀ / (Sᵀ S + ρ)            ρ = 1,000,000
f_raw = F + I + Δ*                  dI/dt = 0.00020 e + A
~~~

The derivative of J is affine in Δ and the curvature is positive. Clipping the unconstrained solution therefore solves the scalar box-constrained problem. The physical valve applies slew saturation downstream. The optimizer does not predict a sequence of active rate or temperature constraints. No terminal set or recursive feasibility proof is asserted [7].

Trial horizons were 140, 80 and 50 ms. Shortening the horizon increased responsiveness in this test. Only these three choices were compared. The prediction uses current demand with no look-ahead. The raw request can greatly exceed the available fuel during rapid acceleration.

*Implementation — controllers200/six_speed.m mode 1, configure parameters in six_run.m. See stress_speed.m for the revised saturation treatment.*

## 5   Quadratic feedback designs

### 5.1   Adaptive quadratic

Here adaptive quadratic means online correction of a quadratic fuel surface. The feedback law retains the calibrated F. A six-element coefficient vector θ starts at zero. Normalization scales adaptation by feature energy. Leakage returns corrections toward zero in the absence of error. The design is a practical update law. Robust adaptation theory [8] does not imply stability for these fitted gains.

~~~text
f_raw = F + θᵀφ + k e
dθ/dt = φ (γ e + A)/(φᵀφ) − 0.02 θ           γ = (6 s⁻¹) k
~~~

The constant feature ensures a nonzero denominator. When the valve cannot follow the request, A projects the tracking correction onto the current feature direction. The three k values are 0.00005, 0.00009 and 0.00014 lbm/s per rpm. The nominal winner is also the most sensitive to doubled lag. Section 9 examines the consequence.

### 5.2   Quadratic feedforward with PI and DOB

Two first-order filters with time constant τ_d = 0.06 s estimate speed derivative and fuel departure. The local shaft equation maps these signals back into an equivalent additive fuel disturbance [9]. The input is sensed speed, so sensor lag and noise affect the estimate.

~~~text
dz_n/dt = (n − z_n) / τ_d           dz_f/dt = (f − F − z_f) / τ_d
d_hat = (dz_n/dt + a e) / g − z_f
f_raw = F + k e + I − d_hat          dI/dt = k_i e + A       k_i = (4 s⁻¹) k
~~~

At initialization z_n is the trimmed shaft speed, z_f and I are zero. The k grid matches the adaptive design. The middle setting gave the lowest nominal RMSE. A high feedback gain can improve one extremum without improving the full trace. Here trial 3 reduced peak climb error relative to trial 2, yet increased RMSE from 0.142 to 0.167 rpm.

A feedforward load bias is especially informative for this design. The observer can compensate for part of a systematic trim error, but it lacks a direct measurement of the true disturbance. Its estimate also includes model and sensor errors.

## 6   Three alternative designs

### 6.1   Scheduled structured H∞

The synthesis freezes a and g at three speeds. Valve and sensor poles enter the linear plant. The tunable structure contains a filtered derivative. At runtime derivative action uses measured speed only. This avoids differentiating a setpoint change.

~~~text
G(s) = g / [(s − a)(1 + 0.03s)(1 + 0.02s)]
K(s) = k_p + k_i/s + k_d s/(1 + 0.01s)
S = 1/(1 + KG)                       T = KG/(1 + KG)
Z = [(0.35 + w/s) S, 2200 K S, (0.3 + s/65) T]ᵀ
γ_grid = max over sampled ω of ||Z(iω)||₂
~~~

At w = 8, 18 and 32 rad/s, a local simplex search minimizes this peak over unrestricted log gains. Exponentiation maps each variable to a positive gain. It rejects unstable frozen characteristic roots. It uses 450 frequencies from 10⁻³ to 10⁴ rad/s for search and 30,000 points from 10⁻⁵ to 10⁶ for verification. This is a finite-grid approximation in a fixed controller family. The paper in [10] supplies context for structured synthesis. The search does not implement its nonsmooth algorithm or certify a continuous-frequency bound.

### 6.2   Realization

~~~text
dz/dt = (n − z)/0.01                f_raw = F + k_p e + I − k_d dz/dt
dI/dt = k_i e + A
~~~

The climb winner uses w = 32. Gains interpolate linearly between the rows below and clamp at the endpoints. Multiply displayed gains by 10⁻⁶. Units are (lbm/s)/rpm for k_p, (lbm/s²)/rpm for k_i and lbm/rpm for k_d. The scheduled feedback loop has no demonstrated global stability certificate.

|Speed, rpm|k_p × 10⁶|k_i × 10⁶|k_d × 10⁶|Grid peak
|---|---|---|---|---
|42,178.18|96.356|105.812|3.862|1.522
|42,303.18|93.948|5.073|3.803|1.498
|42,428.18|94.033|4.413|3.806|1.498

*Source — hinf_gains.csv. The stress runner resynthesizes at 43,000, 44,000 and 45,000 rpm. Small integral gain makes saturation recovery sensitive to the tracking correction.*

## 6.3   Nonlinear inverse and ESO

The controller estimates a lumped acceleration disturbance using a two-state extended state observer (ESO). It then converts the requested acceleration to an equivalent normalized load increment and evaluates the nonlinear fuel surface. This local inverse avoids a gas-path Newton solve at every controller evaluation. It depends on the accuracy of the fitted surface.

Let g_q = φᵀc_g, where c_g fits the nine numerical fuel gains in G column 2 by least squares. This gain differs from the speed-only fit used by MPC. The innovation ν subtracts estimated speed x from measured speed. The state d estimates additional acceleration in rpm/s. The observer uses bandwidth parameterization in the spirit of [11].

~~~text
ν = n − x           dx/dt = −a e + g_q (f − F) + d + 2 w ν
dd/dt = w² ν         s_F = c₂ + 2 c₄ u + c₅ v
Δu = clip{[(b + a)e − d] / (g_q s_F), −5, 5}
f_raw = F + s_F Δu + c₄ Δu² + I
dI/dt = 2 b e / g_q + A
~~~

Here coefficients use one-based indexing. The increment is the target correction in units of 10 kW. The last quadratic term follows by evaluating F at u + Δu with v fixed. The ±50 kW bound exceeds the fitted 180–200 kW interval. Extrapolation of the surface and gain is a limitation. The code assumes that g_q and s_F remain nonzero.

|Trial|Feedback b, rad/s|Observer w, rad/s|Climb RMSE, rpm
|---|---|---|---
|1|10|12|0.18422
|2|18|18|0.14791
|3|26|24|0.14025

When the load estimate is biased, u affects F, the local slope and g_q together. Treating the test as a disturbance applied exclusively to the feedforward term would misdescribe the implemented experiment.

*Implementation — configure_six.m and new_laws.m, case 5. The calculation uses the steady map and local derivatives, without an independent online turbine-power measurement.*

## 6.4   PI and reference governor

The PI governor scales the feedback error. Feedforward continues to use the full reference. Each evaluation predicts one future fuel state with frozen measured speed, an integrating PI and a first-order valve. This restricted form differs from a governor that checks all future states in an invariant admissible set [12].

~~~text
k_p = b/g       k_i = 4 k_p       h = 0.12 s       D = exp(−h/τ)
f_free = D f + (1 − D)(F + I)
m = [(1 − D) k_p + (h − τ(1 − D)) k_i] e
f_pred = f_free + α m
~~~

The local upper guard U is the minimum of the physical and common caps, estimated temperature and surge allowances and F + (a e + 1000)/g. The local lower bound L is the maximum of the physical minimum and F + (a e − 1000)/g. The local fit uses least-squares estimates of T4 and margin with the largest slope magnitudes in the calibration sample.

~~~text
U_T,local = F + (1340 − T4_fit) / maxᵢ T′ᵢ
U_S,local = F + (SM_fit − 17) / maxᵢ (−SM′ᵢ)
~~~

For m positive use α = clip[(U − f_free)/m, 0, 1]. For m negative substitute L for U. For zero move set α = 1. This one-sided rule can fail to recover feasibility if the free state is already outside the band. The implementation separately applies min-max clipping [5].

~~~text
e_g = α e                 q = F + k_p e_g + I
f_raw = min[U, max(L,q)]
dI/dt = k_i e_g + 10(f_raw − q) + A
~~~

The bandwidth grid is 12, 22 and 32 rad/s. An initial ±300 rpm/s model-based envelope lost map validity at 95% heating value. A 5% fuel correction near 0.055 lbm/s represents about 640 rpm/s using the local gain. Insufficient authority is plausible. The log alone cannot isolate causality. After widening to ±1,000 rpm/s, the study repeated tuning and all variations. This is a design revision informed by the test.

*Evidence — more6.log, original six_6_* files and replacement governed_* files. The latter alone enter the reported comparison.*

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

## 7.1   Rejection and pickup

![7.1   Rejection and pickup](../figures/climb0.png)

*Figure 2. Four one-second windows at 400 Hz. The first two surround the start and end of the downward load ramp. The lower pair show the return to rated output. Each panel has an independent vertical scale.*

MPC's absolute maximum occurs near 220.14 s. The adaptive and PI + DOB peaks occur after the return to 200 kW, at 255.13 and 255.14 s. The full-cycle maximum alone obscures which transition excites each loop. The larger rebound of PI + DOB after pickup contributes to its higher peak score.

## 7.2   Alternative feedback laws

![7.2   Alternative feedback laws](../figures/climb3.png)

*Figure 3. The same windows with separate vertical scales for the three additional designs. The plotted error is actual minus commanded shaft rpm.*

The H∞ peak occurs at 220.855 s, later than the MPC peak. The inverse and governed PI reach their largest errors near 255.14 s. H∞ trades a smaller rebound against a more persistent departure. The nominal case does not establish whether an internal PI governor bound intervened because its fraction was not saved.

## 8   Robustness protocol

Each selected controller was replayed eight times on the climb. A single factor changed at the initial instant and remained perturbed. Every run kept the nominal initial fuel, gas-path and electrical trim. A changed heating value immediately changes burner energy at the same fuel flow. That represents abrupt mismatch rather than a plant already equilibrated to the new fuel.

|Case|Change applied|Held constant
|---|---|---
|1 and 2|Total shaft inertia ×0.8 or ×1.2|Controller fits
|3|Valve lag 30 to 60 ms|Nominal prediction lag
|4 and 5|LHV ×0.95 or ×1.05|Initial fuel
|6|2 rpm RMS feedback noise|Actual speed scoring
|7 and 8|Estimated load ×0.95 or ×1.05|Electrical demand

The noise test uses the same seed-200 Gaussian sequence for every design. The sample mean is removed, RMS is normalized and the 400 Hz samples are linearly interpolated after the speed sensor. This checks one realization and bandwidth. No population variance is estimated.

### 8.1   Aggregation

For controller m and perturbation j, let R_mj and P_mj denote full-window RMSE and absolute peak. Equal weight across the eight tests gives a descriptive average. No scenario probabilities are assumed.

~~~text
Mean(m) = Σ R_mj / 8              Worst(m) = maxⱼ R_mj
Peak(m) = maxⱼ P_mj                Late(m) = maxⱼ RMSE_mj[220,258]
~~~

|Controller|Mean|Worst|Peak|Late
|---|---|---|---|---
|Scheduled MPC|1.040|2.458|34.98|0.548
|Adaptive quadratic|5.609|37.816|64.84|38.798
|Quadratic PI + DOB|0.942|2.252|35.29|1.079
|Scheduled H∞|1.597|3.566|31.03|0.914
|Inverse + ESO|0.985|2.284|36.54|1.103
|Governed PI|1.051|3.006|39.92|0.853

*Table 3. All entries in rpm. Mean averages eight cases. Worst, Peak and Late take maxima over those cases. Late excludes the first two seconds. The mismatch can still affect later samples.*

## 8.2   Where the ranking changes

![8.2   Where the ranking changes](../controllers200/six_comparison.png)

*Figure 4. Columnwise shading compares controllers within one scenario. The displayed green minimum is specific to that column. LHV denotes lower heating value.*

PI + DOB yields the smallest mean and worst full-window RMSE. H∞ has the smallest worst peak and the smallest peak with noise. MPC is strongest on the tested inertia variations and the noise RMSE. The best design therefore depends on how long deviations matter and how much weight is placed on a single extreme.

Five controllers see their worst peak 0.078–0.118 s after the low-LHV start. For that scenario MPC drops from 2.458 rpm full-window RMSE to 0.167 after two seconds. PI + DOB drops from 2.252 to 0.145. Over all eight late windows, MPC has the smallest worst RMSE. Changing the scoring window changes the question.

All 54 rows satisfy the nominal 15% and 1,350 K criteria. The minimum nominal margin is 21.40% and maximum T4 is 1,101.83 K. On the alternate line 53 rows fall below 15% throughout, and one falls below for 14,764 of 16,001 samples. No common cap contact was logged on the climb.

## 9   Valve sensitivity

![9   Valve sensitivity](../figures/lag.png)

*Figure 5. Trial 3 produces sustained oscillation with the 60 ms valve. The bottom panel excludes trial 3 to resolve the lower gains. The lower settings are diagnostic reruns and do not replace the selected comparison row.*

At constant 180 kW between 230 and 250 s, trial 3 has 45.07 rpm RMS error. Mean crossings imply roughly 2.8 cycles per second. Error remains at 43.0 rpm RMS in the final five seconds. The observed motion is sustained over this record. It does not prove unbounded instability.

Trial 2 reduces full-window error to 0.196 rpm with the slow valve, while nominal RMSE rises from 0.13228 to 0.13479 rpm. The trial change reduces both proportional gain and adaptation rate. Their individual effects cannot be separated here. A robust retuning study should compare trial 2 across all variations before replacing the selected setting.

*Source — lag_check.csv and lag_traces.csv. The initial and final dwell windows differ in duration and operating point.*

## 10   Designing an active-limit test

The climb never reaches its common fuel cap. A second waveform deliberately demands more acceleration than the protected shaft can deliver. A single 15 s hot-altitude exercise holds pressure altitude at 20,000 ft and ISA offset at +20 °C. The inlet design values are 6.759 psia and 483.41 °R. The shaft starts synchronized at 43,000 rpm and 150 kW.

|Local time|Shaft command|Electrical load
|---|---|---
|0–1 s|43,000 rpm|150 kW
|1–1.5 s|43,000 to 45,000|150 to 170 kW
|1.5–5 s|45,000|170 kW
|5–5.3 s|45,000|170 to 200 kW
|5.3–7 s|45,000|200 kW
|7–7.3 s|45,000|200 to 150 kW
|7.3–9 s|45,000|150 kW
|9–12 s|45,000 to 43,000|150 kW
|12–15 s|43,000|150 kW

### 10.1   Constructing the fuel schedule

At 90 rpm spacing from 42,660 to 45,540 rpm, the calibration first interpolates Rline at 15.05% nominal margin. It holds that Rline and solves the turbine and nozzle residuals for fuel and expansion ratio. A second solve targets 1,349 K. If the compressor map ends before this temperature, the code uses the physical maximum as a nonbinding thermal entry.

The tabulated fuel ceilings cross near 43,789 rpm. At 43,740 rpm the surge and thermal values are 0.047707 and 0.047915 lbm/s. At 43,830 rpm they are 0.048318 and 0.048143. The speed ramp traverses both regions without changing the screening thresholds.

The controller uses sensed speed to select the two bounds by interpolation. The controller then clips the raw request and the physical valve follows with lag. This protection depends on the fitted map. T4 and SM are evaluated independently from the simulated plant after the run.

## 10.2   Saturation and recovery

In the first replay with tracking back-calculation, H∞ finished with a maximum shaft speed of 44,164 rpm and a terminal error of −383 rpm. Its minimum speed of 42,428 rpm also left the guard schedule. The lookup clamps at the nearest endpoint. The pilot is a diagnostic, outside the intended schedule for part of the record.

|Pilot controller|RMSE, rpm|Peak, rpm|Final error, rpm
|---|---|---|---
|MPC|266.40|1433.49|−0.169
|PI + DOB|253.06|1438.09|+0.002
|H∞|820.48|1436.95|−382.891

All three final runs instead use conditional integration [6]. Let I_dot_free be the integral rate from the feedback law without A. The lost command below measures the difference between requested and immediately realizable valve input.

~~~text
ℓ = f_raw − f − τ_v df/dt
dI/dt = 0 if |ℓ| > 10⁻¹⁰ and ℓ I_dot_free > 0
dI/dt = I_dot_free otherwise
~~~

This rule freezes an integral update that would increase saturation. It allows an update that helps the actuator return to the requested range. The change was made after seeing the pilot. Consequently, the stress scores evaluate the revised controllers on a known case. They cannot establish general superiority of one anti-windup strategy.

### 10.3   Counting events

~~~text
Surge active when f_raw > U_S + 10⁻⁹ and U_S < U_T
Thermal active when f_raw > U_T + 10⁻⁹ and U_T < U_S
Violation when SM < 15% or T4 > 1350 K
~~~

The first two conditions concern selector commands in lbm/s. A valve may lag a moving ceiling. A plant violation requires an actual threshold crossing. Nominal margin loss would be reported in percentage points and thermal excess in kelvin.

*Source — stress_pilot/, pilot.csv, stress_speed.m and stress_report.m. The pilot minimum fell below the 42,660 rpm schedule. Its assertion is logged in stress_pilot/stress2.log.*

## 11   Protected transients

![11   Protected transients](../controllers200/stress_comparison.png)

*Figure 6. The bands indicate when the controller requests more fuel than the tighter cap permits. The red lines represent 15% margin and 1,350 K. The three responses largely overlap during the initial ramp.*

MPC enters surge limiting at 1.0075 s and thermal limiting at 1.675 s. A second thermal interval occurs at 2.585–2.7425 s. PI + DOB and H∞ switch guards at 1.6775 s and each has one thermal interval. The timing comes from logged pre-limit fuel and both candidate ceilings.

## 11.1   Command versus actual flow

![11.1   Command versus actual flow](../figures/selector.png)

*Figure 7. The selected MPC input follows the lower eligible ceiling while the requested fuel exceeds it. The actual valve state follows the selected input with lag and a rate constraint. The second intervention is short enough to disappear in a 1 Hz record.*

All three controllers have their greatest speed deficit at 1.5 s, at the end of the rising command. At that instant the surge guard is still active. The later thermal interval affects the recovery. Attributing the initial maximum error to simultaneous action of both guards would reverse the observed ordering.

## 11.2   Margin uncertainty

![11.2   Margin uncertainty](../figures/headroom.png)

*Figure 8. The alternate margin uses the same operating points and a different peak curve. Red horizontal lines show the thresholds. The thermal and nominal margin traces nearly coincide across the three controllers.*

The smallest nominal headroom is about 0.493 percentage points and 6.18 K. The alternate minimum is roughly 2.86% margin. The discrepancy between curve choices is much larger than the differences among controllers. A measured speed-line boundary and uncertainty allowance are higher priorities than optimizing the last fraction of an rpm.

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

## Appendix A   Evidence and reconstruction

### A.1   Reading the archive

TG200/ contains the Simulink model, initial design, component maps, property source and calibration inputs. The TG200 names and power values govern the design despite legacy function names. mission30/ holds the full mission and baseline results. controllers200/ holds the control designs, trial records, comparison summaries and guard events. Paths in the following table are relative to controllers200/.

|Evidence|File or naming pattern
|---|---
|First three tuning grids|runMODE_TRIAL.mat
|Added laws and variation cases|six_MODE_TRIAL_CASE.mat
|Revised mode 6|governed_TRIAL_CASE.mat
|Trial selection|six_tuning.csv
|Six winners and 48 variations|six_cases.csv
|Extra valve tests|lag_check.csv, lag_traces.csv
|Pilot and final hot runs|stress_pilot/, stress1.mat, stress3.mat, stress4.mat
|Fuel schedule and timings|stress_bounds.csv, stress_events.csv

Case zero denotes nominal tuning. Modes 1–6 follow the order of Table 1. The two extra adaptive lag trials are outside the 54-row comparison. The 18 trial files and 48 perturbation files give 66 distinct accepted climb traces before these two diagnostics. Old six_6_* files represent the original governor and are excluded.

### A.2   Verification

From tools/ in MATLAB run audit_data to compare the published tables to saved trajectories and reconstruct the pilot and valve diagnostics. Rebuild the figures with Python from the repository root. The reproduction guide identifies external T-MATS dependencies, the MEX build steps and the distinction between rechecking and rerunning simulations. Run calibrate200 before build_stress to supply setup.mat. Use a clean copy for regeneration because the batch runner skips existing case filenames.

The data package contains a 400 Hz mission history, a 1 Hz command and comparison series and 400 Hz controller histories. The recorded metrics use full resolution. The plots use the resolutions and windows in their captions. The bibliography documents background theory. The exact tuned coefficients, implementation decisions and performance values are project results.

## References   /   plant and protection

[1] J. W. Chapman, T. M. Lavelle, R. D. May, J. S. Litt and T.-H. Guo. Toolbox for the Modeling and Analysis of Thermodynamic Systems (T-MATS) User’s Guide. NASA/TM-2014-216638, 2014. Component setup and operating conventions.

<https://ntrs.nasa.gov/citations/20140012486>

[2] J. W. Chapman, T. M. Lavelle, R. D. May, J. S. Litt and T.-H. Guo. Propulsion System Simulation Using the Toolbox for the Modeling and Analysis of Thermodynamic Systems (T-MATS). NASA/TM-2014-218410, 2014. Component balances and solver structure.

<https://ntrs.nasa.gov/citations/20150002325>

[3] NASA Glenn Research Center. T-MATS source distribution and release history. The archived project targets version 1.3.3. See also the license and local changes in TG200/native_nozzle/.

<https://github.com/nasa/T-MATS/releases>

[4] NASA. Electrical Modeling and Thermal Analysis Toolbox (EMTAT), LEW-20097-1. Background for electrical component and thermal modeling. The study uses its own electrical equations and data.

<https://software.nasa.gov/software/LEW-20097-1>

[5] R. D. May and S. Garg. Reducing Conservatism in Aircraft Engine Response Using Conditionally Active Min-Max Limit Regulators. NASA/TM-2012-217814, GT2012-70017, 2012. Background for engine limit selection.

<https://ntrs.nasa.gov/citations/20130001593>

[6] K. J. Åström and L. Rundqwist. Integrator Windup and How to Avoid It. American Control Conference, 1989, pp. 1693–1698. Concepts for tracking and conditional integration.

<https://doi.org/10.23919/ACC.1989.4790464>

## References   /   feedback methods

[7] D. Q. Mayne, J. B. Rawlings, C. V. Rao and P. O. M. Scokaert. Constrained model predictive control. Stability and optimality. Automatica 36(6), 2000, pp. 789–814. Background for receding-horizon optimization and its assumptions.

<https://doi.org/10.1016/S0005-1098(99)00214-9>

[8] K. S. Narendra and A. M. Annaswamy. A new adaptive law for robust adaptation without persistent excitation. IEEE Transactions on Automatic Control 32(2), 1987, pp. 134–145. Robust adaptation context. The implemented normalized update is project-specific.

<https://doi.org/10.1109/TAC.1987.1104543>

[9] W.-H. Chen, J. Yang, L. Guo and S. Li. Disturbance-Observer-Based Control and Related Methods — An Overview. IEEE Transactions on Industrial Electronics 63(2), 2016, pp. 1083–1095. Disturbance estimation and compensation.

<https://doi.org/10.1109/TIE.2015.2478397>

[10] P. Apkarian and D. Noll. Nonsmooth H∞ Synthesis. IEEE Transactions on Automatic Control 51(1), 2006, pp. 71–86. Structured synthesis background.

<https://doi.org/10.1109/TAC.2005.860290>

[11] Z. Gao. Scaling and Bandwidth-Parameterization Based Controller Tuning. American Control Conference, vol. 6, 2003, pp. 4989–4996. Bandwidth parameterization for observer-based control.

<https://doi.org/10.1109/ACC.2003.1242516>

[12] E. Garone, S. Di Cairano and I. Kolmanovsky. Reference and command governors for systems with constraints. A survey on theory and applications. Automatica 75, 2017, pp. 306–328. Background for admissibility and reference modification.

<https://doi.org/10.1016/j.automatica.2016.08.013>