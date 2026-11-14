# Gravity Foundry V2 — Update 2 delivery

15 November 2026. Branch: `development/gravity-foundry-v2`.

## Gameplay delivered

- Defeated Inspection, Loading and Interlock Sentries and Shield Carriers collapse into recognisable multipart wrecks. Induction can lift and throw the whole body. A wreck occupies the entire four-slot rail and deals up to 108 impact damage; ordinary light/heavy pieces remain 36/72. Wrecks are one atomic source claim, use the existing magnetic flight/impact path, live for 120 seconds and are capped at eight with oldest-first cleanup. The large, fixed Warden leaves its shutdown chassis and does not become a rail-sized projectile.
- Warden stage 1 requires removing both exposed side regulators during recovery or a heavy-hit interruption. Each removes its corresponding wide/long attack footprint; firing at the hull cannot bypass dismantling. Both removals mechanically open the central shutters. Stage 2 uses a narrow, committed induction-lance footprint and requires hitting the exposed central assembly (144 integrity). Stage 3 exposes the magnetic core: the player must extract it to shut the Warden down. A full rail cannot block either regulator or quest-core extraction.
- Core ownership is a unique story flag, separate from ammunition and gauntlet ownership. Induction is retained. Restarting the separator opens the violet-lit Resonance annex; extracting its transport lock moves a gantry across a recessed transfer bay. Interacting with the research cradle records the future Tier 3 schematic. No third gauntlet or complete third sector is granted. Optional contract replay preserves earned gear, core and research; normal story completion does not require a second Warden kill.
- The loading generator sits outside the supply lane. Pulling its shaft obstruction starts its flywheel/spokes, cooling assembly, indicator light and animated conduit toward the machines. Powered recycler rollers feed three physical light offcuts per initial batch (one heavy flywheel), each emerging through the discharge throat. Stage changes no longer refill every outlet. Emergency recovery produces one light piece after 16 seconds only when living local crew have no held, in-flight or usable recoverable ammunition. It pays no currency and cannot build a stockpile while a round remains available.
- The existing compact tutorial begins automatically for a fresh introductory player. T stops it, controller B has the same binding, and the visible skip button supports touch. Replay remains available at the training terminal. Joining an already-started contract skips the introductory lesson; death does not reset a player's lesson state. Wreck capture, full-rail component cues and Volley piece labels now distinguish a whole robot from four ordinary rounds.

## Verification

The final review build completed **31 focused Studio assertions in one fresh run**, using actual action remotes, proximity prompts, source instances and projectile collision paths. This covered Rusthand inspection combat; recognisable heavy wrecks and the Rusthand restriction; generator activation and three-piece batches; Carrier shield removal; the Forge/Induction economy; wreck capture, full-rail occupancy and duplicate rejection; full-rail baffle removal; throwing the robot into the Interlock encounter; both regulators; full-rail regulator removal; central exposure/damage; full-rail unique-core extraction; Induction retention; separator restart; gantry release; and research completion without a third gauntlet.

These mechanics checks used **scripted positioning and a temporary play-session-only health cushion**. They establish the mechanics, not normal-health encounter balance or a full normal-input completion. A previous focused run exposed missing baffle component metadata; the source was corrected, then the fresh 31-check run passed. Earlier harness attempts exhausted ammo against the shield and died while dodging; they were not counted as successful full runs.

Normal Studio input separately confirmed automatic tutorial presentation and T skip, E extraction of the baffle with a wreck-filled rail, and R Magnetic Volley release. Actual viewport screenshots were inspected for tutorial/HUD, generator startup, Warden shutdown and the final annex. Viewpoint changes used the Studio capture camera; they are game viewport images, not concept renders. The final two follow-up changes affect the component-drop receipt wording and touch button height only; the full route was not repeated for those UI-only changes.

Additional controlled-clock tests executed the actual modules in Studio: initial three-piece supply, one-piece emergency output, no added output with recoverable stock; eight-wreck limit, oldest eviction and full lifetime cleanup. Temporary fixtures were destroyed. Play was stopped after testing. No runner, test health setting or test fixture is packaged in the playable build.

Formatting, full-source Selene (zero errors/warnings/parse errors), Rojo builds and **24-script source/build parity** pass. The required `scripts/check.py --extended` was attempted. Its base formatting, lint, build and sourcemap checks passed; standalone `luau`, `luau-compile` and `luau-lsp` are absent on this Windows setup, so the supplemental compiler, pure/server simulation and type-analysis checks could not run. This is not represented as an extended-suite pass.

## Animation collaboration

Share `docs/UPDATE2-ANIMATION-HANDOFF.md`. It specifies the actual rigid-part models, moving parts, clip names, attack/recovery timing, shutter travel, collapse/lift beats and Roblox-compatible delivery. Contract models expose `AnimationCue`, `AnimationCueAt` and an explicit `AnimationCueRequested` event, including repeated cues. The friend should produce Warden attacks, regulator reactions, compartment opening, core exposure/shutdown and robot collapse/lift. Generator/gauntlet clips are optional. These models still require a proper Motor6D/AnimationController reference rig and a playback adapter for imported clips; the update uses replaceable procedural motion meanwhile.

## Saved builds and boundaries

Canonical: `C:\Dev\gravity-foundry\build\GravityFoundryV2.rbxlx`.

Named delivery: `C:\Dev\gravity-foundry\build\GravityFoundryV2-Update2.rbxlx`.

Gameplay milestone: `b9ac8cc`. The final packaging/acceptance commit follows it in branch history. A pre-update checkpoint tag, `checkpoint/update2-start-20261115`, points to `303f301`; the original playable file was also backed up in this task's work folder before editing.

The existing Vault installation, asset configuration, bundled library and unrelated local changes were preserved. No assets were uploaded and the game was not published. Guidance was selected from *Boss Fight Design Patterns*, *Timing Spacing and Frame Charts*, *Replicating VFX — Server Validates, Clients Render*, the onboarding notes and the installed animation pipeline; no complete library import or reconfiguration was performed.

Still unverified: normal-health combat balance/full normal-input route, multiplayer contention and late-join play, touch/controller usability, extended standalone analysis and perceptual audio quality. Progress remains session-only, as in Update 1; permanent cross-session saving is not part of this update. Final authored animations and their Animator adapter remain future collaboration work. The annex is deliberately a short connected objective, not a complete third sector.
