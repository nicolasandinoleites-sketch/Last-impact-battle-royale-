# FRONTIER Central — Recovery and Reconciliation Audit
Date: 2026-12-03
Recovery branch: recovery/frontier-central-qa
Recovered source branch: frontier-4x4-qa-0810
Governing specification: docs/MASTER_PROMPT.md
Status: SOURCE RECOVERED; INTEGRATION AND RUNTIME REVALIDATION PENDING

## 1. Recovery result

A substantially more complete FRONTIER project was found in the repository branch `frontier-4x4-qa-0810`. This is the source branch for the recovery branch. It contains the Godot project, the FRONTIER map implementation, Battle Royale scenes, gameplay systems, QA fixtures, RAZE and IGNIS GLB assets, Android export configuration, and versioned production notes.

This is not the same source snapshot as the default `main` branch inspected earlier, which contains the smaller R03 technical prototype. The R03/main branch is preserved; no files were overwritten and no merge into main was performed.

## 2. Recovered files and systems

Key files:
- `project.godot` — project name Last Impact Frontier QA, version 0.8.1.0-frontier-qa, Godot feature 4.6, GL Compatibility.
- `battle_royale.tscn`, `lobby.tscn`, `deployment_preview.tscn`, `survival.tscn`.
- `scripts/frontier_map.gd`, `frontier_layout.gd`, `frontier_terrain.gd`, `frontier_landmark.gd`, `frontier_annex_interior.gd`, `frontier_corner_yard.gd`, `frontier_helix_pass.gd`.
- `scripts/frontier_deployment.gd`, deployment cabin/flight/camera/asset modules.
- `scripts/survival_zone.gd`, `survival_inventory.gd`, `survival_pickup.gd`, `battle_supplies.gd`, `vehicle_director.gd`, `frontier_vehicle.gd`, `raze.gd`, `ignis.gd`.
- QA fixtures: `tests/frontier_expanded.gd`, `frontier_real_deployment.gd`, `vehicles.gd`, `lobby_battle_royale.gd`, plus regression, animation and gameplay tests.
- `assets/tripo/raze.glb`, `assets/tripo/ignis_x1.glb`, source GLBs and base-color images.
- `docs/MASTER_PROMPT.md`, `docs/PRODUCTION_BACKLOG.md`, `docs/QA_DEVICE_PROTOCOL.md`, and versioned R07.x notes.

## 3. Actual map scale and 4×4 meaning

The recovered QA branch implements a square map with `Layout.HALF_EXTENT = 88.0`, therefore 176 × 176 Godot world units/meters, and a 4 × 4 tactical sector grid (16 sectors A1–D4). The 4×4 label describes the sector layout; it does NOT mean 4 km × 4 km.

The production backlog separately records a staged expansion path: 128 m to 256 m, then 512 m only if the benchmark passes. The older R0793 note describes a 256 × 256 m experiment, while the recovered 0.8.1.0 QA map script and QA note specify 256 × 256 m (current source after expansion; original recovered QA snapshot was 176 × 176 m). Treat the current source code and matching QA fixture as the current recovered map footprint; retain the R0793 dimension as historical context, not the current footprint.

A previous planning note that described FRONTIER as 6 × 6 km is not supported by the governing master prompt or recovered source. It must not be treated as an approved implementation requirement.

## 4. Recovered layout features found in source

- Four named districts/landmarks: HELIX, NEXUS, FORGE, HARBOR.
- Twelve building centers in the expanded map path.
- Four corner yards with labels A1, D1, A4, D4.
- Eight secondary side entrances/annexes.
- Four terrain crossings.
- Paso Helix terrain connection.
- Four arterial avenue corridors.
- Seeded Battle Royale loot: 31 pickups, deterministic checks over 128 seeds in `tests/frontier_expanded.gd`.
- 4 × 4 sector navigation grid with 2 m cells.
- Safe-zone, deployment, loot, vehicle and reset fixtures.

### Cover-count discrepancy

