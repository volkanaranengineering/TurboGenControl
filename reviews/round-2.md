# Round 2 technical review

**Disposition — accept with minor corrections.** I reviewed the full `thesis/study.txt`, MATLAB implementations, archived tables and `tools/data_check.log`. No simulation was rerun. The findings below leave the numerical rankings unchanged.

## Corrections before release

1. **§3.3, climb ceilings.** Replace Fᵢ in both common cap equations with Yᵢ, the independently trimmed fuel in lbm/s. Section 3 defines F as the fitted surface. `controllers200/calibrate200.m` uses Y directly for both caps. Keep F in the governor's local allowances.
2. **§§6.1–6.2, gain notation and units.** Replace “positive log gains” with “unconstrained log gains mapped to positive gains by exponentiation” (`configure_six.m`). Specify k_p in (lbm/s)/rpm, k_i in (lbm/s²)/rpm and k_d in lbm/rpm. The common 10⁻⁶ display factor is correct. In §5.1 write γ = (6 s⁻¹) k and in §5.2 k_i = (4 s⁻¹) k to make the time dimensions explicit.
3. **Table 3 caption.** Say “Mean averages eight cases. Worst, Peak and Late take maxima over those cases. Late excludes the first two seconds.” The current caption calls all entries maxima and implies the initial mismatch has disappeared. Its effects can persist.
4. **§§10.2 and 12.1.** The archived pilot shows the speed excursion, but the report assertion failure needs an execution log or softer wording. Say “The pilot minimum fell below the 42,660 rpm lookup range.” Restrict H∞’s worst absolute peak advantage to the eight climb variations. MPC has the smallest absolute peak on the rapid ramp, while H∞ has the smallest positive peak. The tests do not isolate the fuel ceiling's contribution from valve and sensor dynamics.

## Round 1 disposition and checks

- The revised text distinguishes measured and scored errors, model and actual valve lag, the ESO gain fit, governor clipping, pilot revisions and shared tuning data. The newly present `controllers200/more6.log` records case 4 map warnings and an assertion failure. It supports the governor revision narrative without identifying the cause.
- The 118 kW acceleration estimate, 92% bias contribution, fitted coefficients, tuning choices and worst-case rankings agree with the equations and archived data. The nominal and alternate margin conclusions now reflect all 54 cases. The stress crossover interpolates to 43,788.9 rpm. Direct maxima from the three 6,001-row stress CSVs give 180.87, 180.53 and 65.46 rpm. Guard timing and deficit ordering agree with `stress_events.csv` and `stress_results.csv`.
- Appendix A correctly separates archived checks from simulation regeneration. Keep the clean-copy warning and specify that `build_stress.m` loads `setup.mat` from `calibrate200.m`. The saved audit checks selected metrics, not every printed value or the bibliography.
- All twelve references are cited in context. [NASA's guide record](https://ntrs.nasa.gov/citations/20140012486) confirms [1]. External metadata verification was partial. The record for [2] could not be retrieved in this check. The study appropriately attributes numerical performance to project evidence.
