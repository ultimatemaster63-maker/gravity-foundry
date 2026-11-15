# Gravity Foundry Update 2 — animation handoff

The playable update uses replaceable procedural motion. No finished boss clips are required to play it. Please concentrate on mechanical weight, anticipation and component reactions.

## Current models and integration

Play the current `build/GravityFoundryV2.rbxlx`. Runtime models are under `Workspace.GravityFoundryV2Runtime`: `Separator Warden`, `Shield Carrier`, `Loading Sentry`, `Interlock Sentry 1–3`, and `Inspection Sentry`. These are authored rigid-part models, **not R15/Motor6D rigs**. Each has a hull PrimaryPart. The Warden's two regulators, central assembly and unique core are separate magnetic source parts controlled by the server. Do not weld them permanently to the body.

`Contract.luau` exposes model attributes `RigVersion = ProceduralMechanicalV2`, `AnimationCue`, `MotionState`, `BossPhase`, `CompartmentIntegrity` and `ComponentRemoved`. Contract models also contain the `AnimationCueRequested` BindableEvent `(clipName, serverTime)`. `AnimationCueAt` timestamps and the explicit event are refreshed on every cue, including repeated attacks. Hooks are references for the future adapter, not an existing uploaded-animation player.

For authored delivery, duplicate the model into an animation-only reference rig. Add `AnimationController/Animator`; keep the hull as the stationary root, then add Motor6Ds for jaw arms, shutters, optic head, bearing assemblies and feet. Use a reference part for the core/regulators so the animation does not fight server-owned extraction. Supply the rig with every clip. Conversion and the Animator adapter remain follow-up integration work; do not assume these parts already have joints.

## Requested clips

| Clip | Model / moving parts | Gameplay timing to preserve |
| --- | --- | --- |
| `Warden_Sweep` | Warden root lean, left/right jaw arms, optic, bearings | 0–1.4 s readable anticipation with aim committed at the start; strike at 1.4 s; recovery/extraction window to 4.2 s. No tracking during the tell. Left regulator removal removes the wide sweep footprint. |
| `Warden_Press` | Jaw arms, feet, upper chassis | 1.35 s windup; mechanical downstroke at strike; recoil then 1.8 s recovery. Right regulator removal shortens the long press footprint. |
| `Warden_InductionLance` | Central assembly, optic, coil mounts | Stage 2: 1.4 s locked, narrow 5 × 24 stud floor warning; firing at the strike; 2.8 s recovery. Never move the actual damage area from an animation marker. |
| `Warden_CrossSweep` | Central assembly, jaw arms and coil mounts | Stage 2 alternates with the lance. 1.1 s locked tell, 24 � 5 stud lateral floor footprint, 1.4 s recovery. Use `AttackPattern` and `AnimationCueRequested`; damage uses the actual floor marker. |
| `Warden_RegulatorLeft` / `Warden_RegulatorRight` | Corresponding shoulder/bearing, chassis and jaw | Immediate mechanical recoil on extraction; 0.15–0.35 s initial snap, settle within the 2.8 s stagger. Leave the extracted piece to the magnetic system. |
| `Warden_CompartmentOpen` | Two named `Warden central armour shutter` parts; vent blades optional | Both regulators gone: 1.2 s outward shutter travel (~2.3 studs sideways, ~46° yaw); reveal central assembly. No new invulnerability phase. |
| `Warden_CoreExposed` | Central socket, optic and shutters | Central integrity reaches zero: quick latch release; hold core socket unobstructed. Core extraction is a player action, never an automatic animation event. |
| `Warden_Shutdown` | Root, jaws, feet, bearings, optic | Start immediately on core extraction; 0–0.25 s recoil, 0.25–0.8 s controlled collapse/settle. Keep the research passage accessible and the silhouette legible. |
| `Robot_Collapse_Carrier` | Carrier hull, tracks, shield mount | ~0.75 s controlled collapse; keep recognisable chassis. The wreck becomes one heavy object, not a loose ragdoll pile. |
| `Robot_Collapse_Sentry` | Inspection / loading / interlock hull, barrels or stabilisers | ~0.75 s collapse. Separate versions may share timing. No root flight or uncontrolled detached colliders. |
| `Robot_MagneticLift` | Whole wreck with optional limb settle | Induction uses the configured heavy pull duration; subtle initial resistance, then compact body settle. Preserve one authoritative root and all body offsets through capture and launch. |

Optional: `Induction_PullHeavy`, `Induction_ReleaseWreck`, `Generator_Start`, `Recycler_Discharge`, `Annex_GantryRelease`. The generator ramps up over 1.5 s; each replacement offcut travels from the discharge throat for 1.1 s after a 2.4 s refill delay; each outlet keeps only one available piece. These beats already exist procedurally and are lower priority.

## Delivery format

Deliver one `.rbxmx` model containing the reference rig plus named `KeyframeSequence` clips, and a short MP4 preview per clip. Include a JSON timing sheet with fps, duration, looping, priority and marker times. 30 fps, in-place motion, Roblox stud scale; no root translation or scale animation. FBX animation exports are optional when accompanied by the exact rig and timing sheet. Suggested markers: `Commit`, `Strike`, `RecoveryStart`, `LatchRelease`, `Settle`. Server timers remain authoritative for damage, detachment and rewards; markers drive presentation only. Do not upload or publish animation IDs as part of this handoff.

References consulted selectively: *Boss Fight Design Patterns*, *Timing Spacing and Frame Charts*, *Onboarding and FTUE — Tutorials That Keep Players*, and the installed LihFolk `Animations/PIPELINE.md`. The pack's R15 clips are useful timing references; they do not fit these mechanical rigs directly.
