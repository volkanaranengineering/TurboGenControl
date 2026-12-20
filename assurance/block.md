# Revision 3 • Native Simulink MPC requirements

[Model](../controllers200/TG200_MPC.slx) · [Test procedures](block-tests.md) · [Detailed controller contract](mpc.md) · [Trace and diagrams](IZLENEBILIRLIK.md)

These derived requirements refine the original allocations for the mode 1 implementation in Simulink R2018b. They close gaps in the original tests around data ordering, solver states, vector dimensions, domain checks and the transition between the series and quotient forms. Each TB test applies to the saved model, an exact subsystem copy or the controlled parameter loader. Numerical comparisons use absolute tolerance 1e−10 plus 1e−9 times the magnitude of the expected result unless otherwise specified. The same proposed means of compliance as in the [assurance plan](README.md) apply.

ID | Parent | The native controller shall | Basis | MoC | Model result
---|---|---|---|---|---
BLK-01 | HLR-04 HLR-05 | Implement the mode 1 law with native blocks under TG200_MPC/MPC, with no S-function, interpreted MATLAB or MATLAB Function block in that subtree. | D | REV | NEW → [PASS](evidence.md) · TB-01 · Native subtree inventory
BLK-02 | HLR-01 | Use exactly two scalar continuous integrators, initializing metered flow to fuel_initial and bias to zero at each fresh C and H start. | D | REV UT | NEW → [PASS](evidence.md) · TB-02 · Fuel and bias at fresh start
BLK-03 | HLR-04 | Interpolate the current kW estimate at all C and H knots and midpoints and produce the specified trim, error and clipped local derivatives with no reference substituted for sensed speed. Add linearly interpolated C noise including the supplied last knot at 40 s. | D | UT | NEW → [PASS](evidence.md) · TB-03 · Knots and midpoints
BLK-04 | HLR-05 HLR-09 | Evaluate E, L and B at ten time points, retaining finite values and the comparison tolerance at and around a=0 and a=−1/τ, including both sides of the 0.001 per second series threshold. | D | ANA UT | NEW → [PASS](evidence.md) · TB-04 · Independent quadrature
BLK-05 | HLR-05 | Produce the same positive curvature and unconstrained request as the reference for both error signs and zero error with one held correction and penalty 10⁶. | D | UT ANA | NEW → [PASS](evidence.md) · TB-05 · Raw and Q versus reference
BLK-06 | HLR-06 | Interpolate the two H ceilings independently at each node and midpoint, retain constant C ceilings, and project all requests including exact equality onto the common feasible interval. | D | UT | NEW → [PASS](evidence.md) · TB-06 · 65 speeds per profile
BLK-07 | HLR-07 | Limit both signs of the actual fuel derivative to R for 30 and 60 ms physical lags, returning the unsaturated slope and unrealized correction consistently. | D | UT SIM | NEW → [PASS](evidence.md) · TB-07 · Signed rates and lag
BLK-08 | HLR-08 | Preserve the signed C back-calculation and freeze H integration only for matching nonzero signs strictly outside the 1e−10 lbm/s deadband. | D | UT | NEW → [PASS](evidence.md) · TB-08 · Strict deadband
BLK-09 | HLR-03 | Reject nonfinite fit data, nonpositive lag or rate, empty intervals and missing, shifted or nonfinite hot table entries during parameter preparation. | D | FI UT | NEW → [PASS](evidence.md) · TB-09 · Parameter rejection before sim
BLK-10 | HLR-09 | Keep NaN away from the lookup indices and reject nonfinite speed, infinite reference, arithmetic overflow and H speed outside the closed calibration interval. Accept both H endpoints. | D | FI UT | NEW → [PASS](evidence.md) · TB-10 · Input faults and endpoints
BLK-11 | HLR-09 HLR-12 | On rejection set Valid false, both integrator derivatives to zero and diagnostic command to NaN. On accepted evaluations emit raw, surge ceiling, thermal ceiling and selected command in this order in lbm/s. | D | FI UT | NEW → [PASS](evidence.md) · TB-11 · Both rates and command gating
BLK-12 | HLR-04 HLR-06 HLR-07 | Preserve the ten C/V/H case RMSE, peak, minimum nominal margin and maximum T4 within 1e−6 in their respective units relative to revision 2 and keep every logged evaluation valid. | D | SIM ANA | NEW → [PASS](evidence.md) · TB-12 · Four metrics across ten cases

## Allocation decisions

The reference fixture for MPC-01 used a ten-element vector shared with unrelated control modes. Its auxiliary speed and seven unused elements never enter the mode 1 calculation. BLK-02 explicitly replaces that storage allocation for the native build. The historical ten-element test remains a MATLAB reference check only. No unused integrators were added to the native subsystem.

The comparison with the original regression budget is deterministic and does not establish global stability. No physical fail-safe fuel command is defined. The metered-flow state holds during an invalid evaluation. Validity must be checked by a downstream consumer. The closed-loop runners reject a run if a logged validity flag is false. The independent packet receiver, target watchdog, actual position sensing, protective authority and hardware timing remain separate allocations. The tests exercise requirements and do not measure structural coverage or establish a software assurance level.
