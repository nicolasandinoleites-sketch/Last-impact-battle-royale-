# LAST IMPACT — MASTER GAME DESIGN DOCUMENT
Version: 1.0
Status: Governing design specification
Engine target: Godot 4.6
Platform target: Android ARM64
Primary device for performance validation: HONOR X5 Plus
Camera: Third-person
World: FRONTIER, 6 km × 6 km
Primary operator: RAZE
Initial performance target: stable 30 FPS

## 0. Authority and change control

This document operationalizes the approved LAST IMPACT Master Production Prompt. It is the governing reference for design decisions. Any proposed change that conflicts with it is rejected unless the project owner explicitly revises the specification.

Preserve the existing working project, stable builds, scenes, assets, and gameplay. Do not replace functioning systems merely to modernize them. Audit first; change only with a traceable reason, reversible implementation, and test evidence. Never report a feature as complete because a design, script, model, or UI mock-up exists.

The game must have an original identity. Blood Strike, PUBG: New State, Farlight 84, Knives Out, and Call of Duty: Mobile are references for production methods and broad design principles only. Do not copy proprietary assets, maps, UI layouts, characters, names, animations, sounds, or distinctive trade dress.

## 1. Product vision

LAST IMPACT is an original futuristic military battle royale for mobile. Its core promise is readable, tactical, high-mobility third-person combat in a large, varied, traversable world. Every major location should support meaningful decisions: where to land, how to loot, how to rotate, where to fight, and how to escape.

Pillars:
1. Readable tactical combat: clear silhouettes, responsive controls, predictable weapon behavior, useful cover.
2. Traversable world: real interiors, multiple elevations, alternate routes, and recognizable landmarks.
3. Purposeful mobility: grounded traversal first; advanced movement must have counterplay and clear costs.
4. Fair progression: cosmetics and expression, not paid combat power.
5. Seasonal world: reusable systems for missions, events, rewards, and map changes.
6. Mobile-first performance: scalable visual quality and reliable frame pacing on the reference device.

## 2. Reference-game synthesis

- Blood Strike: study fast match pacing, character ability readability, weapon handling, and event cadence.
- PUBG: New State: study survival pacing, tactical rotations, vehicles, weapon customization, and believable POI composition.
- Farlight 84: study expressive movement, vertical combat, and futuristic visual language; gate advanced movement with balance and performance tests.
- Knives Out: study broad territorial variety, settlement spacing, exploration, and squad travel.
- Call of Duty: Mobile: study seasonal packaging, battle-pass reward tracks, missions, event surfacing, and progression communication.

Transfer principles, not implementations. Each borrowed principle must be adapted to LAST IMPACT's own fiction, balance, controls, and technical budget.

## 3. Match and gameplay loop

Primary loop:
1. Enter lobby and select operator, loadout cosmetics, and mode.
2. Matchmaking / match start.
3. Deploy into FRONTIER.
4. Loot, gather information, choose routes, and engage or evade.
5. Rotate as the safe zone changes.
6. Complete optional dynamic objectives when their risk/reward is worthwhile.
7. Survive to final engagement.
8. Results, XP, mastery, mission progress, and season progress.
9. Return to lobby.

The exact player count, match duration, zone timings, damage values, weapon statistics, and server tick rate remain data-driven tuning variables. Do not invent final values before telemetry and playtesting.

## 4. FRONTIER world design

World footprint: 6 km × 6 km. Treat the world as a connected set of authored sectors and POIs, not a uniform carpet of buildings.

Known design continuity to preserve and audit:
- Frontier Central 1.2 work included Paso Helix connecting Helix and Nexus.
- Reported blockout included 12 traversable buildings and four landmark buildings: Helix Laboratory, Nexus Tower, Forge Foundry, and Harbor Terminal.
- Existing roads, raised crossings, paths, eight cover placements, gravel, vehicle avenues, collision, routes, loot and vehicle placement were previously reported as tested with 50 seeds.
These are historical project claims, not current verification. Inspect the current project and validate them before relying on them.

