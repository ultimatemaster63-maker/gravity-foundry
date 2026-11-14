# Gravity Foundry V2 gameplay repair

The recording and the original Studio session reproduced a per-frame `MagneticFX` error: commit `2927556` removed `detail(data)` but left two loops over `data.details`. The renderer stopped updating suspended proxies and never reached field cleanup. Those obsolete loops are removed; the new cradle, industrial silhouettes, Induction glow and mechanical animation remain.

Implemented:
- Faster Volley: 0.20 s charge, simultaneous release, faster flight and a 0.02 s release pause for Volley only. Single-launch timing, damage and the 8 s cooldown remain.
- Right-side keycap HUD with unlock hint, ready/empty/charging/cooldown states and keyboard/controller/touch labels.
- Sentry range 46 studs, more frequent telegraphed attacks and reliable solid-cover checks. Carrier shield facing and recovery vulnerability; Warden alternating footprints and functional regulator interruptions. No large health inflation (intro Sentry is now three light hits).
- Three loading-lane security waves. Rewards are 40, 40 and 55 Salvage, with the kit awarded after the final wave. Forge requires 180 Salvage plus that kit. The practice target rewards only its first calibration hit.
- Loading shutter moved onto the actual room boundary and joined to full-height industrial bulkheads. Separator gate requires the contract clear plus owned Induction, with server enforcement per player and access feedback.
- Equipment and earned resources retain the existing session-only death/replay semantics. Late arrivals to a completed crew contract receive its recipe, avoiding a locked progression state.

Studio verification used actual shipped remotes and engine geometry; characters were repositioned to shorten travel, without currency/equipment/damage grants:
- Capture, moving suspension, impact cleanup and repeated renewable extraction passed; no magnetic-renderer errors.
- Stationary player took Sentry damage and 24 Warden damage. Solid cover blocked the shared attack visibility check.
- Rusthand cleared all three waves and earned 195 Salvage in the checked route. Shield extraction and duplicate-component rejection exercised.
- Gate rejected entry before forging; forging deducted 180 and raised the physical gate. Right-side HUD showed R and the unlock hint.
- Two mixed pieces released within 0.0002 s of each other; local request-to-release was about 0.27 s. Cooldown rejected a repeat request without consuming new ammo.
- Heavy hit interrupted the Warden; regulator extraction disabled the component. Death retained Induction and Salvage, cleared all held proxies/fields, and used the lane checkpoint.
- Warden defeat, terminal completion (+90 Salvage), and replay passed; replay restored enemies/gates while retaining Induction and 105 Salvage.
- Server economy checks rejected missing-kit forging, repeat purchases and duplicate rewards.

Formatting, Selene (0 errors/warnings), V2 Rojo build and diff checks passed. The required extended check was attempted; standalone Luau compiler, interpreter and luau-lsp are not installed, so those checks could not run. The existing opt-in contract acceptance runner was updated but was not rerun end-to-end as a separate suite.

Limits: the 10–15 minute natural-player pacing target, multiplayer, and actual touch/controller input still need human playtesting. The Studio route accelerated travel and is not evidence of that duration. Final small reward-copy, shield rotation, smooth patrol and replay-color refinements received formatting/lint/build checks after the integrated route.

Canonical local build: `C:\Dev\gravity-foundry\build\GravityFoundryV2.rbxlx`.

Unrelated dirty scene `test-places/GravityFoundryV2-Stage4-UI.rbxlx` and untracked `.agents/` were preserved. No game or assets were published.

References consulted: LihFolk Vault **AoE Telegraphs - Readable Ground Warnings**, and Roblox [WorldRoot.Raycast](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#Raycast) / [RaycastParams](https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams).
