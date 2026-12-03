# LAST IMPACT — Core Gameplay and Live Content Design
Version: 1.0
Status: DESIGN BASELINE — tunable values intentionally left for playtest.
Governing documents: docs/MASTER_GAME_DESIGN.md and docs/FRONTIER_WORLD_DESIGN.md

## 1. Mode strategy

Build one high-quality core Battle Royale mode before fragmenting the player base across many playlists.

Launch-mode candidates:
- Solo: independent survival and self-recovery rules.
- Squad: coordinated team play, shared information, revive rules, and squad objectives.

Duo may be added after the core matchmaking population and server capacity are proven. Limited-time modes must reuse the core match systems.

Do not lock final lobby size, player count, match duration, zone cadence, or bot percentage without performance, server-capacity, and playtest evidence.

## 2. Match state machine

Required states:
1. INITIALIZING — validate server, map, match seed, mode, and player roster.
2. LOBBY — players connect, select operator/cosmetics, and wait for match start.
3. DEPLOYMENT — show map orientation and deployment path; accept player landing/deployment input.
4. ACTIVE — loot, combat, rotation, optional objectives, and zone progression.
5. FINAL_PHASE — smaller playable space, stronger information pressure, no new unrelated systems.
6. RESULTS — authoritative placement, eliminations, assists, survival, XP, mission progress.
7. CLEANUP — persist results exactly once and release match resources.

All transitions must be server-authoritative and logged. Disconnect/reconnect must not duplicate inventory, XP, rewards, or match placement.

## 3. Deployment and landing

Deployment should give players meaningful route choice without allowing spawn selection to guarantee top-tier loot. The deployment path must cross multiple sectors and change between matches.

Landing quality is affected by:
- Chosen destination.
- Distance from competing squads.
- Local terrain and roof geometry.
- Available entrances and exits.
- Early loot density.
- Vehicle access.

Landing animations and parachute cosmetics must not change fall speed, steering, hitbox, or combat advantage.

## 4. Loot and inventory

Use a data-driven loot table with these categories:
- Primary weapon.
- Secondary weapon.
- Ammunition.
- Armor and healing.
- Grenades / tactical equipment.
- Weapon attachments.
- Utility items.
- Temporary objective items.

Inventory principles:
- Clear capacity rules.
- Fast pickup and swap interaction.
- Contextual loot presentation.
- Consistent item rarity language.
- No paid item may enter competitive loot with stronger stats.
- Server validates all pickups, drops, swaps, ammo, and equipment state.

Loot distribution should be tuned by POI risk tier and match phase. Avoid guaranteed full loadouts at spawn and avoid long stretches with no viable weapon.

## 5. Combat model

Combat feedback must be immediate and readable:
- Hit confirmation.
- Armor impact feedback.
- Elimination confirmation.
- Reload and empty-magazine feedback.
- Directional damage indicators with controlled persistence.
- Clear projectile/tracer and muzzle effects.
- Distinct weapon audio without masking critical footsteps.

Weapon balance dimensions:
- Time-to-kill by armor tier.
- Effective range.
- Recoil controllability on touch.
- Mobility while aiming.
- Reload downtime.
- Magazine economy.
- Attachment opportunity cost.

Balance through telemetry and controlled playtests. Avoid finalizing exact damage and cadence from reference games.

## 6. Armor, healing, and recovery

Armor should create a readable survivability layer without producing excessive time-to-kill. Healing and armor repair must create a vulnerability window. Items should be understandable from icon, silhouette, color, and short text.

Squad revive/recovery rules must be consistent and server-authoritative. If a respawn/redeployment mechanic is introduced, it must have clear eligibility, limited opportunities, counterplay, and match-phase restrictions.

## 7. Operator roles and ability design

Initial roster direction:
- RAZE / Assault: direct combat utility, no unconditional damage multiplier.
- PHANTOM / Recon: information gathering with counterplay and visible/audio tells.
- TITAN / Defense: temporary protection or area denial with clear destruction/counter options.
- SERAPH / Support: squad sustain or recovery utility, not unlimited healing.
- SPECTRE / Infiltration: route or information disruption, not permanent invisibility.

Each operator receives one signature tactical ability and, if justified, one passive. Avoid stacking multiple high-impact powers. Abilities must not replace gun skill or make a role mandatory.

For each ability author:
- Gameplay intent.
- Trigger and target rules.
- Cooldown/resource.
- Duration and range.
- Counterplay.
- Audio/visual telegraph.
- Network authority.
- Accessibility settings.
- Abuse cases.
- Performance budget.

RAZE is the first integration benchmark. Its final ability is not locked until the complete roster and combat pacing can be evaluated.

## 8. Dynamic world objectives

Objectives are optional high-risk decisions, not mandatory chores. Candidate examples:
- Secure a relay terminal to reveal a limited local route signal.
- Activate a logistics cache with a visible and audible signal.
- Disable a hostile sensor array to create a temporary safer rotation.
- Enter a bunker for high-value loot with restricted exits.
- Contest a supply recovery site that attracts nearby squads.

