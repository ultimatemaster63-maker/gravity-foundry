# V2 magnetic loop test

Build: `rojo build v2.project.json -o build/GravityFoundryV2-Loop.rbxlx`.
Open the generated place in Studio and press Play. The test yard is generated only inside GravityFoundryV2Runtime. This project excludes both V1 entry scripts; default.project.json continues to build V1.

Hold E while aiming at a nearby rust-colored deposit (18 stud reach). Extracted metal settles beside the shoulders. Capacity is two pieces. Aim the center of the screen at the amber impact target and click to launch. Each confirmed hit awards 10 Salvage through V2Economy.claim. Deposits supply another piece after two seconds per player. Resources and loaded metal are session-only; death clears ammunition.

Verified in Studio on 5 November 2026 using actual E and mouse inputs, with MCP inspecting the client HUD:
- Collected one then two pieces; HUD showed 1/2 then 2/2.
- Third pull left inventory at 2/2 and displayed Field rail full.
- Two launches consumed the pieces and awarded Salvage 10 then 20, with two confirmed hits.
- Rebuilt and reopened the final HUD revision; collected and hit again, receiving 10 Salvage.
- Final output contained no gameplay errors. MCP command-thread FireServer was denied by Network capabilities; this was not bypassed. Normal gameplay client input succeeded.
- StyLua check on src/tests passed; Selene src passed with zero errors/warnings; both V1 and V2 Rojo builds passed.

Limits: prototype primitive quay and reused V1 gauntlet; no Forge, enemies, persistent profiles or authored production meshes. Controller/touch bindings exist but were not device-tested. Extended Python/compiler/type suite was unavailable because the Windows Python launcher could not run; Studio execution plus base tool checks are the validation evidence here. Camera was positioned through MCP for test aim; E/click were sent through Computer Control.
