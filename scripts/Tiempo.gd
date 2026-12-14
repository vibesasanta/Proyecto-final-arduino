#script temporizador/ganar/perder
extends Node2D

signal tiempo_agotado

@export var tiempo_total: float = 10.0
var tiempo_restante: float = 0.0
var ancho_inicial: float = 0.0
var activo: bool = true

@onready var relleno: ColorRect = $Outline/Fondo/Relleno

func _ready() -> void:
	ancho_inicial = relleno.size.x
	reiniciar_tiempo()

func _process(delta: float) -> void:
	if not activo:
		return

	tiempo_restante -= delta

	if tiempo_restante <= 0.0:
		tiempo_restante = 0.0
		relleno.size.x = 0.0
		activo = false
		tiempo_agotado.emit()
		_al_terminar_tiempo()
		return

	var segundos_enteros = ceil(tiempo_restante)
	var proporcion = segundos_enteros / tiempo_total
	relleno.size.x = ancho_inicial * proporcion

func reiniciar_tiempo(nuevo_tiempo: float = -1.0) -> void:
	if nuevo_tiempo > 0.0:
		tiempo_total = nuevo_tiempo
	tiempo_restante = tiempo_total
	relleno.size.x = ancho_inicial
	activo = true

func _al_terminar_tiempo() -> void:
	var puntos_conseguidos: int = $"../Colisiones/objetivo".puntuacion
	var ha_ganado: bool = puntos_conseguidos > 0
	Arduino.terminar_partida(ha_ganado, puntos_conseguidos)
