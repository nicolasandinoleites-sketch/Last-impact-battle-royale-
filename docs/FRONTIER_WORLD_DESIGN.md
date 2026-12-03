# FRONTIER — Recovered Map Specification and Expansion Plan
Authority: `docs/MASTER_PROMPT.md`, `docs/PRODUCTION_BACKLOG.md`
Source implementation: `scripts/frontier_map.gd`, `frontier_layout.gd`, `frontier_terrain.gd`
Target expanded footprint: 256 × 256 m, 4 × 4 sectors

## 1. Expanded source-of-truth footprint

The recovery branch now targets `Layout.HALF_EXTENT = 128.0`, producing a 256 × 256 m square map. The tactical grid has four columns and four rows, with sector labels A1–D4; each sector is 64 × 64 m and grid cells remain 2 m. The four district identities remain HELIX, NEXUS, FORGE and HARBOR.

The expansion changes world bounds and redistributes outer points of interest; it is not a 4 km map or a stretched texture. The 512 m stage remains conditional on measured Android performance.

## 2. Existing map structure

- Four districts: HELIX, NEXUS, FORGE, HARBOR.
- Four landmark buildings, built with procedural geometry.
- Twelve building centers in expanded mode, redistributed across inner and outer tactical sectors.
- Four corner-sector yards at A1, D1, A4, D4, centered at (±80, ±80) m. They remain in the four outermost sectors while their center lanes and reward spawns stay within the initial 121 m safe radius (center radius ≈113.1 m).
- Eight secondary annex entrances. The 2 m navigation raster explicitly keeps the tested side-door corridor cells walkable after obstacle rasterization; capsule sweeps separately verify physical clearance.
- Four terrain crossings.
- Four arterial avenue corridors.
- Paso Helix terrain connection.
- Navigation and obstacle grid.
- Seeded loot and safe-zone integration.
- Vehicle placement and routes.

Historical labels such as Helix Laboratory, Nexus Tower, Forge Foundry and Harbor Terminal should remain attached to the corresponding district identity as art is upgraded.

## 3. Cover and traversal audit

The current map script lists nine inner cover positions, and the expanded branch adds eight outer cover placements. Historical notes refer to eight cover placements. This discrepancy must be checked in the actual scene and QA captures before changing cover. Keep cover collision, road clearance, entrances and navigation consistent.

Every building must be tested for:
- Entrance/exit clearance.
- Interior traversal and camera clearance.
- Collision and navigation.
- Loot reachability.
- Combat sightlines and cover.
- Safe-zone fairness and route options.
- Mobile draw-call and memory cost.

## 4. Visual improvement strategy

Current landmark and annex architecture is generated procedurally. Upgrade in controlled passes:
1. Establish district material palettes and a consistent PBR trim-sheet workflow.
2. Create modular wall/floor/roof/door/window/stair kits.
3. Replace landmark silhouettes with original GLB assets while preserving collision and route geometry.
4. Add interior props and readable gameplay cover.
5. Add district-specific street furniture, signage, vegetation and lighting.
6. Add LOD/HLOD, MultiMesh and texture compression only after profiling.

Tripo AI/community assets must be checked for licensing, topology, UVs, materials, scale, pivots, collision, LOD and mobile performance before inclusion.

## 5. Expansion gates

The 256 m implementation is now in the recovery branch and must pass the expanded regression suite before it is accepted. The 512 m stage remains conditional on benchmark results. Each expansion requires:
- Sector streaming plan.
- World bounds and playable boundary validation.
- Navigation rebuild and route tests.
- Loot and vehicle spawn redistribution.
- Safe-zone seed distribution tests.
- Endgame quality review.
- Android memory and frame-time measurements.
- Regression tests for the original districts and interiors.

Do not jump directly to kilometer-scale terrain without revising the master prompt/backlog and proving a streaming/performance architecture.

## 6. QA reference

The recovered `docs/frontier-4x4-qa.md` describes tests for 16 sectors, interiors, collision, yard entrances, annex access, 128 loot seeds, deployment, vehicles and lobby entry. It also explicitly states that physical installation and HONOR X5 Plus performance remain pending.

A QA note is not a substitute for rerunning the current branch's tests and checking the generated APK.


## 7. 256 m implementation validation

- World half-extent: 128 m; total footprint: 256 × 256 m.
- Tactical sector size: 64 × 64 m; 16 sectors A1–D4; 2 m navigation cells.
- Eight outer annex buildings and four inner landmarks remain distinct; four corner yards and outer loot sites are redistributed toward the new perimeter.
- Required gates: all route/collision/interior/loot/deployment/vehicle tests, Android ARM64/ARMv7 export, then physical HONOR X5 Plus frame-time and memory profiling. Until those checks complete, 256 m is implemented in source but not certified for device performance.
