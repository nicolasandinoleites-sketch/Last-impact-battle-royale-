# LAST IMPACT — Master Game Design and Production Reference
Version: recovered alignment 1.0
Authority: `docs/MASTER_PROMPT.md` and `docs/PRODUCTION_BACKLOG.md`
Recovered implementation source: `frontier-4x4-qa-0810`
Recovery work branch: `recovery/frontier-central-qa`

## 1. Authority

The original `docs/MASTER_PROMPT.md` is inviolable and takes precedence over this supporting design document. This document organizes the game's product vision and production requirements; it must not override technical constraints, release rules, priorities, or acceptance criteria in the master prompt and backlog.

Never restart or replace the existing project. Preserve the known-good baseline, package identity, signing, saved data, original RAZE and IGNIS X1 assets, and working gameplay systems. Use small branches and reversible changes.

## 2. Product identity

LAST IMPACT is an original third-person military-futuristic Battle Royale for Android, built with Godot 4.6, GDScript and GL Compatibility. Battlefield is a reference for broad atmospheric qualities only; do not copy protected assets, maps, characters, sounds, UI, or distinctive presentation.

The experience should prioritize:
- Readable third-person combat and responsive mobile controls.
- Distinct, recognizable districts and landmarks.
- Traversable buildings, clear entrances/exits and useful cover.
- Purposeful deployment, loot, safe-zone rotations and vehicles.
- Original RAZE and IGNIS X1 identity.
- Scalable visuals and reliable performance on lower-end Android devices.

## 3. Technical platform and baseline

- Engine: Godot 4.6, GL Compatibility.
- Language: GDScript.
- Android: ARM64 and ARMv7.
- Preserve original RAZE and IGNIS X1 models.
- The governing prompt's audited baseline is `r0754-volume`, commit `e90ee74c036b15712378d264fa6b9fb31d97c640`, CI 74 successful.
- The recovered Frontier QA branch is a later snapshot and must be ancestry-checked and revalidated before promotion.
- CI/emulator results are not physical-device approval.
- Do not claim a stable FPS target without measured device evidence.

## 4. FRONTIER world

FRONTIER is the Battle Royale world. Its current recovered QA implementation is 176 × 176 m with 16 sectors arranged 4 × 4 (A1–D4). Four named districts anchor its identity:
- HELIX — research and laboratory district.
- NEXUS — central communications/urban landmark.
- FORGE — industrial/foundry district.
- HARBOR — port/logistics district.

The recovered implementation includes 12 building centers, four corner yards, eight secondary annex entrances, four terrain crossings, four arterial corridors, a Paso Helix connection, seeded loot, navigation, and collision logic.

The 4 × 4 description refers to tactical sectors, not kilometers. The production backlog's scale-up path is 128 m to 256 m, then 512 m only after benchmark approval. Any larger world target must be explicitly reconciled with the backlog and validated through streaming, navigation, loot, safe-zone, and Android performance tests.

## 5. Building and art direction

The current map uses procedural architecture and supporting meshes. Preserve working collision and traversal while raising visual quality through:
- Original modular building kits and authored landmark silhouettes.
- Real interiors with clear routes, stairs, cover, windows, and multiple approaches.
- Coherent PBR materials, trim sheets, decals, lighting, and district palettes.
- GLB/glTF assets with verified scale, topology, normals, UVs, collision, LODs and texture budgets.
- Shared materials, MultiMesh, HLOD and sector-based visibility where measurements justify them.

Tripo AI/community assets are candidate sources, not automatic approvals. Confirm license/redistribution rights and inspect imported meshes in Godot. Keep source assets and document modifications. Do not replace RAZE or IGNIS X1 with primitive placeholders.

## 6. Core Battle Royale systems

The recovered codebase includes prototypes for lobby-to-match flow, deployment, player movement/combat, loot and supplies, safe zone, operator abilities, vehicles and results/reset behavior. Each system must be revalidated against the current source and backlog before extending it.

Required match loop:
1. Lobby and mode/operator selection.
2. Match initialization and deployment.
3. Landing and player control.
4. Loot, inventory, combat and optional objectives.
5. Safe-zone rotation and vehicle use.
6. Final engagement and match result.
7. Progression persistence and return to lobby.

Do not claim online multiplayer is complete while the game only runs local simulation. The master backlog calls for an initial authoritative Godot headless/ENet LAN test for 2–4 players before scaling.

## 7. Seasonal progression and events

IMPACT PASS, missions, seasons and limited-time events are product-design systems to be developed after core match reliability and the priority gates in the production backlog.

Design requirements:
- Free and premium cosmetic reward tracks.
- Clear XP, level, reward preview, claim state and season expiry.
- Daily, weekly, seasonal and event missions.
- Server-validated entitlements and idempotent reward claims.
- No paid damage, armor, recoil, accuracy, movement or other competitive advantage.
- Data-driven event schedules, eligibility, objectives, rewards and rollback.
- Seasonal map changes must reuse stable systems and preserve match fairness.

These systems are design requirements, not claims that they are implemented in the recovered branch.

## 8. Quality and acceptance

A feature is complete only with code, tests, reproducible results, regression evidence and visual review where applicable. APK delivery requires signature, SHA-256, ABI, changelog and installation/update checks. Physical-device validation on HONOR X5 Plus must record the device/OS, profile, duration, frame-time percentiles, memory/PSS and thermal observations where available.

Follow the exact task priority and acceptance criteria in `docs/PRODUCTION_BACKLOG.md`. Do not skip blocked P0 tasks to polish lower-priority content.
