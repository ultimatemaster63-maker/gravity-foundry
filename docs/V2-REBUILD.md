# Gravity Foundry V2 rebuild — 14 November 2026

The canonical place is `C:\Dev\gravity-foundry\build\GravityFoundryV2.rbxlx`, on `development/gravity-foundry-v2`. The accompanying place file is a delivery copy. Nothing was published or uploaded.

Implemented:
- Rebuilt the stale canonical place. The Studio-loaded old version contained `data.details` renderer references and lacked the current contract code. All 18 mapped scripts are now verified against disk source whenever a shipping place is built. Formatting, syntax and lint checks run before output replacement; candidate output is checked before replacing the playable file.
- Basic physical outlets replenish in 0.2 seconds, below extraction cadence, and award no currency. Heavy stock remains limited. The Scavenger has separate collection cooldowns.
- Tutorial steps use accepted server capture/launch flags, retained through death in the session. Added a short arrival prompt and a right-side objective tracker. Ferrite gets an explicit currency-only label and receipt.
- Replaced three waves with feed-jam extraction, one complementary carrier/Sentry encounter, physical kit recovery, and a 180-Salvage fitting grant. Rusthand can complete this introductory mission without farming.
- Carrier movement pressures supply positions; its shield protects a nearby Sentry. Extracting the shield interrupts the carrier and removes the defence. The Sentry commits a long lane warning.
- Induction removes a heavy passage baffle and stores its metal. A three-Sentry interlock encounter gives Volley an immediate use, with separate real projectiles assigned to nearby group targets. Existing gauntlet glow, animation, curved flight and Volley UI are retained.

Verification:
- Studio was launched automatically, the canonical file opened, and the integration connected. Canonical source was synced into the open place for the engine tests.
- In-engine capture, visible proxy creation, launch and temporary-field cleanup passed for `Exposed drive coupling` (`scrap:1`), `Metal deposit 2` (`scrap:2`), and `Metal deposit 3` (`scrap:3`). All three Ferrite seams (`ferrite:1`–`ferrite:3`) correctly awarded currency without ammunition.
- The original report did not identify the three failing objects. The tested objects above cannot conclusively be matched to those original reports. The stale renderer is a confirmed defect, not proof of the cause of every previously reported failed extraction.
- Engine checks passed inspection security, feed activation, real enemy damage, Rusthand shield extraction, both loading-security kills, kit recovery, affordability, Forge fitting, heavy-baffle extraction, and a three-projectile Volley clearing the interlock group.
- The resumed final section passed Warden defeat using earned heavy ammunition, facility restart and its reward, and replay resetting machinery while retaining equipment and currency. The final fresh-session smoke check confirmed the HUD, gauntlet, right-side tracker, and explicit Ferrite labels, with no runtime errors logged.
- After the local Studio save, all 18 embedded scripts were checked again against final source and matched.
- Testing used real server remotes and proximity prompts in one Studio session, with scripted positioning. Interrupted sections were resumed after fixture movement/respawn and heavy-stock cooldown issues; this is not an uninterrupted human playthrough or an 8–12-minute timing result.
- Full-source StyLua and Selene checks passed with zero lint warnings/errors. The required Python extended-check entry point could not run because Python is not installed in this environment.

Limitations:
- Equipment/progression remain session-only, retained through death and replay. Cross-session saving was not added.
- Original three-source identification, fresh-player comprehension, natural route duration, multiplayer, touch/controller layouts and return visits remain unverified.
- No replay-route variation was added. The existing Warden regulator mechanics were preserved; their extraction was not separately retested in this session.

Checkpoints:
- `374eb04` — canonical place reconciled with current source.
- `374142b` — build parity verification and extraction visibility.
- `917190f` — ammunition, Scavenger separation and action-based guidance.
- `95f5bd8` — loading-line operation and kit recovery.
- `5d45e75` — heavy baffle and Volley encounter.
- `74f974f` — explicit currency presentation and updated acceptance route.

Unrelated local edits to `test-places/GravityFoundryV2-Stage4-UI.rbxlx` and the existing untracked `.agents/` folder were preserved and excluded from these commits. Relevant vault guidance consulted: **Combat Systems Architecture**, particularly server-owned intent validation and damage authority.