The current `scripts/frontier_map.gd` has nine inner cover positions in its primary cover list, plus eight outer cover placements in the expanded branch. Earlier notes described eight cover placements. Do not delete or reduce cover based on the old count alone. Reconcile intended cover inventory against in-game screenshots and collision/navigation tests.

## 5. Asset audit

The recovered Tripo directory contains RAZE and IGNIS X1 GLB assets and their source/texture files. The inspected directory does not contain production GLBs for the landmark buildings, vehicles, or full environment kit.

The four landmark buildings and supporting structures are currently generated procedurally by scripts. The two drivable vehicles are documented as primitive/procedural prototypes; no authentic Tripo vehicle asset was confirmed in the inspected source. This is a known art-quality gap, not a reason to discard the working gameplay/collision code.

Any replacement must preserve gameplay collision, doors, traversal, camera clearance, spawn points, navigation, and mobile draw-call budgets. Keep source GLBs and licensing records.

## 6. QA evidence and unresolved contradictions

The branch's `docs/frontier-4x4-qa.md` reports:
- 16 navigable sectors, interiors, collisions, courtyard entrances and side access checks.
- Loot determinism over 128 seeds.
- Deployment, vehicle and lobby entry fixtures.
- An APK exported with Godot 4.7.2 for ARM64 and ARMv7.
- Physical installation and HONOR X5 Plus performance still pending.

However, `project.godot` declares Godot feature 4.6 / GL Compatibility, while the QA note reports a Godot 4.7.2 APK export. Resolve the exact editor/export-template version and rerun the build from the recovered branch before claiming reproducibility.

The current repository snapshot has not been executed in this chat environment. Source and test files were inspected, but Godot runtime, CI, APK install, visual capture, and HONOR X5 Plus profiling have not been run here.

## 7. Authority and preservation

`docs/MASTER_PROMPT.md` remains the governing specification. Its key constraints include:
- Continue the existing project; do not restart or replace it.
- Godot 4.6, GL Compatibility, GDScript.
- Android ARM64 and ARMv7.
- Preserve original RAZE and IGNIS X1 assets.
- Preserve package identity, signing and saves.
- Use the production backlog to choose the next unlocked task.
- Keep physical-device validation separate from CI/emulator evidence.
- Never claim unexecuted tests or unmeasured FPS.

The master prompt identifies baseline `r0754-volume` / commit `e90ee74c036b15712378d264fa6b9fb31d97c640` and CI 74 as its audited baseline. The recovered 0.8.1.0 branch is a later development snapshot; verify its ancestry and changes before selecting it as the new active baseline. Preserve the original baseline APK and its signing/update compatibility.

## 8. Next implementation gates

1. Compare recovered branch ancestry with the master-prompt baseline and identify the last known-good Android APK.
2. Resolve Godot 4.6 versus 4.7.2 export discrepancy.
3. Run the recovered branch's full smoke/regression/FRONTIER fixtures and record CI run IDs.
4. Inspect generated map screenshots/video for POI readability, interior traversal, cover, and terrain quality.
5. Install the signed ARM64/ARMv7 QA APK on HONOR X5 Plus and follow `docs/QA_DEVICE_PROTOCOL.md`.
6. Only after the above gates pass, begin art replacement and measured map expansion. Keep existing gameplay collision and traversal intact.

## 9. Evidence scope

This audit is based on repository source inspection at `frontier-4x4-qa-0810`, including project configuration, map/layout/terrain/landmark scripts, Battle Royale and vehicle tests, Tripo asset directory, QA note, master prompt, and production backlog. It is not a runtime or device QA pass.


## 256 m expansion update (2026-12-03)

`frontier_layout.gd` now sets a 128 m half-extent. The expanded map redistributes the eight outer annex buildings, 12 perimeter loot sites and four corner yards to the new 256 m boundary. The regression fixture expectations were updated. The prior CI run predates these changes and failed in `rival_auto_reset`; it does not validate this expansion. A fresh Godot 4.6 run and Android exports are still required.
