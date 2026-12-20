# MPC component verification procedures

[Detailed requirements](mpc.md) · [Common test protocol](README.md)

Expose the Mode 1 law at a solver evaluation without advancing time. Save inputs, coefficients, state, intermediates, derivatives and selected output. Repeat each applicable vector for C and H. Start with n=r=n₀, P at centre, f=F and b=0. Substitute synthetic values only in the component harness. Compare with independent double-precision scalar calculations. For prediction use numerical integration of the two-state linear dynamics with frozen coefficients as a second oracle. The baseline has no standalone target unit harness.

Test | Stimulus and procedure | Acceptance and retained evidence
---|---|---
TM-01 | Initialize twice after filling all ten states with NaNs and then random finite data. | Exact vector [fuel_initial,0,start,0,0,0,0,0,0,0].
TM-02 | Evaluate time at first, midpoint of every interval, final and one step beyond both ends. Change a knot beyond the current pair. | Return first, pair averages, last and held endpoints respectively. Future change has no effect.
TM-03 | Evaluate all combinations u,v in {−1,0,1} and (0.5,−0.25). Activate one coefficient at a time then all six. | Recover basis terms in order, including negative cross term −0.125, and full dot product.
TM-04 | Set n=n₀+kd for k in {−2,−1,0,1,2}, keeping r=n₀. | e=−kd and schedule weights −1,−1,0,1,1. Save unchanged horizon coefficients.
TM-05 | Inspect time vector and exponentials at a=−2, +2 per second for nominal and doubled actual lag. | Ten times 5…50 ms, last D=exp(−5/3), identical prediction lag.
TM-06 | For a=−5 and +1 integrate exp(a(h−t)) and exp(a(h−t)−t/τ) over [0,h] independently at each h. | L and B respectively match quadrature at all ten times.
TM-07 | Test a=0, −1/τ and both values offset by ±1e−12 and ±1e−8 per second. | All finite and continuous within tolerance against numerical integrals. Record any cancellation.
TM-08 | Set e=±50, f−F−b=±0.001, g=100000 and a=−2. Integrate speed deviation with initial −e and valve deviation with held correction 0 then 1. | Zero-input trajectory equals y. Unit minus zero trajectory equals S at each h.
TM-09 | Supply ten S=1000, y=−1 pairs, then S=0 and arbitrary finite y. Compare with a bracketed minimum and perturb by ±1e−5. | First Q=11000000 and correction 1/1100, second correction zero. Both neighboring costs higher.
TM-10 | Independently recompute C ceilings from nine trims using [thesis §3.3](../thesis/THESIS.md) and sweep n across the climb. | Each cap equals its corresponding minimum at all speeds. Save controlling trim index.
TM-11 | Use all 33 H nodes and 32 midpoints including the limiting-cap crossover. Vary r at fixed n. | Exact node values, pairwise means at midpoints and no reference dependence.
TM-12 | Use 42659.99 and 45540.01 rpm, duplicate a row, remove a row, shift one node 1 rpm and inject NaN. | Reject each before interpolation. Both unmodified endpoints accepted.
TM-13 | Set minimum .015, maximum .090 and caps .040/.050, reversed, equal, both .100, then .014/.050. Sweep raw one micro-unit either side of each edge and at equality. | Correct projection for all feasible bounds, no valid command on final interval.
TM-14 | Apply c−f=0, ±0.5Rτactual, ±Rτactual and ±2Rτactual for both lags. | Rates 0, ±0.5R, ±R, ±R respectively. Plant input equals state, with no instantaneous jump.
TM-15 | Cross e=±10 with lost=0, ±0.001 for both C lags. | w=±0.002, subtract 0 or signed 0.010. Retain derivative table.
TM-16 | Inject lost=0, ±1e−10 and ±1.01e−10 with e=−10,0,10. | Freeze only above threshold with matching nonzero signs. At equality retain w.
TM-17 | Alternate lower cap, tie and swap. Apply excess 0, 0.9e−9 and 1.1e−9 then replay H. | Only the final excess with unique lower cap activates its flag. Exact H event agreement.
TM-18 | Substitute zero and negative lag or rate, Q=999999, Inf in g and overflow in S². Also try Q=1000000 with S=0. | Reject each invalid result before use. Boundary Q passes with finite inputs.
TM-19 | Use 2.5 ms samples with margins [15,14.99,15,14] and T4 [1350,1351,1349,1352]. | Two flags for each variable, duration 0.0025 s each. Last sample adds no duration.
