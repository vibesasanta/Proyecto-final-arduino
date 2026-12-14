#singleton
extends Node

var udp := PacketPeerUDP.new() #receptor
var pid_ps: int = -1

#variables
var roll: float = 0.0 
var conectado: bool = false

func _ready() -> void:
	OS.execute("taskkill", ["/F", "/IM", "powershell.exe"]) #comando de powershell
	await get_tree().create_timer(0.2).timeout
	
	#UDP en local
	var err = udp.bind(4242, "127.0.0.1")
	if err != OK:
		printerr("Error al abrir UDP: ", err)
		return

	var script_ps = "$u = New-Object System.Net.Sockets.UdpClient; try { $p = New-Object System.IO.Ports.SerialPort 'COM5', 115200; $p.DtrEnable = $false; $p.ReadTimeout = 500; $p.Open(); while($p.IsOpen) { try { $l = $p.ReadLine().Trim(); $b = [System.Text.Encoding]::UTF8.GetBytes($l); $null = $u.Send($b, $b.Length, '127.0.0.1', 4242) } catch [System.TimeoutException] {} } } catch { $e = 'ERR_PS: ' + $_.Exception.Message; $b = [System.Text.Encoding]::UTF8.GetBytes($e); $null = $u.Send($b, $b.Length, '127.0.0.1', 4242) }"
	
	#ventana oculta que tiene el bucle infinito
	pid_ps = OS.create_process("powershell.exe", ["-NoProfile", "-WindowStyle", "Hidden", "-Command", script_ps])
	print("Gestor Arduino iniciado en COM5 (PID: ", pid_ps, ")")

func _process(_delta: float) -> void:
	#vacia todo lo del fotograma anterior
	while udp.get_available_packet_count() > 0:
		var linea = udp.get_packet().get_string_from_utf8().strip_edges()
		#si es un error...
		if linea.begins_with("ERR_PS:"):
			printerr(linea)
			conectado = false
		#si es valido...
		elif linea.is_valid_float():
			roll = float(linea)
			conectado = true

#cuando se cierra el juego, se cierra el UDP local
func _exit_tree() -> void:
	udp.close()
	if pid_ps != -1:
		OS.kill(pid_ps)

#variables
var partida_ganada: bool = false
var puntos_finales: int = 0

func terminar_partida(ganada: bool, puntos: int = 0) -> void:
	partida_ganada = ganada
	puntos_finales = puntos
	get_tree().change_scene_to_file("res://escenarios/Final.tscn")
