# Native block test definitions

[Requirements](block.md) · [Direct test harness](native_tests.m) · [Subsystem harness](native_boundaries.m) · [Verification instructions](verification.md)

Use fresh initial conditions, fixed-step ode4 and double precision. The standalone fixture uses the model workspace. For isolated tests, copy the named subsystem without changing its internal connections. Compare every element against the tolerance in [the contract](block.md). For negative tests, an unexpected exception or missing record cannot count as a pass.

Test | Stimulus and procedure | Acceptance and retained evidence
---|---|---
TB-01 | Enumerate the complete MPC subtree including masks and inspect SLX contents. | All block types are in the reviewed native set and no executable Stateflow chart occurs. Save blocks.tsv.
TB-02 | Inspect integrator count and tap both states on repeated fresh C and H starts. | Exactly two continuous integrators and first fuel and bias values agree with calibration and zero. Save native_tests.csv.
TB-03 | Vary reference by one speed scale and speed by 1.25 scales using different waveforms. Drive Schedule at half the profile interval. Separately set the last three noise knots to 2, −1 and 4 rpm with all earlier knots zero. | All five outputs agree with an independent polynomial and linear interpolation at 81 C and 12001 H instants. Compare sensed speed at 32001 instants including all noise midpoints and the 40 s endpoint.
TB-04 | Sweep drift offsets 0, ±1e−12, ±0.00099, ±0.001 and ±0.00101 around both singularities. | Each ten-element E, L and B output matches exponentiation and independent quadrature for both profiles.
TB-05 | Probe both model workspaces at trim and ±100 rpm speed error, including all ten predictions. | Q and raw match mpc_sample. TH-05 independently checks the reference optimizer by least squares.
TB-06 | At 65 speeds apply the lower and effective upper bounds, ±1e−6 lbm/s around each and above the valve maximum. | All 455 vectors per profile match independent interpolation and projection. Preserve each profile maximum residual.
TB-07 | Set command displacement to 0, ±0.5, ±1 and ±2 times R times actual lag, with 0.001 lbm/s raw offset. | All three valve outputs match direct calculations at both lags. V3 must meet SYS-04.
TB-08 | Cross errors −100, 0 and 100 rpm with lost fuel 0, ±1e−10, ±1.01e−10 and ±0.01 lbm/s. | The bias derivative matches the applicable C or H rule in all 21 rows per profile.
TB-09 | Alter fit, lag, slew, bounds and H grid in the controlled loader. | Each invalid preparation raises the designated assertion before simulation. Unrelated errors fail the check.
TB-10 | Inject NaN speed, infinite reference, gain 1e300 and H speeds 0.01 rpm beyond each edge. Check both exact endpoints too. | Valid false for faults, true at endpoints. Inspect the index guard and lookup warning log.
TB-11 | Observe all four diagnostics and both gated rates during valid and invalid tests through the first step. | Diagnostic order matches the reference, invalid command is NaN, both invalid rates are zero and metered fuel remains at the initial value.
TB-12 | Run the integrated plant on C, eight variations and H. Check runner validity assertions and compare the four metrics to the archived revision 2 table. | No rejected logged samples, missing cases or metric differences greater than 1e−6. Save model.csv and the comparison.
