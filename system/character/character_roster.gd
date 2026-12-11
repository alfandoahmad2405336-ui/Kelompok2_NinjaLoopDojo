extends RefCounted
class_name CharacterRoster
## Daftar karakter yang bisa dipilih pemain + pilihan yang sedang aktif.
## Pilihan disimpan di variabel static supaya bertahan saat pindah scene
## (judul -> pilih karakter -> game -> restart).


const ROSTER := [
	{
		"id": "biru",
		"name": "Biru",
		"desc": "Rambut biru,\nkaus abu-abu",
		"sprite": "res://content/character/biru/sprite.png",
		"portrait": "res://content/character/portraits/biru.png",
	},
	{
		"id": "jaket",
		"name": "Jaket",
		"desc": "Jaket navy,\nbawa buku biru",
		"sprite": "res://content/character/jaket/sprite.png",
		"portrait": "res://content/character/portraits/jaket.png",
	},
	{
		"id": "hijau",
		"name": "Hijau",
		"desc": "Rambut hijau,\nkaus gelap",
		"sprite": "res://content/character/hijau/sprite.png",
		"portrait": "res://content/character/portraits/hijau.png",
	},
]

static var selected_index := 0


static func count() -> int:
	return ROSTER.size()


static func select(index:int) -> void:
	selected_index = clampi(index,0,ROSTER.size()-1)


static func current() -> Dictionary:
	return ROSTER[selected_index]


static func sprite_of(index:int) -> Texture2D:
	return load(ROSTER[index]["sprite"])


static func portrait_of(index:int) -> Texture2D:
	return load(ROSTER[index]["portrait"])


## Pasang tekstur karakter terpilih ke pemain
static func apply_to(player:Character) -> void:
	player.sprite.texture = sprite_of(selected_index)
