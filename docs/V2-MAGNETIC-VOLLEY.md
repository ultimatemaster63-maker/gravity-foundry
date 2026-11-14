# Magnetic Volley and magnetic presentation — 14 November 2026

Implemented on `development/gravity-foundry-v2`. Canonical playable build: `build/GravityFoundryV2.rbxlx`.

## Controls and rules

- Magnetic Volley: **R**, controller **X**, or the **VOLLEY** HUD button. Q remains the existing shoulder-camera toggle.
- Only equipped Induction grants Volley. Merely owning Induction does not. Future equipment can opt in through `MagneticProfiles`.
- 0.42-second mechanical charge; eight-second cooldown. One through four real stored objects release together, including mixed light/heavy batches. Single launch remains available during cooldown.
- No damage multiplier: existing light/heavy damage and encounter interruption rules apply. Both attacks share actual curved-flight collision checks and the existing server reward/damage routing.
- Charge reserves the current batch and blocks conflicting extraction/equipment actions. Death cancels charge and clears ammunition; in-flight metal cannot damage after its owner dies or changes character.

## Presentation and extraction

- Thin magnetic filaments with individually animated white-cyan charges moving along the same cubic curve. Capture dissipates the connection and settles the physical metal into storage.
- Original fitted gauntlet and actuator animations preserved. Rusthand uses compact, sharper connections; Induction uses stable twin filaments, longer mechanical engagement, coordinated charge and stronger recoil.
- Dimension-aware storage, a distinct ready slot, short interrupted local poles and sparse travelling containment charges. No enclosing storage rings. Curved projectiles retain their physical silhouettes and tapered individual trails.
- Normal/heavy impacts use directional swarf and brief contact flashes. Closely grouped hits reduce duplicate lights/audio; disabled components receive a distinct discharge and mechanical chips.
- Captures clone only the physical source silhouette/appearance, strip source logic and depletion attributes, and explicitly restore visibility. A reconciliation pass recovers presentation when instance replication and motion events arrive in a different order.
- Small original fasteners/ribs/hubs enrich ammunition locally. No uploaded or third-party assets were introduced.

## Focused Studio evidence

Passed in the connected unpublished GravityFoundryV2 place:

- Rusthand extraction/single launch and rejected Volley without ammunition loss.
- Existing Forge purchase at exactly **50 Salvage + 6 Ferrite**; Induction single launch.
- One-piece Volley; invalid aim rejection; duplicate Volley/single requests during charge do not duplicate ammunition.
- Cooldown rejects new Volley without consuming stored metal; normal launching works during cooldown.
- Four-piece Volley with **three light pieces and one heavy**: four release events, four practice hits, empty storage. Release spread: **0.000095 seconds**.
- Repeated recycler extraction produces visible proxies. Full storage preserves ready recycler stock.
- First-person storage inspection and basic third-person gauntlet/storage inspection.
- Death during charge produces no release and clears ammunition. Respawn retains equipment and restores visible extraction without stale proxies.
- Owning Induction while Rusthand is equipped does not grant the ability or show its indicator.
- Fresh-session physical **R** keyboard input releases exactly one stored projectile and leaves the shoulder-camera toggle unchanged.

No runtime errors were reported in the changed gameplay systems. Studio emitted pre-existing Assistant-plugin version warnings. An old opt-in contract runner in the scenery was stopped for the focused checks; the build now strips these runners unless explicitly requested.

## Automated checks and limits

Selene: zero errors, warnings or parse errors. StyLua source/test formatting passes. Rojo V2 build and canonical scenery merge pass.

The required extended check was attempted. The standalone Luau compiler/interpreter and luau-lsp are not installed in this Windows environment, so their supplemental checks could not run. Engine execution verified the changed runtime scripts. Controller/touch bindings are integrated but have not been physically tested on those devices. Audio balance and low-graphics behavior need human review. No video recording was available through the connected Studio tools.

## Preservation and resources

Existing uncommitted gameplay work was preserved in checkpoint **c8e02da** before implementation. Volley: **9270fc5**. Extraction/VFX: **6062892**. Final control/build cleanup is a separate commit.

The unrelated stage-four test-place edit and `.agents/` files remain untouched. Forge economy, unlocks, contracts, doors and map progression were not redesigned. Nothing was published or uploaded.

Applied LihFolk Vault V2 notes: **Beams and Trails** (attachment curve geometry, tapered trails and cleanup), **Projectile VFX - Muzzle, Travel and Impact** (separate release/travel/contact beats), **Collectible Pickup FX - Idle Glint, Magnet Pull and Collect Pop** (shared animation loop and authority split), and **Particle Emitters In Depth** (explicit light influence and bounded bursts). The optional asset pack was absent. All new hardware details are original geometry; particles/audio use Roblox-bundled resources.
