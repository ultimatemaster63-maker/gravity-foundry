# Update 2 — actual Vault resources and asset provenance

15 November 2026. Installed Vault: `C:\Dev\LihFolk-V2`, version 2.5.0. The existing installation and configuration were reused, with no reinstall, library-wide import or dataset content shipped.

## Guides actually consulted

| Guide | Application |
| --- | --- |
| `lihfolk-worldbuilding` | Macro-to-micro room composition, zone briefs, path clearance, architecture before effects, player-view review and light/instance budgets. |
| `lihfolk-assets` | Search catalogues first, inspect contact sheets, require approved gates/families and preserve license provenance. |
| `roblox-asset-import` | Selected GLB import, bottom-centre pivots, scale/orientation checks, static decorative collision and material integration. |
| `lihfolk-vfx` | Client presentation, short bursts, readable magnetic filaments, restrained impact layers and cleanup. |
| `lihfolk-sfx` | Licensed sound sources, one quiet environment bed, bounded impact voices and distance rolloff. |
| `quality-score` | World/VFX rubrics, independent review, targeted corrections and explicit evidence limits. |

The animation pipeline `Animations/PIPELINE.md` was consulted for the existing animation handoff; the R15 sword clips were not imported into mechanical robots. These are the guides used, not all 22 installed skills.

## Knowledge notes actually used

- **World Composition and Set Dressing — Designed, Not Scattered:** useful utility groups, framing, negative space and routes instead of random props.
- **Zone and Biome Art Direction:** warm maintenance quay, amber freight processing, cool tall separator and clean research annex, with local lighting blends.
- **Modular Environment Kits:** repeat a coherent panel/support language and align utility runs.
- **Stylized Lighting Recipes:** readable ambient values, restrained bloom and focal task lighting.
- **VFX Readability and Value — Lessons from Blind Reviews:** smaller flashes, narrow filaments, silhouette preservation and limited overlapping Volley impacts.
- **Ambient Soundscapes — Layer Stacks, Overlapping Zones and Voice Pools:** one zone-blended ambience loop and a capped voice pool.
- **Combat Sound Design and Feedback**, **Projectile VFX — Muzzle, Travel and Impact**, **Sound Fundamentals:** selectively read router summaries for action timing and differentiated impact sounds.
- **Boss Fight Design Patterns**, **Timing Spacing and Frame Charts**, **Replicating VFX — Server Validates, Clients Render**, **Onboarding and FTUE — Tutorials That Keep Players:** dismantling stages, committed anticipation/recovery, authoritative actions with client effects, and compact automatic onboarding in the gameplay milestone.

## Imported Vault geometry

All three model catalogue entries passed A1–A18. Catalogue/contact-sheet review preceded import. Assets are retained as reusable templates in `ReplicatedStorage.LihFolkEnvironmentAssets`; runtime installations are anchored, noncolliding, nontouching and excluded from target/projectile queries.

| Pack path | Triangles per original | Runtime use | Imported mesh ID |
| --- | ---: | --- | --- |
| `Models/Kits/Props/PipeRun_05.glb` | 1,264 | Four loading service runs and two Warden utility runs | `92919886306976` |
| `Models/Kits/Props/Valve_01.glb` | 1,960 | Two loading pressure valves with connected branches/risers | `111375835027926` |
| `Models/Kits/Modular/Stairs_01.glb` | 420 | Small Forge service stair with inspection landing | `107726010793549` |

The nine installed mesh copies add approximately **11,924 source triangles**. This is not the whole-scene triangle count. The existing Atlas V4 (115 MeshParts) is reused as an annex test-frame demonstrator; it is existing project art, not a Vault asset. Its original display is preserved.

## Imported PBR materials

All selected material families passed their catalogue gates. Base colour, normal, roughness and metalness maps were imported. Background structural panels are deliberately tinted darker than their source previews.

| Pack material | MaterialVariant | Use |
| --- | --- | --- |
| `scifi_panels_gunmetal_001` | `LF_Gunmetal` / Metal | Structural wall/roof cassettes and equipment plinths |
| `metal_plates_steel_000` | `LF_SteelPlates` / DiamondPlate | Processing/Separator service decks and Forge landing |
| `scifi_panels_white_000` | `LF_ResearchWhite` / Metal | Research insulation and maintenance cabinets |

Map IDs (colour / normal / roughness / metalness):

- Gunmetal: `115308965610860` / `100764931496478` / `132717066424151` / `133344109419620`.
- Steel plates: `130932492070051` / `109461300062171` / `121072687390551` / `132396605468986`.
- Research white: `99306043001770` / `109632731060272` / `114937877558953` / `104410368368384`.

Studio initially serialised stale generated `TexturePackContent` cache references. The build clears only those LF material cache fields and preserves the source maps. The corrected candidate loads without the earlier missing-cache messages.

The 3D importer had **Upload to Roblox model disabled**, but it still registered mesh/image content internally to produce these Roblox asset IDs. This is an asset import, not experience publication. No game was published. The pack's license permits game use; no standalone asset library is included in delivery.

## Audio actually used

These are real results from Studio's licensed Creator Store audio catalogue, credited to **ProSoundEffects**, description “Courtesy of Pro Sound Effects.” They are not Vault audio files. Sound source attributes are also retained in code.

| ID | Catalogue title | Use |
| --- | --- | --- |
| `9125767459` | Pod Idle Or Cruising Fast Speed Constant Tone 1 | Single low-volume ventilation/machinery bed, blended by zone |
| `9125672726` | Metal Impact Sledge Hammer Hits On 5 Ft I-Beam 13 | Alternating light metal impacts |
| `9125672562` | Metal Impact Sledge Hammer Hits On 5 Ft I-Beam 9 | Alternating light metal impacts |
| `9116673944` | Metal Impact Heavy Clunking Hits Scraping 4 | Alternating metal impacts |
| `9116673678` | Metal Impact Heavy Clunking Hits Scraping 1 | Lower-pitched heavy/wreck impact |

Roblox-bundled short samples remain for extraction, launch, storage and machinery cues. The old repeating generator ping was made a one-shot. A 12-voice pool bounds local action sounds, and one ambience voice prevents zone-loop layering. Engine load verification is recorded separately from perceptual listening quality.

## Deliberate exclusions and custom work

Reviewed Modular/Props contact sheets and the `scifi_panels` / `metal_plates` sheets. Medieval arches, wood barrels/crates and lanterns did not fit the industrial art direction. The pack's CrescentDouble/IceBall VFX were reviewed as unsuitable references; **no shipped VFX preset, sky or animation clip was imported**.

Facility load-bearing frames, roof shoulders/glazing, cover, machinery enclosures, conveyor mechanisms, research analyzer arms and magnetic effects remain custom code-native geometry. They fit the mission coordinates and articulated gameplay better than unrelated props. The existing gauntlet glow and projectile arcs remain intact.

## Presentation design and limits

Keep the original short mission route and all trigger locations. Use taller architecture to distinguish the Separator, visible connected services in processing and a recognisable Atlas test frame in the annex. Keep the combat floor quiet; place the strongest colour on objectives, energy and warnings. Retain simple procedural mechanical timing for replacement with the friend's authored animation.

The pass adds no decorative collisions or projectile blockers. Whole-scene mobile frame time, texture memory, original Atlas triangle count and a thermal/device soak are not certified. Three independent reviews produced a provisional 8.8 median by judged criterion after the readability correction; the missing hard-gate evidence prevents an overall release-quality pass. See the visual review record for the complete table and limits.
