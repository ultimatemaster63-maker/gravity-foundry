# V2 core gameplay pass

The canonical playable file is `build/GravityFoundryV2.rbxlx`, assembled with
`scripts/build-v2-visual.ps1` from the preserved scene and V2 source.

- Recoverable sources have nearby outlines and forgiving, sight-checked selection.
  Hold E to extract; click to launch. Permanent resources are separate from ammunition.
- Rusthand carries two light pieces. Forge Induction with 50 Salvage and 6 Ferrite
  for four slots, greater reach, and extraction of the heavy flywheel.
- Light metal travels faster and deals 36 damage; the slower flywheel deals 72.
  The field rail identifies the next projectile, so mixed loads remain readable.
- Release the orange pin using heavy metal **or** defeat the Inspection Sentry.
  Either route releases the latch and bypasses security. Press F at the console
  to open the shutter and earn 15 Salvage. World state survives player death.
- Full storage rejects every extraction before source or currency changes.
  Downgrading equipment with excess ammunition is rejected without discarding it.
- The recycling outlet replenishes combat ammunition every three seconds. It
  awards no currency. Scavenger deliveries award Salvage currency, never ammunition.

For Studio regression checks, build with `-StudioAcceptance` and Play. The runner
waits for an actual F input at the processing console. It exercises progression,
combat, source cooldowns, the shutter, drone cleanup, and respawn. The companion
motion observer checks source-to-emitter fields, metal travel, actuators, trails,
and effect cleanup. Rebuild without that flag before ordinary play.
Use `-AcceptanceRoute Heavy` with `-StudioAcceptance` for the alternative route;
that variant waits for actual E extraction, a first-person mouse shot, and F after
respawning. The default Sentry route also tests death before console activation.

The 2026-11-07 Windows session also exercised E, mouse launches, movement, jumping,
and F through player controls. Normal third-person views were inspected for source
outlines, removed components, forearm equipment, and the raised shutter; a player
walked through the opening. Multiplayer and mobile acceptance remain outstanding.
The full runner passed 75 progression and 68 motion/safety assertions. A subsequent
reopen of the normal build verified a zero-difference crosshair/launch ray and a
successful mouse-fired target hit. The crosshair regression is now in the observer.
The local extended CLI suite requires Luau/compiler/language-server executables
that are not installed on this PC; formatting, Selene, and Rojo checks are available.

Critical repair acceptance: the Sentry route passed 78 progression checks and 69
motion/safety checks; the heavy bypass passed 31 route checks and 69 motion/safety
checks. Both include death before operating the console. Actual controls also
verified Ferrite from front/side approaches, first/third-person launches, ammunition
refill without currency gains, a +5 Salvage drone delivery with unchanged ammunition,
and walking the opened shutter lane. The red world tint was reproduced as an enabled
Highlight with no Adornee, then eliminated without changing Lighting.
