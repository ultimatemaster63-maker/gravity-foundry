# V2 core gameplay pass

The canonical playable file is `build/GravityFoundryV2.rbxlx`, assembled with
`scripts/build-v2-visual.ps1` from the preserved scene and V2 source.

- Recoverable sources have nearby outlines and forgiving, sight-checked selection.
  Hold E to extract; click to launch. Permanent resources are separate from ammunition.
- Rusthand carries two light pieces. Forge Induction with 50 Salvage and 6 Ferrite
  for four slots, greater reach, and extraction of the heavy flywheel.
- Light metal travels faster and deals 36 damage; the slower flywheel deals 72.
  The field rail identifies the next projectile, so mixed loads remain readable.
- Release the orange shutter pin using heavy metal, defeat the Inspection Sentry,
  then press F at the processing console. The shutter opens and awards 15 Salvage.
  Encounter state is shared for the current server session.

For Studio regression checks, build with `-StudioAcceptance` and Play. The runner
waits for an actual F input at the processing console. It exercises progression,
combat, source cooldowns, the shutter, drone cleanup, and respawn. The companion
motion observer checks source-to-emitter fields, metal travel, actuators, trails,
and effect cleanup. Rebuild without that flag before ordinary play.

The 2026-11-07 Windows session also exercised E, mouse launches, movement, jumping,
and F through player controls. Normal third-person views were inspected for source
outlines, removed components, forearm equipment, and the raised shutter; a player
walked through the opening. Multiplayer and mobile acceptance remain outstanding.
The full runner passed 75 progression and 68 motion/safety assertions. A subsequent
reopen of the normal build verified a zero-difference crosshair/launch ray and a
successful mouse-fired target hit. The crosshair regression is now in the observer.
The local extended CLI suite requires Luau/compiler/language-server executables
that are not installed on this PC; formatting, Selene, and Rojo checks are available.
