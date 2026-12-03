# LAST IMPACT — Repository Baseline Audit
Audit date: 2026-12-03
Audited ref: main (before design branch work)
Design specification: docs/MASTER_GAME_DESIGN.md
Audit status: PARTIAL — repository files inspected; no local Godot runtime or physical Android device was available in this audit.

## 1. Repository identity and structure observed

Repository: nicolasandinoleites-sketch/Last-impact-battle-royale-
Default branch: main
Engine configuration: Godot 4.6, Compatibility / GL Compatibility renderer.
Application config name: Last Impact R03.
Startup scene: res://lobby.tscn.

Root entries observed:
- .github/
- assets/
- docs/
- scripts/
- tests/
- diagnostic.tscn
- export_presets.cfg
- icon.svg
- lobby.tscn
- main.tscn
- project.godot

Scripts observed:
- scripts/diagnostic.gd
- scripts/hud.gd
- scripts/lobby.gd
- scripts/main.gd
- scripts/player.gd
- scripts/target.gd

Assets directory observed:
- assets/tripo/README.md
No imported GLB character, weapon, vehicle, building, terrain, or environment model was visible in the inspected assets/tripo directory listing.

Tests observed:
- tests/smoke.gd

CI workflows observed:
- .github/workflows/android.yml
- .github/workflows/last-impact-unity-apk.yml

## 2. Verified current project scope

The inspected repository is a compact R03 technical prototype, not yet the complete FRONTIER Battle Royale production described in the master specification.

Evidence in current source:
- Lobby identifies itself as R03 / ALPHA TECNICA and displays OFFLINE.
- Lobby states that Battle Royale is in development.
- Armament button is disabled / reports that it is for a future revision.
- Operator presentation is a provisional geometric stand-in.
- Main scene procedurally builds an 80 m × 80 m training arena from box primitives.
- Main scene creates six static practice targets.
- Player visual is assembled from box meshes and simple leg oscillation; no imported humanoid rig/animation asset is referenced in scripts/player.gd.
- Current gameplay code supports local movement, sprint, crouch/slide, jump, camera aim/shoulder swap, raycast shooting, target elimination, reload, and local graphics profile selection.
- No battle-royale match lifecycle, deployment, loot inventory, safe zone, squads, vehicles, matchmaking, authoritative server, ranked progression, battle pass, or live event implementation was found in the inspected source files.
- The only Tripo asset guidance file describes future GLB import; no actual Tripo model was listed in that directory.

## 3. Technical configuration observations

- project.godot targets Godot 4.6 and Compatibility / GL Compatibility.
- Android export preset currently enables both armeabi-v7a and arm64-v8a. Master target is ARM64; release configuration should be reviewed and aligned without breaking the known-good R03 installation.
- Android preset currently uses package identifier com.lastimpact.prototype, app name Last Impact R03, version code 3, version name 0.3.0. These are prototype values, not a final release identity.
- Preset points to LastImpact_R03.apk.
- CI workflow installs Godot 4.6, export templates, Java 17, Android SDK platform/build tools, runs headless import and smoke checks, then exports and verifies a debug APK.
- The test script covers lobby startup, diagnostic scene, spawn/targets, movement, slide collision/stand recovery, jump, reload, graphics profile, target elimination, and reset.
- The existence of a CI workflow and test script is not proof that the latest workflow passed. A successful current run and APK artifact must be checked separately.
- No physical HONOR X5 Plus test evidence is present in the inspected repository files.

## 4. Historical project notes requiring reconciliation

Prior project notes describe Frontier Central 1.2, Paso Helix, 12 traversable buildings, four landmarks (Helix Laboratory, Nexus Tower, Forge Foundry, Harbor Terminal), eight cover placements, roads, collision, loot/vehicle placement and tests with 50 seeds.

Those elements were not present in the inspected default-branch root/asset listing or current main scene script. They may exist in a separate workspace, unpushed branch, archive, or another project artifact. They are therefore NOT VERIFIED in this repository snapshot and must not be silently discarded or falsely reported as integrated.

The earlier R03 Android APK was reported as a known-good baseline for the HONOR X5 Plus. Preserve that baseline and its signing/update compatibility. The current repository export preset package/version values must not be changed casually because they may affect installation and update behavior.

## 5. Critical gaps against the governing design specification

P0 — Establish project truth and preserve the stable baseline
- Locate and reconcile the previously reported Frontier Central 1.2 project/assets and R03 APK.
- Verify the current CI run and exact APK artifact.
- Record package ID, version code, signing identity, architecture, and checksum.
- Create a verified baseline before changing gameplay or export identity.

P1 — Replace training-only world with the real world-production pipeline
- Current 80 m training arena is not FRONTIER.
- Need terrain/world partition, sector plan, POI data, roads, elevation, streaming, navigation and reproducible spawn data.
- Need to reconcile historical Frontier Central content before recreating or overwriting anything.

P1 — Art and model pipeline
- Replace provisional box-operator visual with approved RAZE asset only after GLB, skeleton, materials, scale, collision separation, LOD, and Android performance checks.
- Add real weapon, building, vehicle, environment and prop assets through the governed asset manifest.
- No model is accepted solely on the basis of a Tripo preview.

P1 — Core Battle Royale systems
- Match state machine, deployment, loot, inventory, safe zone, match results, bots or players, squads, and server-authoritative multiplayer.
- These are absent from the inspected current scripts.

P2 — Content systems
- Operators/abilities, weapon families/attachments, vehicle handling, progression, IMPACT PASS, missions, seasons, events, ranked and economy.

P2 — Quality and device validation
- Extend automated tests as systems are implemented.
- Verify real Android behavior on HONOR X5 Plus, including frame-time, memory, thermal behavior, input latency, graphics profiles and long-session stability.

## 6. Immediate production decision

Do not begin by decorating or expanding the training arena. First recover and verify the actual FRONTIER Central 1.2 content and the stable R03 Android baseline. Then build a versioned world/POI specification and an importable asset manifest. This avoids duplicating work or overwriting the more advanced map work previously reported.

## 7. Evidence and limitations

Inspected source files: project.godot, player.gd, main.gd, lobby.gd, diagnostic.gd, hud.gd, smoke.gd, main.tscn, diagnostic.tscn, export_presets.cfg, android.yml, docs/R03.md, assets/tripo/README.md, and directory listings for repository root, scripts, assets, tests, docs, and .github/workflows.

This is a source inspection only. No Godot editor/runtime execution, CI workflow execution, APK installation, visual scene capture, physical-device profiling, or network test was performed in this audit.
