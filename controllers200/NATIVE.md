# TG200 native Simulink MPC

Open [TG200_MPC.slx](TG200_MPC.slx) in MATLAB/Simulink R2018b and open the **MPC** subsystem. The saved model carries a standalone one-second hot-profile fixture with a constant reference and sensed speed. Its two input sources and three workspace sinks are test equipment. Do not interpret its output as a gas-turbine response. The complete integrated study requires the [plant setup](../REPRODUCE.md).

## Running the model

~~~matlab
% From the repository root, standalone inspection and smoke test
addpath(fullfile(pwd,'controllers200'))
open_system('TG200_MPC')
open_system('TG200_MPC/MPC')
result = sim('TG200_MPC','ReturnWorkspaceOutputs','on');
assert(all(result.nativeValid.Data(:)))
close_system('TG200_MPC',0)
% Integrated, in a clean MATLAB session with T-MATS and project MEX files
addpath(fullfile(pwd,'assurance'))
folder = run_model
~~~

The climb runner, tuning runner and hot runner call [install_native.m](install_native.m) for mode 1. It removes the shared controller from the loaded plant, reconnects the exact subsystem from the SLX and adds two diagnostic sinks. It does not save over the original plant. The existing [TG200_Refined.mdl](../TG200/TG200_Refined.mdl) still opens with its original controller. To inspect the integrated view without a simulation, run the following from a clean session after plant setup.

~~~matlab
addpath(fullfile(pwd,'controllers200'))
cd TG200
TurboGenerator_Dyn_setup_everything()
load_system('TG200_Refined')
install_native('TG200_Refined')
open_system('TG200_Refined/MPC')
% Close without saving after inspecting
close_system('TG200_Refined',0)
~~~

For execution use the runner, which supplies the scenario variables and [validated Z parameters](block_params.m). The stored standalone Z is local to the fixture and is not copied to the plant. Earlier MATLAB laws remain in the repository as comparison oracles and to support the separate packet receiver. Plant components outside the controller can still use S-functions.

## Interfaces and calculations

Port | Meaning
---|---
Reference, Speed | Reference r and filtered speed n in rpm. A clock reads the current scenario's load estimate and optional noise at solver time.
Fuel | Continuous metered flow f in lbm/s. This signal enters the plant and is distinct from selected demand.
Diagnostics | Ordered vector of unconstrained request, surge cap, thermal cap and selected demand in lbm/s.
Valid | False on rejected evaluations. Both state derivatives are held at zero and the selected demand is NaN. The integrated runners check every logged flag.

The schedule and horizon feed the optimizer with trim F, local coefficients, ten prediction times and the two lag kernels. All ten predictions are evaluated together by vector arithmetic, not by ten independent optimizers. For rate k and time h the near-zero quotient uses h(1 + kh/2 + (kh)²/6) for abs(k) < 0.001 per second. The shifted kernel also multiplies this value by exp(−h/τ). A safe denominator prevents zero division on the inactive branch. Ordinary rates use direct exponential differences. The two integrators hold f and bias. The valid path is continuous with fixed-step ode4, not an implemented digital task.

## Rebuilding and tracing

[build_native.m](build_native.m) regenerates the SLX from primitives and the frozen hot fixture. Run it only in a working copy with the model closed. Regeneration may change metadata and block IDs. After regeneration recapture the inventory and diagrams and recheck all trace links. For a selected block, for example the command gate in this revision, use `getfullname(Simulink.ID.getHandle('TG200_MPC:197'))` with the model loaded.

[Detailed requirements](../assurance/block.md) · [Verification](../assurance/verification.md) · [Turkish trace report](../assurance/IZLENEBILIRLIK.md) · [Block paths](../assurance/model_trace.csv)
