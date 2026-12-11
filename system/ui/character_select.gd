extends Control
class_name CharacterSelect
## Layar pilih karakter. Layar virtual 320x180 diperbesar 4x (sama seperti judul).
## Kiri/kanan: pindah pilihan, Enter/Spasi pada kartu: lanjut ke tombol Mulai.


signal start_game_requested
signal quit_to_menu_requested

const CARD_SIZE := Vector2(88,104)
const CARD_GAP := 8.0
const CARD_TOP := 30.0
const ANIM_SPEED := 6.0

@onready var cards_box: HBoxContainer = %Cards
@onready var start_button: Button = %StartButton
@onready var back_button: Button = %BackButton
@onready var fade: ColorRect = %Fade

var cards:Array[Button] = []
var previews:Array[Sprite2D] = []
var name_labels:Array[Label] = []
var frame_time := 0.0
var starting := false


func _ready() -> void:
	for i in CharacterRoster.count():
		build_card(i)
	for button:Button in [start_button,back_button]:
		button.add_theme_stylebox_override("focus",button.get_theme_stylebox("hover"))
	start_button.pressed.connect(start_game)
	back_button.pressed.connect(go_back)
	refresh()
	cards[CharacterRoster.selected_index].grab_focus()


func build_card(index:int) -> void:
	var data:Dictionary = CharacterRoster.ROSTER[index]
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.focus_mode = Control.FOCUS_ALL
	card.add_theme_stylebox_override("focus",card.get_theme_stylebox("hover"))
	cards_box.add_child(card)

	# Potret dari gambar asli
	var portrait := TextureRect.new()
	portrait.texture = CharacterRoster.portrait_of(index)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2(12,6)
	portrait.size = Vector2(64,52)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(portrait)

	# Sprite kecil yang dipakai di game (berjalan saat terpilih)
	var preview := Sprite2D.new()
	preview.texture = CharacterRoster.sprite_of(index)
	preview.hframes = 4
	preview.vframes = 7
	preview.position = Vector2(14,86)
	preview.scale = Vector2(1,1)
	card.add_child(preview)

	var name_label := Label.new()
	name_label.text = data["name"]
	name_label.position = Vector2(0,60)
	name_label.size = Vector2(CARD_SIZE.x,12)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(name_label)
	var desc := Label.new()
	desc.text = data["desc"]
	desc.position = Vector2(26,76)
	desc.size = Vector2(CARD_SIZE.x-28,26)
	desc.add_theme_font_size_override("font_size",8)
	desc.add_theme_color_override("font_color",Color(0.8,0.85,0.8))
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(desc)

	card.focus_entered.connect(select_card.bind(index))
	card.mouse_entered.connect(func(): card.grab_focus())
	card.pressed.connect(func():
		select_card(index)
		start_button.grab_focus())
	cards.append(card)
	previews.append(preview)
	name_labels.append(name_label)


func select_card(index:int) -> void:
	CharacterRoster.select(index)
	refresh()


func refresh() -> void:
	for i in cards.size():
		var chosen := i == CharacterRoster.selected_index
		cards[i].modulate = Color.WHITE if chosen else Color(0.55,0.55,0.6)
		name_labels[i].add_theme_color_override("font_color",Color(1,0.78,0.4) if chosen else Color.WHITE)
		previews[i].frame_coords = Vector2i(0,0)


func _process(delta: float) -> void:
	frame_time += delta*ANIM_SPEED
	var chosen := CharacterRoster.selected_index
	for i in previews.size():
		if i == chosen:
			previews[i].frame_coords = Vector2i(0,int(frame_time)%4)
		else:
			previews[i].frame_coords = Vector2i(0,0)


func start_game() -> void:
	if starting:
		return
	starting = true
	for c:Button in cards:
		c.disabled = true
	start_button.disabled = true
	back_button.disabled = true
	var tween := create_tween()
	tween.tween_property(fade,"color:a",1.0,0.4)
	await tween.finished
	start_game_requested.emit()


func go_back() -> void:
	if starting:
		return
	quit_to_menu_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		go_back()
