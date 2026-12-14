#script principal de la silla/inclinacion/cambio de sprites/generacion posicion
extends Area2D

@export var angulo_min: float = 0.0
@export var angulo_max: float = 90.0
@export var angulo_objetivo_max: float = 45.0 
@export var angulo_derrota: float = 70.0
@export var recorrido_izquierda: float = 500.0
@export var recorrido_derecha: float = 500.0
var pos_x_inicial: float = 0.0
var pos_x_limites_inicial: float = 0.0

@export var tiempo_necesario: float = 1.0
var tiempo_en_centro: float = 0.0
var accion_ejecutada: bool = false
var juego_terminado: bool = false

var puntuacion: int = 0

@export var multiplicar_giro: float = 1.0
@export var suavizado: float = 15.0
@export var angulo_cambio_sprite: float = 5.0
@export var sprite_recto: Texture2D      #entre 0° y 5°
@export var sprite_inclinado: Texture2D  #cuando pasa de 5°

@onready var limites: Node2D = $"../limites"
@onready var cubo_rojo: Sprite2D = $"../../Dibujos/Personaje/Personaje"
@onready var silueta_rect: Sprite2D = $"../../Dibujos/Personaje/Silueta"
@onready var barra_progreso: Node2D = $"../../Dibujos/Personaje/Progreso"
@onready var relleno_progreso: ColorRect = $"../../Dibujos/Personaje/Progreso/Outline/Fondo/Relleno"
@onready var label_puntos: Label = $"../../puntos"

func _ready() -> void:
	pos_x_inicial = position.x
	pos_x_limites_inicial = limites.position.x
	
	puntuacion = 0
	label_puntos.text = str(puntuacion)
	
	if sprite_recto:
		cubo_rojo.texture = sprite_recto
	
	barra_progreso.visible = false
	relleno_progreso.scale.y = 0.0
	
	_mover_objetivo_aleatorio()

func _physics_process(delta: float) -> void:
	if juego_terminado:
		return

	if Arduino.roll > angulo_derrota:
		_perder_juego()
		return

	var angulo_limitado = clamp(Arduino.roll, angulo_min, angulo_max)
	var desplazamiento_x = remap(angulo_limitado, angulo_min, angulo_max, -recorrido_izquierda, recorrido_derecha)
	position.x = pos_x_inicial + desplazamiento_x

	var angulo_positivo = max(Arduino.roll, 0.0)
	var angulo_objetivo = clamp(angulo_positivo, angulo_min, angulo_objetivo_max) * multiplicar_giro
	cubo_rojo.rotation_degrees = lerp(cubo_rojo.rotation_degrees, angulo_objetivo, suavizado * delta)
	
	_actualizar_sprite_personaje()

	var tocando_mid := false
	var tocando_lateral := false

	for area in get_overlapping_areas():
		if area.name == "mid":
			tocando_mid = true
		elif area.name == "min" or area.name == "max":
			tocando_lateral = true

	if tocando_mid and not tocando_lateral:
		if not accion_ejecutada:
			tiempo_en_centro += delta
			
			barra_progreso.visible = true
			relleno_progreso.scale.y = clamp(tiempo_en_centro / tiempo_necesario, 0.0, 1.0)

			if tiempo_en_centro >= tiempo_necesario:
				accion_ejecutada = true
				_ejecutar_accion_centro()
	else:
		tiempo_en_centro = 0.0
		accion_ejecutada = false
		barra_progreso.visible = false
		relleno_progreso.scale.y = 0.0

func _actualizar_sprite_personaje() -> void:
	if Arduino.roll > angulo_cambio_sprite:
		if sprite_inclinado and cubo_rojo.texture != sprite_inclinado:
			cubo_rojo.texture = sprite_inclinado
	else:
		if sprite_recto and cubo_rojo.texture != sprite_recto:
			cubo_rojo.texture = sprite_recto

func _ejecutar_accion_centro() -> void:
	puntuacion += 1
	label_puntos.text = str(puntuacion)
	print("¡Prueba completada! Puntos: ", puntuacion)
	
	_mover_objetivo_aleatorio()

func _mover_objetivo_aleatorio() -> void:
	var x_en_min_grados = pos_x_inicial + remap(angulo_cambio_sprite, angulo_min, angulo_max, -recorrido_izquierda, recorrido_derecha)
	var x_en_max_grados = pos_x_inicial + remap(angulo_objetivo_max, angulo_min, angulo_max, -recorrido_izquierda, recorrido_derecha)
	
	var desplazamiento_min = x_en_min_grados - pos_x_inicial
	var desplazamiento_max = x_en_max_grados - pos_x_inicial
	
	limites.position.x = pos_x_limites_inicial + randf_range(desplazamiento_min, desplazamiento_max)
	
	_actualizar_silueta()
	
	tiempo_en_centro = 0.0
	accion_ejecutada = false
	barra_progreso.visible = false
	relleno_progreso.scale.y = 0.0

func _actualizar_silueta() -> void:
	var desplazamiento_actual = limites.position.x - pos_x_limites_inicial
	var x_cursor_objetivo = pos_x_inicial + desplazamiento_actual
	
	var x_izquierda = pos_x_inicial - recorrido_izquierda
	var x_derecha = pos_x_inicial + recorrido_derecha
	var angulo_necesario = remap(x_cursor_objetivo, x_izquierda, x_derecha, angulo_min, angulo_max)
	
	silueta_rect.rotation_degrees = max(angulo_necesario, 0.0) * multiplicar_giro

func _perder_juego() -> void:
	if juego_terminado:
		return
	juego_terminado = true
	barra_progreso.visible = false
	Arduino.terminar_partida(false, puntuacion)