Objective rules:
- Spawn eligibility depends on map seed and match phase.
- Reward value must match exposure and time cost.
- Objectives cannot create permanent wallhacks or guaranteed top-tier equipment.
- Completion is server-validated.
- UI must show objective state and risk.
- Every event has a timeout and failure state.

## 9. Safe zone and match pacing

Safe-zone system:
- Select a valid initial play area.
- Provide clear warning and travel time.
- Shrink through data-driven phases.
- Apply escalating outside-zone pressure.
- Avoid end zones with inaccessible terrain or unavoidable structural advantage.
- Log every seed and final-zone outcome for analysis.

Pacing should alternate between:
- Preparation / looting.
- Rotation / information gathering.
- Engagement.
- Recovery / repositioning.
- Final confrontation.

Do not make every phase a continuous damage race. Zone pressure should create decisions rather than force constant sprinting across open ground.

## 10. Vehicles

Vehicle categories should have distinct roles rather than only different skins:
- Light motorcycle: fast, exposed, solo/duo rotation.
- Tactical ground vehicle: squad transport, durable but loud.
- Utility transport: slower, useful for logistics or cover.
- Futuristic hover platform: later-season candidate only after physics and counterplay are validated.

Vehicles must be contestable, audible, vulnerable, and controllable with touch input. Prevent vehicles from dominating final circles through terrain restrictions, handling, and counterplay rather than arbitrary despawn alone.

## 11. Progression

Separate competitive power from long-term identity:
- Account level: general play progression.
- Operator mastery: usage-based cosmetic milestones.
- Weapon mastery: challenge-based cosmetics and profile recognition.
- Ranked rating: skill-based competitive progression.
- Season progression: IMPACT PASS XP and seasonal missions.
- Collection profile: earned cosmetics, badges, titles, and records.

Never grant direct damage, armor, recoil, accuracy, or movement advantages through account level or paid progression.

## 12. IMPACT PASS structure

Recommended season length and pass level count remain subject to production capacity and retention testing. The pass should have:
- Free reward track.
- Premium cosmetic reward track.
- Clearly marked level milestones.
- Daily/weekly/seasonal mission XP.
- Preview of every reward.
- Earned/claimed state.
- Season end date and rollover behavior.
- Purchase confirmation and entitlement verification.
- Historical season record.

Avoid mission designs that force players to abandon the match objective, grief teammates, or use a single weapon/class exclusively. Include multiple paths to complete core progression goals.

## 13. Seasonal event framework

Event template:
- Narrative hook.
- Visual treatment.
- Eligible modes and POIs.
- Event start/end and schedule.
- Gameplay rule or objective.
- Progress tracking.
- Free reward.
- Optional cosmetic reward.
- Server validation.
- Analytics and rollback switch.

Season content cadence:
- Season reveal and patch notes.
- Launch event and pass.
- Mid-season challenge or map incident.
- Community milestone.
- Season finale and transition.

A season should not require a new map every time. Use controlled POI dressing, temporary objectives, lighting/weather variants where technically safe, and new mission content.

## 14. Ranked and competitive rules

Ranked should be introduced only after matchmaking, server authority, combat telemetry, and disconnect handling are stable.

Ranked score may consider placement and combat contribution, but avoid rewarding reckless kill farming over survival or punishing support roles unfairly. Publish the score model and season reset rules. Detect suspicious behavior server-side.

## 15. Anti-exploit and economy safeguards

- Server validates damage, inventory, cooldowns, movement envelopes, rewards, and purchases.
- Idempotency keys prevent duplicate claims.
- Transaction log records currency changes.
- Event completion cannot be client-forged.
- Cosmetics do not modify hitboxes or gameplay stats.
- Rate limits protect matchmaking and reward endpoints.
- Suspicious activity is logged for review.

## 16. Analytics and balancing

Capture privacy-conscious gameplay telemetry:
- Match duration and placement.
- POI landing and departure frequency.
- Loot acquisition and weapon usage.
- Damage, eliminations, assists, and survival.
- Operator/ability pick and success rates.
- Vehicle usage.
- Safe-zone paths and final-zone frequency.
- Mission completion and pass progression.
- Disconnects, latency, and crash rates.

Use cohort and mode segmentation. Avoid changing balance from one unusually strong or weak match. Every balance update needs a versioned rationale and rollback plan.

## 17. Acceptance criteria

The core Battle Royale loop is not considered complete until:
- A match can initialize and finish without manual editor intervention.
- Deployment and landing are functional.
- Loot and inventory are server-validated.
- Weapons, damage, armor, healing, and elimination work end-to-end.
- Safe-zone phases and final phase are reliable across test seeds.
- Results and progression persist exactly once.
- Reconnect and disconnect paths are tested.
- Solo and squad rules are internally consistent.
- Mobile controls are tested on the reference device.
- Performance is measured in full match conditions.

IMPACT PASS and events are not considered complete until reward entitlement, claim validation, schedules, expiry, and rollback have been tested end-to-end.
