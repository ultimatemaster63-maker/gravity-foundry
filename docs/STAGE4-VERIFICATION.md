# Stage 4 UI verification

The current local playable artifact is `test-places/GravityFoundryV2-Stage4-UI.rbxlx`. Open it in Studio and press Play. It includes the preserved Breaker Quay art study and V2 code. The older Visual-Playable fixture remains unchanged.

Implemented reusable industrial UI primitives, the compact resource/storage/integrity HUD, contextual eight-step training, target outline and destination markers, server-confirmed pickup/hit receipts, and the live equipment-management Forge with recipe states and honest frame statistics. Short viewports use a compact Forge composition. Default duplicate health and player-list displays are hidden.

Verification on Windows Studio, 6 November 2026:

- StyLua source/tests check, Selene (0 errors/warnings/parse errors), Rojo build and sourcemap passed.
- The optional `tests/V2Acceptance.client.luau` ran in an isolated Studio test script: all 22 assertions passed, covering extraction, duplicate claims, capacities, Ferrite, target income, recipe purchasing, equipment switching, Sentry damage/defeat/reward, completed onboarding, and HUD resource/storage values.
- Computer Control clicks opened the new Forge, selected Rusthand and equipped it; the server reported equipment 1.
- Fresh final-artifact play: first objective and coupling marker visible. Physical E extracted the coupling (5 Salvage, 1 stored, depleted source). Physical left click hit the practice target (15 Salvage, 0 stored) and advanced to COLLECT FERRITE.
- The brief premature miss message discovered while a shot was travelling was corrected. Eleven objective transitions were checked by executing the disk module in Studio, including the in-flight case.
- Studio console was clear during the final input test. The temporary acceptance script is excluded from the saved artifact.

Screenshots are saved in the Codex chat workspace outputs: Stage4-First-Objective.jpg, Stage4-Extraction.jpg, Stage4-Reward-Progression.jpg and Stage4-Forge.jpg.

Remaining verification: physical phone/controller navigation, larger text preferences, and a human first-time-player review. Compact layout is implemented; those device claims have not been playtested. Extended Python/compiler/type checks could not run because this Windows environment has no usable Python, Luau compiler or luau-lsp installation. No software was installed.

Rebuild with current code while keeping a Studio XML scenery snapshot:

`./scripts/build-v2-visual.ps1 -Scenery test-places/GravityFoundryV2-Stage4-UI.rbxlx`

The helper replaces only the three mapped code folders and writes a separate build. No V1 source was changed and no Roblox publishing or asset uploads were performed.