### 4.1 Macro-regions

The following are design targets, not a claim that every region already exists:
- Dense urban core: high-risk close/medium-range combat, vertical routes, strong landmarks.
- Industrial district: warehouses, production halls, machinery, vehicle access, long sightlines broken by cover.
- Military sector: hardened compounds, hangars, controlled entrances, high-value loot with exposure.
- Residential/commercial settlements: smaller buildings, alleys, courtyards, mixed engagement ranges.
- Technology/research complex: laboratories, server facilities, distinctive lighting and interiors.
- Port/logistics sector: containers, cranes, warehouses, vehicle lanes, water-edge navigation.
- Natural outskirts: woodland, ridgelines, drainage, concealed rotations, lower building density.
- Subterranean facilities: bunker or service access, constrained routes, high-risk objectives.

Final sector boundaries and coordinates must be derived from the actual terrain and existing POI layout after audit. Do not place all landmarks in the center or create repetitive radial symmetry.

### 4.2 POI specification

Every POI must have a data record containing:
- Stable ID and display name.
- Sector and category.
- Intended risk tier and reward tier.
- Primary landmark and visual signature.
- Loot budget and spawn rules.
- Entry, exit, and rotation routes.
- Engagement ranges supported.
- Cover and elevation profile.
- Vehicle spawn eligibility.
- Dynamic-event eligibility.
- Navigation and minimap metadata.
- Performance budget and streaming cell.

Each major POI needs at least two viable approach/escape options where terrain permits. Avoid dead-end compounds unless the risk/reward explicitly justifies them.

### 4.3 Building and interior standards

A building is gameplay-ready only when:
- Its entrances are readable and collision-safe.
- Its interior is genuinely traversable.
- Stairs, ramps, doors, floors, and landings connect correctly.
- It has intentional cover and sightlines.
- It supports a coherent combat range.
- It has no accidental trapping spots or out-of-bounds gaps.
- Loot placement is reachable and does not block movement.
- Exterior silhouette is recognizable at relevant viewing distances.

Use modular kits for walls, floors, doors, windows, stairs, roofs, trims, and props. Create landmark buildings with bespoke silhouettes and interior layouts. Do not populate the map with repeated empty shells.

### 4.4 Combat-space distribution

Balance close-, medium-, and long-range spaces across each rotation route. Use terrain, buildings, vegetation, and hard cover to break excessive sightlines. Avoid both uninterrupted sniper corridors and over-dense maze-like interiors. Validate with traversal and combat tests, not visual judgment alone.

### 4.5 Loot, vehicles, and safe-zone system

Loot and vehicle spawns must be reproducible from seeded data and configurable by POI risk tier. Safe-zone logic must produce varied endgames and avoid systematically favoring the same sector. Validate zone samples across many seeds and record:
- POI inclusion frequency.
- Rotation distance and estimated travel time.
- Vehicle availability.
- Loot distribution.
- Endgame terrain quality.
- Frequency of inaccessible or unfair circles.

## 5. Operators and abilities

RAZE is the primary operator and the first quality benchmark for character presentation, movement, animation, and equipment.

Initial class concepts:
- RAZE — Assault.
- PHANTOM — Reconnaissance.
- TITAN — Defense.
- SERAPH — Support.
- SPECTRE — Infiltration.

These are role directions, not finalized ability specifications. Every ability requires:
- Clear gameplay purpose and counterplay.
- Activation, duration, cooldown, range, and resource rules.
- UI and audio/visual telegraph.
- Network authority and replication rules.
- Accessibility/readability review.
- Balance test against all other roles.

Do not make paid operators stronger. Cosmetic operator variants must not obscure hitboxes or create unfair visibility.

## 6. Weapons and combat

