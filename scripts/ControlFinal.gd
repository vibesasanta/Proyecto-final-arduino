#control del menú, selección/activar tiempo restante
extends Node2D

@export var angulo_min: float = 0.0
@export var angulo_max: float = 45.0
@export var recorrido_arriba: float = 0.0
@export var recorrido_abajo: float = 200.0
var pos_y_inicial: float = 0.0

@export var tiempo_necesario: float = 5.0
var boton_actual: String = ""
var tiempo_en_boton: float = 0.0
var accion_ejecutada: bool = false

@onready var barra_progreso: Node2D = $Progreso
@onready var relleno_progreso: ColorRect = $Progreso/Outline/Fondo/Relleno

func _ready() -> void:
	pos_y_inicial = position.y
	
	barra_progreso.visible = false
	relleno_progreso.scale.y = 0.0

func _physics_process(delta: float) -> void:
	var angulo_limitado = clamp(Arduino.roll, angulo_min, angulo_max)
	var desplazamiento_y = remap(angulo_limitado, angulo_min, angulo_max, recorrido_arriba, -recorrido_abajo)
	position.y = pos_y_inicial + desplazamiento_y

	if boton_actual != "" and not accion_ejecutada:
		tiempo_en_boton += delta
		
		barra_progreso.visible = true
		relleno_progreso.scale.y = clamp(tiempo_en_boton / tiempo_necesario, 0.0, 1.0)
		if tiempo_en_boton >= tiempo_necesario:
			accion_ejecutada = true
			_ejecutar_accion(boton_actual)
	else:
		barra_progreso.visible = false
		relleno_progreso.scale.y = 0.0

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.name == "Jugar" or area.name == "Menu" or area.name == "Salir":
		boton_actual = area.name
		tiempo_en_boton = 0.0
		accion_ejecutada = false
		barra_progreso.visible = true
		relleno_progreso.scale.y = 0.0

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.name == boton_actual:
		boton_actual = ""
		tiempo_en_boton = 0.0
		accion_ejecutada = false
		barra_progreso.visible = false
		relleno_progreso.scale.y = 0.0

func _ejecutar_accion(nombre_boton: String) -> void:
	barra_progreso.visible = false
	match nombre_boton:
		"Jugar":
			get_tree().change_scene_to_file("res://escenarios/Juego.tscn")
		"Menu":
			get_tree().change_scene_to_file("res://escenarios/MenuPrincipal.tscn")
		"Salir":
			get_tree().quit()
