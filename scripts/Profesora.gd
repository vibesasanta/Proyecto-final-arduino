#script estados profesora/cambio sprites
extends Sprite2D

enum Estado { IDLE, AVISO, PELIGRO }

@export var idle_min: float = 1.0
@export var idle_max: float = 10.0
@export var duracion_aviso: float = 1.0
@export var peligro_min: float = 1.0
@export var peligro_max: float = 3.0
@export var inclinacion_max_peligro: float = 5.0
@export_file("*.tscn") var escena_menu: String = "res://escenas/MenuPrincipal.tscn"

@export var sprite_idle: Texture2D
@export var sprite_aviso: Texture2D
@export var sprite_peligro: Texture2D

@onready var icono_alerta: Sprite2D = $aviso

var estado_actual: Estado = Estado.IDLE
var tiempo_restante: float = 0.0
var cambiando_escena: bool = false

func _ready() -> void:
	_cambiar_estado(Estado.IDLE)

func _process(delta: float) -> void:
	if cambiando_escena:
		return

	if estado_actual == Estado.PELIGRO and Arduino.roll > inclinacion_max_peligro:
		cambiando_escena = true
		Arduino.terminar_partida(false)
		return

	tiempo_restante -= delta
	if tiempo_restante <= 0.0:
		match estado_actual:
			Estado.IDLE:
				_cambiar_estado(Estado.AVISO)
			Estado.AVISO:
				_cambiar_estado(Estado.PELIGRO)
			Estado.PELIGRO:
				_cambiar_estado(Estado.IDLE)

func _cambiar_estado(nuevo_estado: Estado) -> void:
	estado_actual = nuevo_estado
	
	match estado_actual:
		Estado.IDLE:
			tiempo_restante = randf_range(idle_min, idle_max)
			if sprite_idle:
				texture = sprite_idle
			icono_alerta.visible = false
			print("Profesora: IDLE (", snapped(tiempo_restante, 0.1), " s)")
			
		Estado.AVISO:
			tiempo_restante = duracion_aviso
			if sprite_aviso:
				texture = sprite_aviso
			icono_alerta.visible = true
			print("Profesora: AVISO (", tiempo_restante, " s)")
			
		Estado.PELIGRO:
			tiempo_restante = randf_range(peligro_min, peligro_max)
			if sprite_peligro:
				texture = sprite_peligro
			icono_alerta.visible = false
			print("Profesora: PELIGRO (", snapped(tiempo_restante, 0.1), " s)")
