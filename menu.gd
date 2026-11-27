extends Control

const ESCENA_JUEGO := "res://Scenes/Races.tscn"
const AJUSTES := "user://ajustes.cfg"
const CREADORES := ["Ambruse Eguavoen", "Daniel Carrasco"]

const TEXTOS := {
	"es": {"jugar": "Jugar", "idiomas": "Idiomas", "opciones": "Más opciones",
		"idioma": "Elige idioma", "creado": "Juego creado por", "volver": "Volver"},
	"ca": {"jugar": "Jugar", "idiomas": "Idiomes", "opciones": "Més opcions",
		"idioma": "Tria idioma", "creado": "Joc creat per", "volver": "Tornar"},
	"en": {"jugar": "Play", "idiomas": "Languages", "opciones": "More options",
		"idioma": "Choose language", "creado": "Game created by", "volver": "Back"},
}

var idioma := "es"

@onready var menu_principal: VBoxContainer = $CenterContainer/VBoxContainer
@onready var boton_jugar: Button = $CenterContainer/VBoxContainer/Jugar
@onready var boton_idiomas: Button = $CenterContainer/VBoxContainer/Idiomas
@onready var boton_opciones: Button = $CenterContainer/VBoxContainer/Opciones

var panel_idiomas: VBoxContainer
var panel_creditos: VBoxContainer
var etiqueta_idioma: Label
var etiqueta_creado: Label
var volver_idiomas: Button
var volver_creditos: Button


func _ready() -> void:
	_cargar_idioma()
	_crear_panel_idiomas()
	_crear_panel_creditos()

	boton_jugar.pressed.connect(_on_jugar_pressed)
	boton_idiomas.pressed.connect(func() -> void: _mostrar(panel_idiomas))
	boton_opciones.pressed.connect(func() -> void: _mostrar(panel_creditos))

	_actualizar_textos()
	_mostrar(menu_principal)


func _on_jugar_pressed() -> void:
	get_tree().change_scene_to_file(ESCENA_JUEGO)


# --- Paneles -----------------------------------------------------------

func _crear_panel_idiomas() -> void:
	panel_idiomas = VBoxContainer.new()
	panel_idiomas.add_theme_constant_override("separation", 16)
	$CenterContainer.add_child(panel_idiomas)

	etiqueta_idioma = _nueva_etiqueta(40)
	panel_idiomas.add_child(etiqueta_idioma)

	for par in [["es", "Español"], ["ca", "Català"], ["en", "English"]]:
		var b := _nuevo_boton(par[1])
		b.pressed.connect(_elegir_idioma.bind(par[0]))
		panel_idiomas.add_child(b)

	volver_idiomas = _nuevo_boton("")
	volver_idiomas.pressed.connect(func() -> void: _mostrar(menu_principal))
	panel_idiomas.add_child(volver_idiomas)


func _crear_panel_creditos() -> void:
	panel_creditos = VBoxContainer.new()
	panel_creditos.add_theme_constant_override("separation", 16)
	$CenterContainer.add_child(panel_creditos)

	etiqueta_creado = _nueva_etiqueta(32)
	panel_creditos.add_child(etiqueta_creado)

	for nombre in CREADORES:
		var l := _nueva_etiqueta(44)
		l.text = nombre
		panel_creditos.add_child(l)

	volver_creditos = _nuevo_boton("")
	volver_creditos.pressed.connect(func() -> void: _mostrar(menu_principal))
	panel_creditos.add_child(volver_creditos)


func _mostrar(panel: Control) -> void:
	for p in [menu_principal, panel_idiomas, panel_creditos]:
		p.visible = (p == panel)


# --- Idioma ------------------------------------------------------------

func _elegir_idioma(codigo: String) -> void:
	idioma = codigo
	_guardar_idioma()
	_actualizar_textos()


func _actualizar_textos() -> void:
	var t: Dictionary = TEXTOS[idioma]
	boton_jugar.text = t["jugar"]
	boton_idiomas.text = t["idiomas"]
	boton_opciones.text = t["opciones"]
	etiqueta_idioma.text = t["idioma"]
	etiqueta_creado.text = t["creado"]
	volver_idiomas.text = t["volver"]
	volver_creditos.text = t["volver"]


func _guardar_idioma() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ajustes", "idioma", idioma)
	cfg.save(AJUSTES)


func _cargar_idioma() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(AJUSTES) == OK:
		idioma = cfg.get_value("ajustes", "idioma", "es")


# --- Ayudas para crear nodos --------------------------------------------

func _nuevo_boton(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(380, 58)
	b.add_theme_font_size_override("font_size", 24)
	return b


func _nueva_etiqueta(tamano: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamano)
	return l
