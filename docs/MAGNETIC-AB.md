# Gravity Foundry | Magnetic A/B checkpoint

Open **test-places/MagneticCoreAB.rbxlx** from disk in Roblox Studio. Use **Play (F5)** with one player and keep Output open. The bay is created during Play. No Rojo connection, API access or publishing is needed. The first player controls the bay.

Use **1** for A (default), **2** for B and **R** to restart either one. Aim the centre cross at the part itself. Hold **E** to pull, click to launch the oldest stored piece and press **Q** to switch views. Release E between pulls to avoid automatic repeat. Touch uses the top selectors and PULL / LAUNCH. On a gamepad use D-pad left, right and down for A, B and reset, LT to pull, RT to launch and R3 for view. Shoulder aiming uses mouse movement.

Recover the mint drive assembly from the central cradle. The two hoppers to either side feed a new billet 2.8 seconds after each pull. Rusthand holds two pieces. A full rail still allows extraction of functional components and the objective.

- **A · Inspection Sentry** — Pull the copper regulator below the optic. The jaw drops, scanning stops and the body retracts. Alternatively launch a billet at the amber optic. The whole Sentry lifts for a five-second cycle, including travel. Pull the assembly before it returns. There is no damage or defeat condition.
- **B · Shutter** — Pull the left brake pin to release the shutter permanently for this run. Alternatively launch a billet at the right rocker. Watch the counterweight descend as the shutter rises. Hit it again to reverse the motion while the brake remains installed.

## Verification and limitations

Build SHA-256 `558638aae051d07a614e06bd109b564e4c8a326bf196640bd179a5c92982ac68`.

- **Completed** — Rojo 7.6.1 build, all 15 script names and bodies matched disk, 32 Rusthand meshes, 30 referenced shared strings and internal object references checked. StyLua, Selene, Luau compilation and luau-lsp analysis using the A/B sourcemap passed.
- **Completed in standalone Luau with simulated services** — ten alternating fresh activities with full-rail wins, ten consecutive reset commands, stale, blocked, locked and distant pulls rejected, eight misses with resupply, both impact wins, A timeout, B reversal, reset during core capture and death during regulator extraction. Ray outcomes and elapsed time were injected. These checks cover state and transforms, without validating aim, replication or perceived motion.
- **Reused** — V2 Gear, Motion, Profiles, MetalBody, Targeting, HUD primitives, camera, presentation, audio and magnetic effects. The Sentry geometry and component flags come from V2 Main and Training. The bay, jaw mechanism, shutter and cradle use temporary parts. Feedback follows the vault note *Game Feel and Juice*. No external assets copied. The legacy 24 rule and 255 simulated server assertions passed separately.
- **Failed** — the final whole-tree type step of `python3 scripts/check.py --extended` reports unresolved modules and type errors using the default first-version map across V2 and A/B. The targeted analysis above used the actual 15-script place mapping.
- **Inaccessible** — Studio, screenshots, normal camera viewpoints, real input, touch layout, asset loading and engine physics. **Skipped** — multiplayer and campaign playthroughs. This is a single-player experiment. Moving parts are noncolliding, with server-side extraction locks. Launch contact uses the initial server ray and a timed visual flight. A moving target may shift during flight. Direct reticle selection replaces broad aim assistance. Shoulder camera and close-range parallax need testing.

## Development checkpoint

Started from clean cloud clone `6ec506138b76fe239ed41a58034ebcc17345d32f` on `experiment/magnetic-core-ab`. The Windows checkout and external junctions were unavailable and untouched. Canonical V2 inputs are `v2.project.json`, its mapped sources and `places/BreakerQuay.scene.rbxlx`. The maintained V2 package `build/GravityFoundryV2.rbxlx` supplied only the fitted Rusthand model and its shared data.

Added `ab.project.json`, `src/ab/{Bay,Cycle,Field,Main.client,Main.server}.luau`, `scripts/build-ab.py`, `scripts/test-ab.py`, the test place and this note. Type annotations only in V2 CombatCamera, Presentation, MagneticFX and MetalBody. No campaign bootstrap or economy module is mapped.

With the repository's pinned tools on PATH, run `python3 scripts/test-ab.py` and `python3 scripts/build-ab.py` from the repository root. For mapped type checking in Bash run

```bash
rojo sourcemap ab.project.json -o build/ab-map.json
luau-lsp analyze --platform roblox --sourcemap build/ab-map.json --definitions @roblox=.tools/roblox-types.luau src/ab src/v2/shared src/v2/client/{Instrument,Presentation.client,MagneticFX,CombatCamera.client,MechanicalAudio}.luau
```

**Next safe action** — In Studio try both routes in each activity, alternating which activity goes first. Repeat with both slots filled, miss repeatedly, reset ten times and reset the character during a pull. Check the reticle against actual captures, especially at the jaw and shutter edges, and inspect both views and touch controls. Record whether the mechanical consequence was clear before reading the hint, which route you chose to repeat without a reward and why. Compare time to recovery and missed pulls before drawing conclusions about enjoyment.
