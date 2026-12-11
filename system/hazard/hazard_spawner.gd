extends RefCounted
class_name HazardSpawner
## Menaburkan rintangan di sekitar posisi awal pemain. Hanya memakai petak lantai
## yang benar-benar terbuka (tanpa tembok/rumput/peti di sekitarnya), jadi tidak
## ada rintangan yang menempel di tembok atau menutup jalan sempit.


const FLOOR_LAYER := 3
const WALL_LAYERS := [0,1]
const FLOOR_SOURCE := 1
## Radius pencarian dan jarak aman dari titik mulai pemain (satuan petak)
const SEARCH_RADIUS := 24
const SAFE_RADIUS := 5
const SPIKE_COUNT := 12
const SHURIKEN_COUNT := 5
const SPIKE_SPACING := 4
const SHURIKEN_SPACING := 6
const PATROL_MIN := 3
const PATROL_MAX := 6


static func populate(tilemap:TileMap,player_global_pos:Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var center:Vector2i = tilemap.local_to_map(tilemap.to_local(player_global_pos))

	var open_cells:Array[Vector2i] = []
	for x in range(center.x-SEARCH_RADIUS,center.x+SEARCH_RADIUS+1):
		for y in range(center.y-SEARCH_RADIUS,center.y+SEARCH_RADIUS+1):
			var cell := Vector2i(x,y)
			if chebyshev(cell,center) < SAFE_RADIUS:
				continue
			if is_open(tilemap,cell):
				open_cells.append(cell)
	shuffle(open_cells,rng)

	var used:Array[Vector2i] = []
	var spikes := 0
	for cell in open_cells:
		if spikes >= SPIKE_COUNT:
			break
		if !is_far_from_all(cell,used,SPIKE_SPACING):
			continue
		used.append(cell)
		var trap := SpikeTrap.new()
		trap.position = tilemap.map_to_local(cell)
		tilemap.add_child(trap)
		spikes += 1

	var patrols := 0
	for cell in open_cells:
		if patrols >= SHURIKEN_COUNT:
			break
		if !is_far_from_all(cell,used,SHURIKEN_SPACING):
			continue
		var axis := Vector2i.RIGHT if rng.randf() < 0.5 else Vector2i.DOWN
		var length := open_run_length(tilemap,cell,axis)
		if length < PATROL_MIN:
			continue
		var end_cell := cell + axis*(length-1)
		used.append(cell)
		used.append(end_cell)
		var shuriken := PatrolShuriken.new()
		tilemap.add_child(shuriken)
		shuriken.start_patrol(tilemap.map_to_local(cell),tilemap.map_to_local(end_cell))
		patrols += 1


## Petak bisa dilewati: ada lantai biasa dan tidak ada tembok/objek di atasnya
static func is_walkable(tilemap:TileMap,cell:Vector2i) -> bool:
	if tilemap.get_cell_source_id(FLOOR_LAYER,cell) != FLOOR_SOURCE:
		return false
	for layer in WALL_LAYERS:
		if tilemap.get_cell_source_id(layer,cell) != -1:
			return false
	return true


## Petak terbuka: petak itu dan 8 tetangganya semuanya bisa dilewati
static func is_open(tilemap:TileMap,cell:Vector2i) -> bool:
	for dx in range(-1,2):
		for dy in range(-1,2):
			if !is_walkable(tilemap,cell+Vector2i(dx,dy)):
				return false
	return true


static func open_run_length(tilemap:TileMap,start:Vector2i,axis:Vector2i) -> int:
	var length := 0
	while length < PATROL_MAX and is_open(tilemap,start+axis*length):
		length += 1
	return length


static func is_far_from_all(cell:Vector2i,others:Array[Vector2i],min_dist:int) -> bool:
	for other in others:
		if chebyshev(cell,other) < min_dist:
			return false
	return true


static func chebyshev(a:Vector2i,b:Vector2i) -> int:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))


static func shuffle(list:Array[Vector2i],rng:RandomNumberGenerator) -> void:
	for i in range(list.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var tmp := list[i]
		list[i] = list[j]
		list[j] = tmp
