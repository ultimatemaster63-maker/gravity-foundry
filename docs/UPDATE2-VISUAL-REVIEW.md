# Update 2 — visual review and verification evidence

15 November 2026. Actual Studio viewport evidence, not concept renders. Reviewed the fresh first-person spawn, maintenance Forge, loading hall, Separator and Atlas annex. The room-review cameras were positioned for inspection; most screenshots also show the Studio interface and temporary test health. They are not evidence of a normal-health full playthrough.

## Corrections made from observation

1. Darkened imported panel tints after large structural surfaces appeared too bright. Reduced research-white tint and added inspection glazing, upper Separator bulkhead and a raised-gate motor pocket.
2. Connected the selected loading valves to visible pressure branches/risers; added a matching Forge service landing. Replaced the right-hand generic research coil with the existing Atlas model, then removed the retired equipment's hidden collision/query/touch obstruction.
3. Three independent reviewers identified labels and competing foreground forms as the highest-value weakness. Restricted world machinery labels to 18 studs, hid defeated contract-enemy labels, framed the main portals with thin guidance strips, and added recessed cooling grilles to functional cover. Completed Atlas research has no remaining destination marker.
4. Warden regulators retain a metal material when exposed/captured; their cyan state colour and targeting feedback remain. This prevents large cyan ammunition shapes from flaring in first person. Induction gauntlet lighting, magnetic trails and arcs remain intact.

## Independent world rubric review

Three reviewers received screenshots, the fixed Vault world rubric and a measurement packet. First criterion scores were all 5.8. Following one bounded readability correction, final reviewer totals were 8.8, 7.5 and 8.3. Median is taken **per criterion**, not by averaging their totals.

| Criterion | Weight | Final reviewer points | Median |
| --- | ---: | --- | ---: |
| W1 Composition / focal point | 3 | 2 / 1 / 2 | 2 |
| W2 Navigation readability | 3 | 2 / 2 / 2 | 2 |
| W3 Style cohesion | 2 | 2 / 2 / 2 | 2 |
| W4 Lighting / atmosphere | 2 | 1 / 1 / 1 | 1 |
| W5 Detail density | 1 | 1 / 1 / 1 | 1 |
| W6 R15 scale | 1 | 2 / 2 / 1 | 2 |

Weighted judged-criteria result: **8.8/10 provisional**. This is **not a gate-cleared release score**. Mobile GPU/texture/whole-scene triangle budgets, a complete grounding/overlap audit and whole-route safe-spawn certification remain unverified. Remaining visual opportunities are stronger lighting depth and more varied machinery silhouettes/detail distribution. The result is logged with those qualifications.

## Measured engine evidence

- Final reviewed runtime: 1,432 descendants, 1,192 BaseParts, 124 MeshParts, 20 lights including the active drone. Whole server Workspace: 2,307 descendants, 1,476 BaseParts, 387 MeshParts and 21 lights including existing authored art/player equipment. Counts vary with held metal, projectiles, wrecks and the player avatar.
- New architecture decoration: **0** unanchored/colliding/queryable/touching parts. Retired right research equipment: **0** invisible blockers. Gameplay cover, floors and gates retain their functional collisions.
- Nine installed Vault mesh copies total about 11,924 source triangles. Full-scene triangle count is not inferred from part counts.
- Actual R15 Humanoid, WalkSpeed 16. Engine character navigation from the opened annex entrance across the aligned gantry to the research cradle succeeded. This supports that segment, not every possible route or avatar configuration.
- Desktop physics approximately 60 FPS. This is not a GPU frame-time or mobile performance result.
- The five licensed external sound IDs were exercised across the review runs and reported loaded with nonzero durations. Audio mixing was not perceptually certified.
- Normal R Volley input emptied the loaded four-slot rail. After cleanup, `MagneticPresentation` returned to two persistent children (viewmodel/acquisition support), with no retained burst/projectile objects observed.

## VFX and audio bounds

Magnetic bursts use `Emit()` with zero continuous rate, sub-second Debris cleanup and no invented textures. Ordinary impact emits five particles; heavy impact eight; combined nearby Volley impacts two. Destruction adds six short sparks and three fading chips. Heavy contact adds twelve short compression strokes with a 0.26-second lifetime. Camera-distance rejection, nearby impact coalescing and a folder-child soft guard limit overlap; the guard can overshoot by one burst and is not a strict particle-count guarantee. No VFX preset was forced into the game.

Twelve pooled action voices and one quiet ambience bed bound new local audio. Generator startup's repeated ping was removed. Full VFX frame-sequence grading, listening review and real-device profiling remain outstanding; no numeric VFX quality score is claimed.

## Gameplay acceptance interpretation

The revised map completed checks 1–26 in a fresh play session using actual remotes/prompts/projectile contacts, scripted positioning and temporary 10,000 test health. The harness then attempted to fill an already-partly-loaded rail after local loose ammunition was exhausted. Correct finite-supply rules suppress emergency top-ups while ammunition remains held; this was a test-stock assumption, not a core-extraction softlock. Remaining unused entry stock was used, and checks 27–32 passed in a continuation of that same play session. The saved opt-in runner now uses entry stock for this deliberate full-rail check. Do not describe this as a single uninterrupted 32-check run.

Checks cover Rusthand, robot defeat/wreck silhouette/heavy restrictions, generator activation/three-piece batches, Carrier dismantling, Forge/Induction, full-rail wreck occupancy/duplicate rejection, baffle detachment, wreck launch, interlocks, both regulators, shutter exposure, central integrity, full-rail unique-core extraction, retained Induction, separator restart, gantry, research and Atlas calibration. Earlier slower harness attempts stopped on prompt timing or exhausted test stock; those failures are retained in the record.

Normal input separately confirmed fresh automatic tutorial presentation, T skip, held-E extraction and R Volley. The final follow-up changes are cosmetic geometry, label visibility, regulator material and completion-marker cleanup. The full combat route was not repeated for those cosmetic-only edits. A fresh final-package startup checks their integration. The original gameplay milestone also passed 31 checks in one fresh run before the expanded presentation work.

Formatting, Selene (zero errors/warnings/parse errors), Rojo and 27 mapped script/source comparisons pass. `scripts/check.py --extended` was attempted again: base checks pass; standalone `luau`, `luau-compile` and `luau-lsp` are missing, so supplemental compiler/simulation/type checks are not claimed as passing. No installation was performed.
