# FRONTIER — World Layout and Level Design Specification
Version: 1.0
Status: DESIGN BASELINE — coordinates are proposed anchors, not implemented terrain.
Governing document: docs/MASTER_GAME_DESIGN.md
World dimensions: 6,000 m × 6,000 m
Coordinate convention: X increases east; Z increases south; world bounds X/Z = -3,000 m to +3,000 m.
Map north is negative Z.

## 1. World identity

FRONTIER is a reclaimed autonomous industrial territory built around a failed energy and logistics network. The world should feel like a functioning place interrupted by a military-technological crisis, not a collection of disconnected multiplayer arenas.

Visual language:
- Near-future military infrastructure, not space fantasy.
- Weathered concrete, dark coated steel, ceramic armor panels, composite glass, faded industrial markings.
- Controlled accent colors: amber/orange for industrial warnings and navigation; cyan/teal for research and network systems; restrained red for danger.
- Environmental storytelling through cargo, maintenance equipment, barricades, power conduits, abandoned transport, signage, and damaged infrastructure.
- Strong readable silhouettes at distance. Avoid excessive emissive surfaces, visual noise, and indistinguishable grey buildings.

The world must support a readable gameplay rhythm: exposed travel lanes, intermediate cover, dense close-combat POIs, vertical landmarks, quieter recovery routes, and high-risk reward locations.

## 2. Macro layout

The map is divided into nine 2 km × 2 km planning cells. Cell boundaries are planning guides only; roads, terrain, rivers, and POI footprints should cross cell boundaries naturally.

| Cell | Approximate bounds (X, Z) | Identity | Combat purpose |
|---|---|---|---|
| NW | -3000..-1000, -3000..-1000 | North Ridge / relay country | Long rotations, ridgelines, scattered compounds |
| N | -1000..1000, -3000..-1000 | Helix Research District | Medium/close combat, labs, elevated links |
| NE | 1000..3000, -3000..-1000 | Aegis Military Annex | High-risk compound, hangars, controlled entries |
| W | -3000..-1000, -1000..1000 | Residential outskirts | Mixed close/medium combat, alleys and courtyards |
| C | -1000..1000, -1000..1000 | Nexus Central | Primary dense urban landmark and major rotation hub |
| E | 1000..3000, -1000..1000 | Forge Industrial Belt | Warehouses, foundry, machinery, vehicle lanes |
| SW | -3000..-1000, 1000..3000 | Greenline / service settlements | Concealed routes, low-density buildings, terrain play |
| S | -1000..1000, 1000..3000 | Transit and logistics corridor | Roads, stations, depots, medium-range engagements |
| SE | 1000..3000, 1000..3000 | Harbor and coastal logistics | Containers, cranes, port terminal, water-edge risk |

## 3. Landmark anchors (proposed)

Coordinates are approximate design anchors in meters. They must be adjusted to actual terrain, the recovered Frontier Central 1.2 content, and fair traversal distances before placement.

| Landmark | Anchor (X, Z) | Radius target | Design role |
|---|---:|---:|---|
| Helix Laboratory | (-350, -1,750) | 250 m | Multi-level research POI, internal loops |
| Nexus Tower | (0, -150) | 220 m | Central skyline landmark, connected podium |
| Paso Helix | (-150, -900) to (150, -450) | 80 m corridor | Elevated/ground connection between Helix and Nexus |
| Forge Foundry | (1,650, 250) | 260 m | Industrial close/medium combat, large hall |
| Harbor Terminal | (1,900, 2,050) | 280 m | Port landmark, container routes and terminal interior |
| Aegis Annex | (1,850, -1,800) | 300 m | Military high-risk compound |
| North Relay | (-2,050, -2,050) | 180 m | Ridge-top communications and long sightlines |
| Greenline Settlement | (-2,000, 2,050) | 220 m | Lower-risk residential/service POI |
| Transit Exchange | (0, 1,900) | 210 m | Rail/road junction, rotation connector |
| West Residential | (-2,000, -150) | 240 m | Dense but low-rise urban block |

The four established landmark names — Helix Laboratory, Nexus Tower, Forge Foundry, and Harbor Terminal — must be preserved if the prior map work is recovered. Paso Helix remains the route identity connecting Helix and Nexus.

## 4. Traversal network

Create a hierarchy rather than a uniform road grid:
- Primary arterial: connects Nexus, Forge, Transit Exchange, and Harbor.
- Northern service route: links Helix to Aegis and the north ridge.
- West perimeter route: connects residential outskirts to Greenline.
- Secondary streets: provide alternate approaches into every major POI.
- Footpaths: connect cover, terrain folds, drainage, and low-profile approaches.
- Service tunnels/underpasses: limited, readable shortcuts with deliberate risk.

Do not make every route equally safe. A fast road should expose players to sightlines; a concealed footpath should take longer; a vertical shortcut should create a predictable vulnerability window.

Road width targets are provisional:
- Primary vehicle lanes: 12–18 m total usable width.
- Secondary streets: 7–11 m.
- Service alleys: 3–6 m.
- Footpaths: 1.5–4 m.

Road widths must be validated against vehicle handling, cover spacing, and mobile visibility.

## 5. POI composition standards

