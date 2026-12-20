# TG200 preliminary fault-tree analysis

[Failure register](fmeca.md) · [Requirements](system.md) · [Evidence](evidence.md)

## Interpretation

The exposure window is a synchronized generating interval including a load transient. A demand event means a fault of sufficient magnitude and duration to threaten the specified physical threshold after normal loop response. A barrier failure includes late detection, unavailable intervention and insufficient physical authority within that same interval. Thresholds and hazard times are pending system allocation. These trees explain pathways and cannot assign event rates. A common-cause event in a tree denotes a single cause sufficient to produce that tree's consequence.

Use + for inclusive OR and · for AND. Each basic event is defined in the [FMECA](fmeca.md). The symbols O, T and S mean respectively failed independent overspeed, temperature and instability protection on demand. X means a shared sensing or processing failure defeating speed protection. Y means a shared physical model or reference error defeating both prevention and detection of a gas-path hazard. Z means a common final-element fault defeating both fuel reduction paths. P means loss of the complete electrical supply. D means loss of the verification record. These common causes are hypotheses to test against the installed architecture.

## FT-1 — Sustained physical overspeed

~~~text
Overspeed beyond the permitted duration                OR
  Shared speed-chain defeat X
  Common fuel isolation defeat Z
  Unarrested acceleration                             AND
    Excess torque demand                              OR
      N low sensed speed        L erroneous load estimate
      Q numerical malfunction   I persistent bias
      W stale command           J primary valve jam
      A electrical load loss
    O independent overspeed action unavailable or late
~~~

FT1 = X + Z + (N + L + Q + I + W + J + A)·O.

Minimal cut sets are {X}, {Z}, {N,O}, {L,O}, {Q,O}, {I,O}, {W,O}, {J,O}, {A,O}. A measured peak tracking error is not a physical overspeed threshold. Verify maximum unloading at minimum inertia and worst actuation delay under TS-13 and TS-15.

## FT-2 — Thermal exposure beyond the allowable time

FT2 = Y + Z + (K + Q + J + W + N + I)·T.

K covers a permissive calibration. T includes a low-biased independent temperature probe. Minimal cut sets are {Y}, {Z}, {K,T}, {Q,T}, {J,T}, {W,T}, {N,T}, {I,T}. The scheduled cap and speed controller share the speed channel. The cap cannot be credited as independent protection. Test a corrupted cap combined with sensor lag and late valve closure. Correlate with TS-06 and TS-13.

## FT-3 — Unarrested compressor instability

FT3 = Y + Z + (M + K + N + Q + J)·S.

M includes inlet distortion or a shifted boundary affecting primary prediction alone. Minimal cut sets are {Y}, {Z}, {M,S}, {K,S}, {N,S}, {Q,S}, {J,S}. Loss of separation on an assumed curve is a precursor. Physical instability requires separate evidence. Evaluate acceleration against measured maps and a diverse detection path under TS-05 and TS-13.

## FT-4 — Loss of required electrical power

FT4 = P + (V + B + F + W + Q)·R.

V is fuel starvation, B a high speed indication, F spurious protection and R absent or insufficient alternate generation or storage during transfer. Minimal cut sets are {P}, {V,R}, {B,R}, {F,R}, {W,R}, {Q,R}. R is an installation condition outside the TG200 boundary. With no alternate supply set R true. Confirm transfer time and usable energy against load needs before proposing a fail-closed valve strategy. Exercise TS-09 and TS-12 with the power manager.

## FT-5 — Acceptance of an invalid test record

FT5 = D·U, where U is failure of independent reconciliation to detect the loss or corruption. The only modeled cut set is {D,U}. TS-14 requires a separate capture. A common recorder and oracle would invalidate this independence assumption.

## Current model versus proposed architecture

The independent physical protective path remains absent in revision 2. For interpreting the model set O, T and S true. Each primary initiating event then becomes a single-event path under the stated demand definition. The paired cut sets describe a candidate architecture only. They confer no reliability credit. Each expression is a sum of products with no term containing another term, so its listed products are minimal under the stated Boolean assumptions.

Resolve single causes first. Review shared power, clock, speed pickoff, calibration tooling, sensor location, environment, software and isolation valve. Next, demonstrate protection before each hazard time, including a primary computer freeze. Finally, reassess time ordering, dormant failures, proof-test intervals and alternate supply. Static gates do not resolve recovery races. Do not multiply probabilities without justified independence or assign random failure rates to software defects.

## Revision 2 refinement of the command paths

For each occurrence of Q, K and W above, separate an initiating condition from its escape. Write Q = Qcommon + Qinit·Qescape, K = Kcommon + Kinit·Kescape and W = Wcommon + Winit·Wescape. A common term causes the same dangerous output while defeating its check. Qinit covers undefined arithmetic, Kinit covers invalid calibration and Winit covers a missing or late message. The escape event means that a hazardous normal command survives the corresponding check.

For example, {Q,O} expands to {Qcommon,O} and {Qinit,Qescape,O}. Apply the same substitution to each listed cut containing Q, K or W, retaining the other members and removing supersets. This is a refinement of the original minimal sets at the software boundary. It adds no independence credit. [Component injections](components.csv) test Qescape and Kescape for specific vectors. [Receiver tests](frames.csv) exercise Wescape only when a receiver tick occurs. A stalled receiver or a shared reference error can still defeat the check.

A rejected transaction may instead interrupt generation. In FT4 expand F into a spurious trip or a valid protective rejection that prevents required delivery. Both branches require R for loss of supplied power under this tree. Verify transfer and restart sequencing. The static gates cannot prove timing, and O, T and S remain unavailable in the simulated plant.
