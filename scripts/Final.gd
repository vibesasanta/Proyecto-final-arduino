#script decisivo final de juego
extends Node2D

@onready var label_titulo: Label = $Titulo/Titulo
@onready var label_puntuacion_texto: Label = $Titulo/Puntuación
@onready var label_puntos_numero: Label = $Titulo/Puntos

func _ready() -> void:
	if Arduino.partida_ganada:
		label_titulo.text = "Has Ganado"
		label_puntuacion_texto.visible = true
		label_puntos_numero.visible = true
		label_puntos_numero.text = str(Arduino.puntos_finales)
	else:
		label_titulo.text = "Has Perdido"
		label_puntuacion_texto.visible = false
		label_puntos_numero.visible = false
