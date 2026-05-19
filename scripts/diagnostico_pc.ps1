# Obtener fecha y nombre del equipo
$fecha = Get-Date -Format "yyyy-MM-dd-hh"
$nombrePC = $env:COMPUTERNAME


# Intentar hacer ping al Gateway
$gateway = (Get-NetRoute -DestinationPrefix "0.0.0.0/0").NextHop
$ping = Test-Connection -ComputerName $gateway -Count 1 -Quiet
if ($ping) {
    $estado = "Exito"
} else {
    $estado = "Fallo"
}

# Obtener información del sistema
$so = Get-CimInstance Win32_OperatingSystem
$soNombre = $so.Caption
$soVersion = $so.Version
$soBuild = $so.BuildNumber
$ipInfo = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.PrefixOrigin -eq "Dhcp" -or $_.PrefixOrigin -eq "Dhcp" } | Select-Object -First 1
$cpu = Get-CimInstance Win32_Processor
$ram = [math]::Round($so.TotalVisibleMemorySize / 1024 / 1024, 2) # en GB
$disco = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$discoTotal = [math]::Round($disco.Size / 1GB, 2)
$discoLibre = [math]::Round($disco.FreeSpace / 1GB, 2)
$serial = (Get-CimInstance Win32_BIOS).SerialNumber

# Ruta fija para guardar el archivo TOML
$ruta = "C:\PCInfo"
if (-not (Test-Path $ruta)) {
    New-Item -ItemType Directory -Path $ruta | Out-Null
}
$archivo = Join-Path $ruta "$fecha-$nombrePC-$estado-$serial.toml"


# Crear contenido TOML
$contenido = @"
[info_general]
fecha = "$fecha"
nombre_pc = "$nombrePC"
so_nombre = "$soNombre"
so_version = "$soVersion"
so_build = "$soBuild"
cpu = "$($cpu.Name)"
ram_gb = "$ram"
disco_total = "$discoTotal"
disco_libre = "$discoLibre"
estado_ping_gateway = "$estado"
No_de_serie = "$serial"

[sistema_operativo]
nombre = "$soNombre"
version = "$soVersion"

[red]
ip = "$($ipInfo.IPAddress)"
mascara = "$($ipInfo.PrefixLength)"
default_gateway = "$gateway"

[hardware]
cpu = "$($cpu.Name)"
ram_gb = $ram
disco_c_gb = $discoTotal
"@

# Guardar archivo
$contenido | Out-File -FilePath $archivo -Encoding utf8

# Mensaje final de generación
Write-Output "Archivo generado: $archivo"
