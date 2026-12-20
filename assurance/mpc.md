# Scheduled MPC detailed requirements

[Software parents](software.md) · [Detailed tests](mpc-tests.md) · [Trace matrix](trace.csv)

## Computational contract

Mode 1 now uses the [native SLX](../controllers200/TG200_MPC.slx). See [block allocations](block.md) for the two active states, handover series, preflight checks and direct tests. The original MPC-01 ten-state layout is retained solely as a reference fixture. The MATLAB reference files are [climb](../controllers200/six_speed.m), [hot](../controllers200/stress_speed.m), [climb setup](../controllers200/calibrate200.m), [hot setup](../controllers200/build_stress.m) and [hot runner](../controllers200/run_stress.m). Use the full precision EM fields from [C](../controllers200/setup.mat) or [H](../controllers200/stress_setup.mat) and applicable scenario overrides. C includes V unless specified. Use P in kW after conversion of the climb estimate from watts. One lbm equals 0.45359237 kg. The approximate valve range is 0.0149801 to 0.0898803 lbm/s, R ≈ 0.066667 lbm/s². Exact values are fuel_min, fuel_max and fuel_rate_lbm_s2. Use seconds throughout.

Variable | C | H
---|---|---
P centre and scale (kW) | 190, 10 | 175, 25
n₀ and speed scale d (rpm) | command at mission second 238, 125 | 44000, 1000
Trim and dynamics | EM.cf and EM.lin of C | EM.cf and EM.lin of H
Ceilings | EM.capS, EM.capT | [33 paired rows](../controllers200/stress_bounds.csv)
Correction | tracking back-calculation | conditional integration

Define clip(x,l,h)=max(l,min(x,h)). The reference is a continuous law evaluated at ode4 stages. Equations specify derivatives, not a discrete Euler update. A target discretization, rounding policy and equivalence budget require separate approval.