Weapon categories: assault rifles, SMGs, marksman rifles, sniper rifles, shotguns, LMGs, sidearms, and special weapons.

Each weapon data definition must include damage model, fire mode, rate of fire, recoil, spread, reload, magazine, ammunition, effective range, projectile/hitscan behavior, attachments, audio, VFX, animation set, and network validation.

Create weapon families with distinct handling. Attachments should make meaningful trade-offs rather than universally improve every statistic. Cosmetic weapon skins must not change competitive performance or conceal critical visual feedback.

## 7. Movement and vehicles

Baseline movement must be polished before advanced mobility is added: walk, run, sprint, crouch, jump, vault/climb where authored, fall, prone only if supported by the control design, and swimming only where the world requires it.

Advanced movement candidates include slide, controlled boost/jet propulsion, and specialized traversal. Each must have:
- A clear stamina, cooldown, fuel, or exposure cost.
- Predictable mobile controls.
- Readable start/end states.
- Counterplay and vulnerability windows.
- Animation and camera support.
- Performance and network tests.

Vehicles require independent handling profiles, acceleration, braking, steering, suspension, collision, damage, passenger seats, enter/exit, audio, camera, and spawn rules. Vehicle physics must be tuned for mobile input and server authority.

## 8. Dynamic match systems

Candidate mechanics include deployable cover, drones, high-risk bunkers, anomaly sectors, evolving armor, territory control, supply drops, and squad objectives. Each must pass a design gate:
1. Does it create a meaningful decision?
2. Is its counterplay clear?
3. Does it avoid pay-to-win?
4. Does it fit the fiction?
5. Can it be implemented and networked reliably?
6. Can it run within the mobile performance budget?

Reject mechanics that are merely decorative or duplicate another system without adding depth.

## 9. IMPACT PASS, progression, and economy

IMPACT PASS uses free and premium reward tracks. Reward categories may include operators, weapon cosmetics, camouflage, backpacks, parachutes, emotes, animations, profile cards, emblems, titles, and season currency.

Requirements:
- Clearly show level, XP, reward preview, and unlock condition.
- Support daily, weekly, seasonal, and special missions.
- Keep reward claims idempotent and server-validated.
- Maintain a season history and entitlement record.
- Disclose premium purchase contents and currency costs.
- Do not sell combat stats, damage, recoil advantages, or exclusive gameplay power.

Progression systems: account XP, operator mastery, weapon mastery, ranked rating, free currency, premium currency, inventory, collections, shop, and season progress. Economy values require a documented earn/spend model and exploitation review before release.

## 10. Seasons and live events

A season package contains theme, fiction, visual identity, map content, cosmetics, pass, missions, event schedule, rewards, and release notes.

Event definitions must be data-driven and include:
- Stable event ID and version.
- Start/end time and timezone policy.
- Eligibility and mode restrictions.
- Objectives and progress rules.
- Reward table and claim limits.
- UI presentation.
- Server validation.
- Fallback behavior if an event is disabled or expires.

Event families: world incidents, PvE threats, facility control, squad challenges, exploration, tournaments, community milestones, and limited-time match modifiers. Seasonal content must reuse robust systems and must not require rewriting core gameplay for each event.

## 11. UI/UX

Audit and design lobby, operator selection, inventory, arsenal, pass, missions, events, shop, ranked, profile, settings, HUD, and results.

Use an original visual system with consistent typography, spacing, iconography, hierarchy, motion, and color semantics. Prioritize touch target size, safe areas, legibility, low-latency feedback, and localization. HUD controls must be configurable.

Graphics settings must scale resolution, texture quality, shadows, effects, view distance, particles, and frame-rate target. Never hide essential combat information at low settings.

## 12. Art and asset pipeline

Use Tripo AI and community assets as candidate sources, with Blender as the validation and preparation tool.

