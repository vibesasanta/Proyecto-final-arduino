extends Node

var udp := PacketPeerUDP.new()
var pid_ps: int = -1

var roll: float = 0.0
var conectado: bool = false
var puerto_actual: String = ""

func _ready() -> void:
	OS.execute("taskkill", ["/F", "/IM", "powershell.exe"])
	await get_tree().create_timer(0.2).timeout

	var err = udp.bind(4242, "127.0.0.1")
	if err != OK:
		printerr("Error al abrir UDP: ", err)
		return

	var script_ps = """
$u = New-Object System.Net.Sockets.UdpClient
function Enviar($msg) {
	$b = [System.Text.Encoding]::UTF8.GetBytes($msg)
	$null = $u.Send($b, $b.Length, '127.0.0.1', 4242)
}

while ($true) {
	$puertos = [System.IO.Ports.SerialPort]::GetPortNames()
	Enviar('PUERTOS:' + ($puertos -join ','))
	$encontrado = $false

	foreach ($com in $puertos) {
		$p = $null
		try {
			$p = New-Object System.IO.Ports.SerialPort $com, 115200
			$p.DtrEnable = $false
			$p.ReadTimeout = 500
			$p.Open()

			for ($i = 0; $i -lt 6; $i++) {
				$l = $p.ReadLine().Trim()
				$num = 0.0
				if ([double]::TryParse($l, [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$num) -or $l -match 'Calibrad|Calibrando') {
					$encontrado = $true
					Enviar('CONECTADO:' + $com)
					while ($p.IsOpen) {
						try {
							$dato = $p.ReadLine().Trim()
							Enviar($dato)
						} catch [System.TimeoutException] {}
					}
					break
				}
			}
			if ($p.IsOpen) { $p.Close() }
		} catch {
			if ($p -and $p.IsOpen) { try { $p.Close() } catch {} }
		}
		if ($encontrado) { break }
	}

	if (-not $encontrado) {
		Enviar('BUSCANDO')
		Start-Sleep -Milliseconds 500
	}
}
"""

	# PowerShell -EncodedCommand requiere codificación UTF-16LE en Base64
	var bytes_utf16 = script_ps.to_utf16_buffer()
	var comando_b64 = Marshalls.raw_to_base64(bytes_utf16)

	pid_ps = OS.create_process("powershell.exe", ["-NoProfile", "-WindowStyle", "Hidden", "-EncodedCommand", comando_b64])
	print("Buscando Arduino automáticamente (PID: ", pid_ps, ")...")

func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var linea = udp.get_packet().get_string_from_utf8().strip_edges()
		if linea.begins_with("PUERTOS:"):
			if not conectado:
				print("Puertos COM detectados en Windows: ", linea.substr(8))
		elif linea.begins_with("CONECTADO:"):
			puerto_actual = linea.substr(10)
			conectado = true
			print("Arduino detectado y conectado en ", puerto_actual)
		elif linea == "BUSCANDO":
			if conectado:
				print("Arduino desconectado. Buscando puerto COM...")
			conectado = false
			puerto_actual = ""
		elif linea.begins_with("ERR_PS:"):
			printerr(linea)
			conectado = false
		elif linea.is_valid_float():
			roll = float(linea)
			conectado = true

func _exit_tree() -> void:
	udp.close()
	if pid_ps != -1:
		OS.kill(pid_ps)

# --- ESTADO DE FIN DE PARTIDA ---
var partida_ganada: bool = false
var puntos_finales: int = 0

func terminar_partida(ganada: bool, puntos: int = 0) -> void:
	partida_ganada = ganada and puntos > 0
	puntos_finales = puntos
	get_tree().change_scene_to_file("res://escenarios/Final.tscn")