ID | Parent | Mode 1 shall | Basis | MoC | Model result
---|---|---|---|---|---
MPC-01 | HLR-01 | Set valve state f to fuel_initial, integral b to zero, auxiliary speed state to start and the seven remaining simulation states to zero. | B | UT | PASS → [PASS](evidence.md) · TM-01 · BLK-02 two active states. Ten states in reference only
MPC-02 | HLR-04 | Interpolate load at the present simulation time between adjacent 1 s C or 0.0025 s H knots, holding the endpoint at either boundary. | B | UT | PASS → [PASS](evidence.md) · TM-02 · Interpolation and future-knot change
MPC-03 | HLR-04 | Compute u=(P−centre)/scale, v=(r−n₀)/d and F=cfᵀ[1,u,v,u²,uv,v²]ᵀ in lbm/s. | B | UT | PASS → [PASS](evidence.md) · TM-03 · Basis and fitted coefficients
MPC-04 | HLR-04 | Use e=r−n and [g,a]=[1,clip((n−n₀)/d,−1,1)] lin, frozen across the horizon. | B | UT | PASS → [PASS](evidence.md) · TM-04 · Clipping and domain rejection
MPC-05 | HLR-05 HLR-07 | Evaluate hᵢ=0.005i for i=1…10 with τ=0.030 and Eᵢ=exp(a hᵢ), Dᵢ=exp(−hᵢ/τ). | B | REV UT | PASS → [PASS](evidence.md) · TM-05 · Fixture and runner settings
MPC-06 | HLR-05 | Compute Lᵢ=(Eᵢ−1)/a and Bᵢ=(Eᵢ−Dᵢ)/(a+1/τ) for regular inputs. | B | ANA UT | PASS → [PASS](evidence.md) · TM-06 · Regular integrals
MPC-07 | HLR-05 HLR-09 | Use continuous limits Lᵢ=hᵢ at a=0 and Bᵢ=hᵢDᵢ at a=−1/τ, preserving the stated test accuracy near both singularities. | D | ANA UT | PASS → [PASS](evidence.md) · TM-07 · Singular and near-singular quadrature
MPC-08 | HLR-05 | Compute Sᵢ=g(Lᵢ−Bᵢ) and yᵢ=−Eᵢe+gBᵢ(f−F−b) for all ten predictions. | B | UT | PASS → [PASS](evidence.md) · TM-08 · Independent matrix exponential
MPC-09 | HLR-05 | Compute Q=ΣSᵢ²+10⁶ and raw=F+b−Σ(Sᵢyᵢ)/Q using all ten pairs. | B | ANA UT | PASS → [PASS](evidence.md) · TM-09 · Two synthetic sensitivity vectors
MPC-10 | HLR-03 HLR-06 | Use the two precomputed constant C ceilings from the minimum over nine trims with design targets 17% and 1340 K. | B | REV UT | PASS → [PASS](evidence.md) · TM-10 · Nine C trim points
MPC-11 | HLR-06 | Linearly interpolate each H ceiling independently at sensed n on 42660…45540 rpm with 90 rpm spacing, returning the exact endpoint values at the endpoints. | B | UT | PASS → [PASS](evidence.md) · TM-11 · H nodes and midpoints
MPC-12 | HLR-03 HLR-09 | Reject H operation outside that speed interval, a non-increasing grid, wrong spacing, missing row or nonfinite cap before lookup. | D | FI UT | PASS → [PASS](evidence.md) · TM-12 · Domain and grid rejection
MPC-13 | HLR-06 HLR-09 | Compute U=min(fuel_max, surge cap, thermal cap), reject U below fuel_min, else issue c=clip(raw,fuel_min,U). | B+D | UT FI | PASS → [PASS](evidence.md) · TM-13 · Empty interval rejection and feasible bounds
MPC-14 | HLR-07 | Compute ḟ=clip((c−f)/τactual,−R,R) and feed f to the simulated plant, with τactual=0.060 in V case 3 and 0.030 otherwise. | B | UT SIM | PASS → [PASS](evidence.md) · TM-14 · Both lag settings
MPC-15 | HLR-08 | Form w=0.00020e and lost=raw−f−τactual ḟ, and set ḃ=w−10 lost in C. | B | UT | PASS → [PASS](evidence.md) · TM-15 · Back-calculation signs
MPC-16 | HLR-08 | In H set ḃ=0 only for abs(lost)>1e−10 lbm/s and lost·w>0, otherwise set ḃ=w. | B | UT | PASS → [PASS](evidence.md) · TM-16 · Conditional threshold and signs
MPC-17 | HLR-12 | Flag surge when raw exceeds the surge cap by more than 1e−9 lbm/s and that cap is strictly below the thermal cap. Apply the symmetric test for thermal limiting. Flag neither on a tie. | B | UT SIM | PASS → [PASS](evidence.md) · TM-17 · Offline ties and H activation
MPC-18 | HLR-09 | Reject nonpositive lag or rate, nonfinite intermediate values or Q below 10⁶ before using the affected result. | D | UT FI | PASS → [PASS](evidence.md) · TM-18 · Invalid parameters and nonfinite arithmetic
MPC-19 | HLR-12 | Score low margin strictly below 15% and hot T4 strictly above 1350 K, integrating flagged durations by left endpoints only. | B | UT ANA | PASS → [PASS](evidence.md) · TM-19 · Offline terminal flags and durations

## Design rationale and gaps

For held correction δ the predicted signed physical error in the linear model is yᵢ+Sᵢδ. The cost is Σ(yᵢ+Sᵢδ)²+10⁶δ². Its second derivative is 2Q>0. The stationary point gives MPC-09. A scalar interval projection minimizes this cost under the present amplitude bounds. The downstream rate and lag can leave actual flow above a newly decreasing ceiling. This optimization gives no proof of future state constraint satisfaction.

H uses a 15.05% nominal margin target and a 1349 K thermal target, with a nonbinding maximum valve entry when the thermal target is unreachable at the map edge. Revision 2 rejects H speeds outside the table. The node check allows 1e−8 rpm for rounding of corrected-speed products, with no extension of the operating interval. The [MATLAB reference law](../controllers200/mpc_law.m) evaluates L with expm1 and its zero limit. For k=a+1/τ near zero it evaluates B=exp(−h/τ)expm1(kh)/k, using h exp(−h/τ) at zero. The direct difference is retained away from cancellation. Invalid candidates never reach the actuator derivative. MPC-17 and MPC-19 remain offline scoring functions in [stress_report.m](../controllers200/stress_report.m).
