# Gravity Foundry V2 — completed corrections and presentation refinements

15 November 2026. This finishes the interrupted correction update, with no new sector or enemy roster expansion. Canonical: `C:\Dev\gravity-foundry\build\GravityFoundryV2.rbxlx`. Use `scripts/open-v2.ps1` for the checked, disposable playtest copy; never save an older Studio session over the canonical.

## Current behaviour

| Issue | Delivered correction |
| --- | --- |
| Feeders stop producing | Every powered outlet repeatedly replaces its consumed piece: 2.4 s refill delay plus 1.1 s visible travel. One available piece per outlet, with no stock pile or currency reward. Replacement works even while the player holds other ammunition. |
| Induction kit is a plain block | Reinforced industrial equipment case with inset lid, end guards, locking latches, carry handle and security lamp. The Carrier/Sentry encounter guards its prompt; the lamp changes when it becomes accessible. |
| Replay retains Induction | The whole-crew replay resets ownership, kit, equipped tier and held/charging ammunition to Rusthand. The case becomes guarded again. Recovering it provides a new cycle-specific fitting grant, enabling Induction to be recovered and fitted again. Existing story core/research flags and currency are retained. |
| Boss obscures the route | Warden moved to (10,6,-142), offset from the central entrance/research route. Floor markings identify a bypass on the opposite side. No trigger coordinates were moved. |
| Boss pressure/variety | Regulator-stage tells are 1.35 s with 1.8 s recovery. Stage 2 alternates a 5×24 induction lane and 24×5 cross sweep with 1.1 s committed tells, 1.4 s recovery and shorter attack cadence. Health was not increased. Warning geometry remains the authoritative hit shape. |
| Starting clutter | Winch/stock groups moved to side service areas, original Atlas display moved away from the playable opening, overhead hook removed and the obsolete Ferrite processor assembly removed. Tutorial stock and the forward route remain central; the Forge stays at the side. |
| Disappearing currency bricks | Ferrite is presented as persistent metal assay cartridges on a labelled side cabinet: upgrade currency, no ammunition. Cartridges stay visible during recharge rather than disappearing. |
| Misleading highlights | Ready sources have bright magnetic outlines; locked/unavailable sources have dim amber outlines, with obstruction/range/tier checks. Whole-object objective glow is disabled. Protected enemy bodies get no cyan pull highlight. Failed targets have no magnetic acquisition beam. Existing aim text explains restrictions; no new oversized extractability label. |
| Invisible Volley hits | Projectile traces ignore all authoritative loaded-metal roots and their descendants, preventing rounds from striking the invisible proxies or other rounds in the batch. Hidden defeated robot bodies have collision, query and touch disabled. Decorative guards/fins retain nonquery settings through replay. |

## Presentation refinements

Preserved Induction glow and existing magnetic arcs. Heavy releases have a slightly stronger spring/recoil response; locked targets do not emit pull energy. Enemies receive short amber attack-contact discharges; Warden shutdown uses three small staggered blue discharges. Effects are local, distance-limited and Debris-cleaned. Existing impact coalescing and bounded audio voices remain.

Mechanical models receive matching shoulder guards and cooling fins using the already installed gunmetal material. These are noncolliding, nonquery cosmetic parts attached to the existing procedural models, and remain compatible with wreck capture. No new enemy type or elaborate authored animation was added. The friend's animation handoff now includes CrossSweep and current timing.

## Verification

- Gameplay correction candidate passed 40 focused checks across the route and replay/supply continuation: feeder output/repetition while loaded, guarded case, Rusthand replay reset, Induction reacquisition, wreck occupancy/duplication, Volley consumption, boss regulators/assembly/core and post-boss research.
- Effects candidate initially stopped after the harness's six-shot Loading Sentry limit, with 36 health remaining. The target still raycast correctly to its hull and took a further hit; the continuation passed through check32. This points to a bounded-shot/missed-shot harness limitation, not an invulnerable enemy or lost collision target. It is not represented as an uninterrupted final40-check run.
- Review found a genuine presentation regression: replay reset changed cosmetic guard/fins to queryable. Fixed the reset rule. The actual updated reset function was exercised on an engine model clone: eight cosmetic parts checked, zero queryable after reset; the fixture was destroyed.
- Actual viewport review covered the cleared spawn, equipment case and chamber entrance. Targeting inspection found zero bright ready outlines on locked sources, and whole-object objective glow disabled.
- Hidden defeated robot inspection found zero remaining collision/query/touch parts. Volley batch consumption passed. Broader latency/multiplayer projectile testing remains outstanding.
- Fresh final-script Studio startup: latest reset rule present, one player at100 health, architecture loaded. Normal T/E input loaded two replenished rounds. Mouse combat damaged an active Sentry, and the player took damage (100 to approximately84). This is a short normal-health combat exchange, not a full normal-health route/balance certification.
- Formatting, Selene and Rojo pass with zero lint errors/warnings. Canonical packaging verifies all27 mapped scripts. No test runner or temporary health setup ships.
- Required extended checks were attempted; standalone Luau/compiler/LSP tools remain unavailable. Mobile/controller, multiplayer, long-run performance, perceptual audio and full normal-health boss balancing remain unverified. No new numerical visual-quality certification is claimed.

## Vault resources actually used

Reused the installed V2.5.0 configuration. Consulted `roblox-ui-builder`, `roblox-system-builder` and `lihfolk-vfx`; also checked the house UI/systems guides and retained the game's own industrial presentation rather than installing their unrelated simulator/menu modules. Applied **Boss Fight Design Patterns — Attack vocabulary: tell, commit, punish**, **VFX Readability and Value — Value first: three layers**, and the router summaries for **Story State Flags and Chapter Saves** and interaction feedback. Independent code review covered replay state, traces, telegraph/damage agreement and VFX lifetime.

Reviewed the model catalogue's chest candidates: they were oak/walnut furniture rather than industrial equipment, so the case uses custom mechanical construction. Existing approved PipeRun05, Valve01, Stairs01 and gunmetal/steel/research-white material resources remain integrated; the new guards reuse gunmetal. No new Vault mesh, animation, VFX preset or texture was imported or uploaded in this correction pass. No reinstall, reconfiguration or game publication occurred.

## History and limits

`21f1da4` is the gameplay correction milestone. The final presentation/build commit is reported in the delivery message. Unrelated AGENTS, local Vault integration and UI-place changes are preserved. All verification used temporary playtest files; the canonical was produced from disk-owned source with the scenery-preserving build script, not saved from an older Studio session.
