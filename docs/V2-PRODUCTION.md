# V2 production verification — 6 November 2026

Canonical playable file: `build/GravityFoundryV2.rbxlx`.

## Early progression and Scavenger — 7 November 2026

The first Sentry victory now unlocks and deploys one Scavenger Drone. V, D-pad Up, or the HUD button recalls/deploys it. It recovers visible, ready scrap within eight studs, at most once per eight seconds; it does not mine Ferrite, consume the introductory coupling, add ammunition, or collect in the combat zone or Forge menu. Claims share manual extraction's server-owned cooldown and generation ledger. Three recoveries calibrate ten-stud reach and a six-second cycle. The companion follows at 20 Hz, stays off the camera centre, and is removed on death, recall or disconnect; unlocks survive the existing session's respawn flow.

Sentry attacks now show a ground warning, charge light and status label. Hits show confirmed damage, and defeat collapses over a longer interval. Objectives explain the drone reward and calibration, guide an owned-but-unequipped Induction frame back to the Forge, and fall back to another scrap source if the shared introductory coupling was taken. Resource feedback shows cooldown seconds.

Use `powershell -File scripts/build-v2-visual.ps1 -StudioAcceptance` to temporarily include the optional progression runner in the canonical build, then open it in Studio and Play. Rebuild without the flag for delivery. The final runner passed 64 checks covering the recipe, equipment statistics/switching, capacity, rapid launches, Sentry damage/rewards/respawn, companion collection/calibration/shared depletion, recall and death/respawn cleanup. Actual player-input inspection also covered V deployment, movement and jumping with the companion. A separate two-client local-server test verified independent extraction balances, shared-coupling objective fallback, launch isolation, replicated ammunition state, locked-drone rejection and disconnect cleanup. Multiplayer companion/combat stress and persistent cross-session saving are not established by these checks. Extended command-line Luau tools remain absent. The delivery build excludes the acceptance runner.

## Atlas V4 integration and follow-up pass

Atlas V4 now replaces the old showcase in the tracked scene: 115 anchored, noncolliding, non-queryable meshes, seven material colours recovered from the existing GLB, and a lowered plaque. Native import used Upload to Roblox disabled. The rebuilt canonical file was reopened and played successfully; V4 and its colours persisted. Earlier Blender assets remain intact.

Live Studio inspection covered third-person front/side Forge views, B opening the Forge, movement across the nearby floor, E extracting scrap and Ferrite, storage, a mouse click consuming stored metal, and Sentry detection/attack damage. This was focused inspection, not a complete progression playthrough. The optional scripted progression runner was blocked by Studio Network capability restrictions; Induction purchase and Sentry defeat were not reverified.

Follow-up changes add a bounded inertial offset to storage, a storage-arrival pulse, full-duration extraction beams, smoother Sentry turning with charge/recoil motion, and a compact separator behind the existing Ferrite seams. The separator was inspected in play and Ferrite remained extractable. Final StyLua, Selene (zero diagnostics), and visual Rojo build passed. Extended Luau tools remain unavailable as described below. Windows build XML reads explicitly use UTF-8 to preserve UI symbols.

Rebuild with `powershell -File scripts/build-v2-visual.ps1` from the repository root. It combines Rojo-owned V2 code with tracked `places/BreakerQuay.scene.rbxlx`; guards reject missing imported environment, fitted equipment or Atlas display. Code-only `rojo build v2.project.json` is a diagnostic build and omits Studio-owned art.

## Delivered

- Physical source unseating and curved extraction travel, controlled two/four-slot suspension rails, accelerating launches from the actual stored position, bounded impact feedback. Inventory, depletion, damage and rewards remain authoritative on the server.
- Editable procedural pull, launch, activation and equip sequences in `src/v2/shared/Motion.luau` and `src/v2/client/Presentation.client.luau`. They layer on R15 movement using supported Motor6D/AnimationConstraint transforms; no published animation assets are required. Mechanical carriages, coils and restrained beams respond to accepted gameplay events.
- Preserved 32-mesh Rusthand cuff-fit template mounted on the spawned player's lower arm. Induction adds opposed jaws, elbow hardware, articulated pistons and stronger activation. Forge previews share the equipment factory.
- Original Tidemark Atlas model in `art/tidemark-atlas/`: editable Blender source and generation script, local animated GLB, front/back renders and mesh/triangle manifest. 122 native-imported MeshParts form a clearly labelled experimental display beside the Forge. Import uploads were disabled; local Studio materials restore authored material families. The display is noncolliding and not purchasable or wearable.
- Inspection Sentry scanning, attack alignment, hit recoil and defeat collapse, with sloped armour, service cheeks, bearings and cooling fins. Existing combat and Stage 4 UI preserved.

## Verification

The integrated fitted-equipment build passed 22 V2 gameplay assertions and 66 motion assertions in Studio. These cover extraction/depletion, duplicate rejection, two/four-slot capacity, Ferrite, earned recipe purchase, equipment switching, target and Sentry damage/rewards, HUD/onboarding, visible metal travel, activation, moving actuators, safe mounted parts and return to idle. A final combined-scene run is recorded below after completion.

Actual player input review demonstrated extraction and arm/beam activation on a spawned R15 player. Movement input changed position; running at speed 24 and jumping were observed with the equipment still mounted. Close gameplay-camera inspection was performed. Tests use optional Studio-only runners excluded from the saved playable file.

StyLua formatting, Selene linting and Rojo V2 build/sourcemap passed. The extended repository check was also attempted using Blender's bundled Python: compiler, pure Luau, server and type checks could not run because luau-compile, luau and luau-lsp are absent. Those checks are unverified, not passes.

## Practical limits

Pulling and activation are the strongest visual sequences. Launch and equip are responsive procedural baselines; more authored wrist/shoulder poses could improve polish. Custom animation assistance is optional rather than a prerequisite for further development. Enemy reactions are procedural rigid-machine motion, not skeletal animation.

A second multiplayer client, broad avatar body proportions, phone/controller input, mobile frame rate and prolonged load are unverified. Equipment is server-created and accepted action events broadcast to clients, but that is not a substitute for a two-client visual test. Original Rusthand Blender/GLB and cuff-fit test are unchanged. V1 source is unchanged; skills remain uncommitted. Nothing was published or uploaded.

Final combined-scene run: 22 gameplay and 66 motion assertions passed again with the 122-mesh Atlas display and revised Sentry present. Display meshes, skid and plaque are noncolliding, non-queryable and touch-disabled (125 parts checked). Temporary test runners were removed from the open scene; the canonical file excludes them.