Asset acceptance checklist:
- License and redistribution rights confirmed.
- Correct scale, orientation, and origin.
- Clean topology and normals.
- UVs and material slots validated.
- PBR maps correctly authored.
- Collision meshes simplified.
- LODs created where beneficial.
- Texture sizes and compression appropriate.
- Rig/animation compatibility verified.
- File size, draw calls, and memory cost measured.
- In-engine appearance reviewed under gameplay lighting.

Do not import assets solely because a preview looks attractive. Keep a manifest with source, license, author, modifications, technical stats, and target use.

## 13. Mobile performance and reliability

Reference device: HONOR X5 Plus. Initial target: stable 30 FPS, measured in representative gameplay rather than an empty test scene.

Profile CPU, GPU, memory, loading, draw calls, physics, animation, particles, and thermal behavior. Use appropriate LOD, frustum/occlusion culling, streaming, texture compression, batching/instancing, and effect scalability. Define low/medium/high profiles. Record frame-time percentiles and sustained performance, not only average FPS.

## 14. Multiplayer and competitive integrity

Do not claim online Battle Royale completion while only local simulation exists.

Target architecture requires authoritative server decisions for movement validation, firing/hit results, loot, inventory, abilities, vehicle state, match phase, safe zone, progression, rewards, and purchases. Define replication, interpolation, lag handling, disconnect/reconnect, matchmaking, squad lifecycle, telemetry, and anti-cheat boundaries.

Test packet loss, latency, reconnect, race conditions, duplicate reward claims, and malicious client input.

## 15. Quality gates

A feature is complete only when all relevant gates pass:
- Functional: expected behavior works.
- Visual: reviewed in-engine at gameplay camera distance.
- Collision: no clipping, trapping, or invalid navigation.
- Performance: within measured device budget.
- UX: touch controls and feedback are usable.
- Network: authoritative and synchronized where applicable.
- Regression: existing stable systems still work.
- Evidence: test procedure, result, build/commit, and known limitations recorded.

A generated asset, code stub, mock-up, or successful editor import is not proof of completion.

## 16. Production order

A. Audit repository, project, scenes, scripts, assets, build pipeline, and stable Android build.
B. Establish a verified baseline and defect register.
C. Audit FRONTIER terrain, sectors, POIs, roads, buildings, interiors, loot, and vehicles.
D. Correct map readability, traversal, combat spaces, and art consistency.
E. Validate character, animation, weapons, and vehicles.
F. Complete core match loop, loot, zone, and match results.
G. Implement progression, IMPACT PASS, missions, and economy.
H. Implement reusable seasons and events.
I. Build and validate authoritative multiplayer.
J. Profile and optimize on HONOR X5 Plus.
K. Run regression and release validation.

Prioritize critical blockers, then high-impact work. Parallelize only independent tasks. Maintain a single source of truth for task status.

## 17. Required production reporting

For every work session, record:
- Baseline commit/build.
- Exact files inspected or changed.
- Defects found.
- Implementation completed.
- Tests executed and results.
- Performance measurements where relevant.
- Remaining blockers.
- Next task in priority order.

Use statuses: NOT AUDITED, BLOCKED, IN PROGRESS, IMPLEMENTED, VERIFIED. Only VERIFIED means complete.

## 18. Immediate next action

Begin with Phase A: inspect the current repository and actual Godot project before changing game content. Identify the active branch, project.godot, scenes, scripts, assets, Android export configuration, and latest stable build. Reconcile actual files with historical notes, including Frontier Central 1.2 and the reported 12 traversable buildings/four landmarks. Produce a verified baseline and prioritized defect register. Do not overwrite the stable branch or claim an audit is complete until files have actually been inspected.

## Definition of success

LAST IMPACT is a distinct, polished, fair, and technically reliable futuristic mobile Battle Royale with a memorable 6 × 6 km FRONTIER world, functional interiors, responsive third-person combat, original operators and weapons, vehicles and purposeful mobility, reusable events and seasons, a fair IMPACT PASS, and stable performance on the reference Android device.