Each major POI should contain:
- One strong landmark visible from its approach.
- 3–6 secondary sub-areas with distinct gameplay functions.
- At least two approaches and two exits where terrain permits.
- A deliberate mix of interior and exterior combat.
- Multiple elevations without allowing uncounterable rooftop dominance.
- A clear loot-risk profile.
- A vehicle access rule.
- A named route to the next POI.

Small settlements should have 3–8 meaningful buildings, not dozens of empty shells. Major POIs should use authored landmark buildings plus modular supporting structures. The actual building count is determined after the recovered map is audited; do not force counts to match a spreadsheet if it harms gameplay.

## 6. Building archetypes and interior patterns

1. Research block: reception, central lab floor, service corridor, controlled upper level, maintenance exit.
2. Urban mid-rise: ground-floor public space, stairwell, two or three usable levels, roof access only where balanced.
3. Foundry hall: large central production volume, side service rooms, catwalks, machine cover, multiple loading doors.
4. Military hangar: wide vehicle bay, side offices, upper maintenance gantry, multiple external doors.
5. Port terminal: public concourse, cargo inspection, offices, service stair, loading access.
6. Residential block: compact rooms, stair core, balcony/courtyard, readable entry/exit.
7. Utility bunker: narrow but navigable loops, strong audio cues, limited exits and high-risk reward.

Every interior must be tested for player traversal, camera clearance, line-of-sight, collision, loot reachability, and escape options.

## 7. Verticality and sightline rules

- Each POI must define its dominant high ground and at least one counter-route.
- Avoid continuous sightlines spanning multiple POIs.
- Use terrain ridges, industrial stacks, buildings, tree belts, and designed hard cover to shape engagement distances.
- Rooftops must not become safe, low-risk firing platforms with no counterplay.
- Interior windows and balconies should expose the player when used.
- Stairs and ladders must not create collision traps or one-way dead ends unless deliberately authored as a risk/reward route.

## 8. Environmental art and biome transitions

The map should transition gradually:
- Northern ridge: exposed rock, relay structures, sparse scrub, wind-scoured concrete.
- Research district: clean composite panels, glass, cable trays, controlled cyan status lighting.
- Military annex: reinforced concrete, blast walls, painted identifiers, vehicle aprons.
- Residential west: weathered plaster, metal shutters, service cables, signage, small gardens.
- Central Nexus: taller silhouettes, transit infrastructure, elevated walkways, dense street furniture.
- Forge east: soot-stained concrete, steel, pipework, cranes, heat discoloration.
- Greenline southwest: vegetation reclaiming service roads, drainage, small workshops.
- Transit south: rails, depots, road interchanges, maintenance yards.
- Harbor southeast: salt/weather damage, containers, gantries, terminal glazing, seawall.

Avoid repeating the same prop clusters or texture tiling visibly. Use a controlled material library and decals for authored variation.

## 9. Loot and risk tiers

Use three broad risk tiers, tuned with telemetry:
- Tier A / low: smaller settlements and service routes; lower loot density, safer entry and more travel.
- Tier B / medium: secondary POIs and mixed-use compounds; reliable basic equipment and moderate contest.
- Tier C / high: major landmarks and restricted facilities; stronger loot opportunity, higher contest and exposure.

No single POI should dominate every match. Loot should support viable loadouts without forcing all squads into one location. Spawn tables must be seeded and data-driven.

## 10. Safe-zone and endgame design

Safe-zone sampling must be tested across many deterministic seeds. Endgame areas should include a mix of:
- Dense urban blocks.
- Industrial yards with cover.
- Natural terrain with folds and vegetation.
- Open transit/road spaces with limited hard cover.

Reject end zones that are inaccessible, excessively exposed, dominated by a single roof, or structurally unfair. Water, cliffs, map edge, and locked interiors must not create unavoidable deaths or inaccessible safe zones.

## 11. Streaming and mobile world partition

Partition the world into streaming cells aligned to terrain and POI complexity, not rigid equal squares alone. Keep the active combat cell plus adjacent transition cells loaded. Use LODs, impostors where suitable, occlusion/frustum culling, texture atlases, instancing, and collision simplification.

Do not decide final cell size before profiling. Measure load spikes, memory, draw calls, visibility, and pop-in on the HONOR X5 Plus. Preserve landmark readability at distance with simplified silhouettes.

## 12. Map validation checklist

A POI is not accepted until:
- Entry and exit paths work.
- Collision and navigation are valid.
- Interior traversal is complete.
- Camera does not clip through critical spaces.
- Cover supports fair engagements.
- Loot is reachable and balanced.
- Vehicle access is intentional.
- At least two squad routes are tested where applicable.
- Sightlines are reviewed at player height and rooftop height.
- Performance is profiled on representative Android hardware.
- Safe-zone samples include the POI fairly.
- Screenshots/video and test notes are recorded.

## 13. Recovery-first implementation rule

Before creating or moving map geometry:
1. Locate the historical Frontier Central 1.2 project, archive, branch, or workspace.
2. Compare its terrain, POIs, 12 reported traversable buildings, four landmarks, Paso Helix, road/collision/loot/vehicle data, and eight cover placements against this specification.
3. Reuse valid work.
4. Record missing or conflicting pieces.
5. Only then implement additions in a dedicated development branch.

This specification is a proposed world-design baseline, not evidence that any of these coordinates, sectors, POIs, buildings, or systems are already present in the current R03 repository.
