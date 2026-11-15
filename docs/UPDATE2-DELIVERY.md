> Current rules and verification: see [UPDATE2-CORRECTIONS.md](UPDATE2-CORRECTIONS.md). This older milestone report describes superseded finite-batch and replay-retained-equipment behaviour.

# Gravity Foundry V2 — Update 2 with industrial presentation pass

15 November 2026. Branch `development/gravity-foundry-v2`. Local playable delivery; no experience publication.

## What changed

Defeated Sentries and Carriers collapse into recognisable multipart wrecks. Induction lifts the whole body as one heavy projectile occupying the entire four-slot rail. Wreck impacts deal up to 108 damage versus 72 heavy / 36 light; atomic capture prevents duplication. Wrecks last 120 seconds, with an eight-wreck oldest-first cap. The large Warden retains its shutdown chassis.

The Warden is a dismantling encounter:

1. Extract both side regulators during recovery or interruption. Each removal disables its associated broad attack footprint.
2. Both removals open the armour shutters. Hit the exposed central assembly, with 144 integrity, while avoiding a committed narrow induction lance.
3. Extract the exposed unique core to shut the Warden down. Full storage cannot block regulator removal or quest-core extraction. The reward preserves Induction and establishes future Atlas progression.

The generator sits outside the loading supply lane. Removing its shaft jam starts the flywheel, lights, animated power conduit and connected conveyors. Initial light batches produce three physical offcuts travelling from discharge throats; heavy outlets provide one flywheel. Emergency recovery supplies one light piece after 16 seconds only when local living crew have no held, in-flight or usable recoverable ammunition. It provides no currency and cannot accumulate while stock remains.

The compact tutorial starts automatically, supports T/controller-B/touch skip and retains the training-terminal replay. The post-Warden route opens the Resonance annex: extract a transport lock to align the gantry, analyse the retained core, then calibrate the Atlas coupling at the new console. The existing Atlas V4 model is the research demonstrator. No complete third gauntlet or sector is awarded.

## Map, effects and audio

The maintenance quay, loading hall, tall Separator nave and clean research annex now share gunmetal panels, steel service decks, copper utilities and restrained blue magnetic technology. Added supports, roof structures/glazing, reinforced doorway frames, utility branches, cooling grilles, a Forge service stair/landing, local task lighting and room signage preserve the original mission coordinates and short route. New decorative geometry does not collide or intercept targeting/projectiles. The retired research column's invisible obstruction was removed.

Magnetic extraction retains fine connecting filaments and distinct heavy containment. Heavy/wreck impacts add short compression strokes, directional swarf and differentiated metal sounds. Volley impacts coalesce nearby effects instead of stacking full bursts. Robot destruction has controlled blue-white sparks/chips. Warden shutters, deterioration, state colours and procedural shutdown remain replaceable animation placeholders. Captured regulators retain metal surfaces to avoid bright cyan ammunition in first person. The improved Induction glow and existing arcs remain.

Five zone profiles blend lighting and a single quiet machinery bed. Twelve pooled action voices bound impact sound layering; the generator ping is a one-shot. Defeated enemy labels disappear and machinery billboards have shorter range, keeping routes visible.

## Vault resources actually used

Consulted `lihfolk-worldbuilding`, `lihfolk-assets`, `roblox-asset-import`, `lihfolk-vfx`, `lihfolk-sfx` and `quality-score`, plus the installed animation pipeline. Applied notes including **World Composition and Set Dressing — Designed, Not Scattered**, **Zone and Biome Art Direction**, **Modular Environment Kits**, **Stylized Lighting Recipes**, **VFX Readability and Value — Lessons from Blind Reviews**, **Ambient Soundscapes**, and the boss/timing/onboarding/replicated-VFX notes used for the gameplay milestone.

Imported only approved **PipeRun_05**, **Valve_01** and **Stairs_01**, plus passed material families **scifi_panels_gunmetal_001**, **metal_plates_steel_000** and **scifi_panels_white_000**. Nine installed geometry copies add about 11,924 source triangles. No Vault VFX preset, sky or animation clip was imported. Existing Atlas art and custom mechanical construction fit the game better than unrelated kit props.

Exact paths, import IDs, material maps, sound provenance and exclusions are in `docs/UPDATE2-VAULT-RESOURCES.md`. Studio's model-upload option was disabled, but the importer still registered mesh/image content internally. The game was not published. The Vault was not reinstalled or reconfigured.

## Verification and limits

**32 focused mechanics checks passed** across a fresh revised-map run and its continuation. They used actual remotes, prompts and projectile contacts with scripted positioning and temporary test health. Checks 1–26 passed; the harness then exhausted local loose scrap while deliberately filling the rail. Remaining entry stock was used for checks 27–32, which passed. The opt-in test now follows that finite-stock route. This is not represented as a single uninterrupted 32-check run or normal-health full playthrough. The earlier gameplay milestone passed 31 checks in one fresh run.

Normal input confirmed tutorial startup, T skip, held-E extraction and R Volley. Engine navigation from the open annex entrance across the aligned gantry to the research cradle succeeded. Actual spawn/Forge/loading/Separator/annex screenshots guided targeted corrections. Three independent visual reviews supported clearer composition/routes after the label/frame correction; the provisional per-criterion median is 8.8, with full release gates still uncertified. See `docs/UPDATE2-VISUAL-REVIEW.md` for scores, counts and caveats.

The final package loaded fresh with normal **100 health**, the final architecture/Atlas console, three imported material variants, zero unsafe decorative parts and an empty console log. No test runner or health setup ships. Formatting, Selene (zero errors/warnings), Rojo and **27-script source/build parity** pass. The required extended check was attempted: its base checks pass, but standalone `luau`, `luau-compile` and `luau-lsp` remain unavailable.

Still unverified: full normal-health route/balance, multiplayer contention/late joining, real touch/controller use, perceptual audio mix, full VFX frame-sequence grading, complete grounding/overlap audit and target-device GPU/texture/whole-scene triangle budgets. The desktop physics measurement is not mobile certification. Lighting depth and variation in some legacy machinery forms remain presentation opportunities. Progress remains session-only.

## Animation handoff

Share `docs/UPDATE2-ANIMATION-HANDOFF.md`: Warden attacks, regulator reactions, shutter opening, core exposure/shutdown and robot collapse/lift, with moving parts and timing. Current robots are rigid-part procedural models, not completed Motor6D rigs. `AnimationCue`, `AnimationCueAt`, state attributes and `AnimationCueRequested` support a future adapter. The friend should deliver the reference rig, named KeyframeSequences, timing/marker sheet and preview clips. Motor6D/Animator conversion and authored playback remain follow-up work; generator/gauntlet clips are optional.

## Builds and history

Canonical: `C:\Dev\gravity-foundry\build\GravityFoundryV2.rbxlx`.

Named copy: `C:\Dev\gravity-foundry\build\GravityFoundryV2-Update2-Polished.rbxlx` (also copied to the Update2 delivery name). Press Play to generate the runtime map. Reopen the file to load the latest source if an earlier in-memory Play session is still open.

Stable milestones: `b9ac8cc` gameplay; `59aebf0` original acceptance/build; `146497b` industrial environment/effects/audio; `1001811` Atlas integration/room refinements. Subsequent final presentation/build delivery commits are recorded in Git and the delivery message. Checkpoint tags preserve Update1 and the pre-polish build. Unrelated AGENTS/local integration/UI-place work was preserved.
