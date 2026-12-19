# Local inverse-property precision corrections (Revision B)

Sources copied from the installed NASA T-MATS v1.3.3 `Trunk/TMATS_Library/MEX` directory. Original author notices are retained. The installed library is unchanged.

Changes to upstream sources:

- `Nozzle_TMATS.c` is renamed `Nozzle_Benchmark.c`; its S-function name is changed accordingly.
- `sp2tc_TMATS.c`: internal entropy tolerance changes from 1e-4 to 1e-10, maximum iterations from 10 to 30.
- `benchmark_sp2t.c` is a new scalar MEX wrapper used only for independent inverse-property checks.

Revision B additionally links local `Compressor_RevB`, `Turbine_RevB` and
`Burner_RevB` S-functions to the same tighter entropy inverse and to a local
enthalpy inverse. `h2tc_TMATS.c` changes only the stopping tolerance from 1e-3
to 1e-10 BTU/lbm and the iteration ceiling from 11 to 30. Component body files,
NASA property tables, forward-property functions and interpolation routines
are unchanged. S-function source names are changed only for local isolation.
`revb_h2t.c` is a scalar validation/steady-cycle wrapper. No installed NASA
source or MEX file is overwritten.

`build_properties_revb` builds these local components and both property wrappers.
Build the nozzle with build_nozzle_benchmark. This study ships source files only. The upstream precision test scripts and Windows MEX binaries are outside this snapshot. See ../../REPRODUCE.md for build details.
