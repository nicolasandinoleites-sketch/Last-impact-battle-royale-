extends RefCounted

const HALF_EXTENT := 128.0
const GRID_SIZE := 4
const TILE_SIZE := HALF_EXTENT*2.0/GRID_SIZE
const AVENUE := TILE_SIZE
const AVENUE_WIDTH := 7.0
const START_RADIUS := HALF_EXTENT-7.0
const FLIGHT_EDGE := HALF_EXTENT-6.0

static func grid_sector(point: Vector3) -> Vector2i:
	return Vector2i(
		clampi(floori((point.x+HALF_EXTENT)/TILE_SIZE),0,GRID_SIZE-1),
		clampi(floori((point.z+HALF_EXTENT)/TILE_SIZE),0,GRID_SIZE-1)
	)

static func sector_label(point: Vector3) -> String:
	var sector := grid_sector(point)
	return "%s%d" % ["ABCD"[sector.x],sector.y+1]

# Render batches use 2×2 tactical cells (128 m chunks) to balance culling
# against draw-call growth on entry-level Android GPUs.
static func batch_chunk_label(point: Vector3) -> String:
 var sector := grid_sector(point)
 var chunk_x := floori(float(sector.x)/2.0)
 var chunk_y := floori(float(sector.y)/2.0)
 return "%s%d" % ["AB"[chunk_x],chunk_y+1]
