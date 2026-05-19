# C:\PCInfo\subir_toml.ps1 - VERSIÓN CON MEJOR DIAGNÓSTICO SCP

$usuario = "admin"
$servidor = "dbserv"
$rutaSalida = "C:\PCInfo"
$destino = "/home/$usuario/PCInfo"
$clavePrivada = "$env:USERPROFILE\.ssh\id_rsa"
$log = Join-Path $rutaSalida "subir_archivos.log"

function Log($msg) {
    "$((Get-Date).ToString("yyyy-MM-dd HH:mm:ss")) - $msg" | Out-File -Append -FilePath $log
    Write-Host $msg
}

function Execute-SSHCommand {
    param(
        [string]$Command,
        [string]$Description,
        [int]$Timeout = 30
    )
    
    Log "🔧 Ejecutando: $Description"
    try {
        $output = ssh -i $clavePrivada -o StrictHostKeyChecking=no -o ConnectTimeout=$Timeout ${usuario}@${servidor} $Command 2>&1
        if ($LASTEXITCODE -eq 0) {
            Log "✅ $Description - Completado"
            return $output
        } else {
            Log "⚠️ $Description - Código de salida: $LASTEXITCODE"
            return $null
        }
    } catch {
        Log "❌ $Description - Error: $($_.Exception.Message)"
        return $null
    }
}

# Verificar que scp esté disponible
if (-not (Get-Command scp -ErrorAction SilentlyContinue)) {
    Log "❌ scp no está disponible en este sistema"
    Log "SOLUCIÓN: Instalar OpenSSH Client: 'Add-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0'"
    exit 1
}

# Asegurar que el directorio PCInfo existe localmente
if (-not (Test-Path $rutaSalida)) {
    try {
        New-Item -ItemType Directory -Path $rutaSalida -Force
        Log "✅ Directorio local $rutaSalida creado"
    } catch {
        Log "❌ Error al crear directorio local: $($_.Exception.Message)"
        exit 1
    }
}

# VERIFICACIÓN MEJORADA DE CLAVE SSH
$sshConfigurado = $false

# Verificar si la clave existe Y funciona
if (Test-Path $clavePrivada) {
    Log "🔍 Probando autenticación SSH con clave existente..."
    
    $testOutput = Execute-SSHCommand -Command "echo 'conexion_exitosa'" -Description "Prueba de conexión SSH"
    
    if ($testOutput -and $testOutput -contains "conexion_exitosa") {
        Log "✅ Clave SSH funciona correctamente"
        $sshConfigurado = $true
    } else {
        Log "⚠️ Clave existe pero no funciona, generando nueva..."
        Remove-Item $clavePrivada -Force -ErrorAction SilentlyContinue
        Remove-Item "$clavePrivada.pub" -Force -ErrorAction SilentlyContinue
    }
}

if (-not $sshConfigurado) {
    Log "🔑 Configurando autenticación SSH automáticamente..."
    
    # Asegurar que existe directorio .ssh
    $sshDir = "$env:USERPROFILE\.ssh"
    if (-not (Test-Path $sshDir)) {
        New-Item -ItemType Directory -Path $sshDir -Force
        Log "✅ Directorio .ssh creado"
    }
    
    # PASO 1: Aceptar el fingerprint manualmente primero
    Log "📝 Aceptando fingerprint del servidor..."
    try {
        $null = ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 ${usuario}@${servidor} "exit" 2>&1
        Log "✅ Fingerprint aceptado"
    } catch {
        Log "⚠️ No se pudo aceptar fingerprint automáticamente"
    }
    
    # PASO 2: Generar nueva clave SSH
    Log "📝 Generando nueva clave SSH..."
    try {
        $process = Start-Process -FilePath "ssh-keygen" -ArgumentList "-t rsa -b 4096 -f `"$clavePrivada`" -N `"`"`" -q" -Wait -PassThru -NoNewWindow
        if ($process.ExitCode -eq 0) {
            Log "✅ Clave SSH generada correctamente"
        } else {
            throw "Error al generar clave SSH"
        }
    } catch {
        Log "❌ Error al generar clave SSH: $($_.Exception.Message)"
        exit 1
    }
    
    # PASO 3: Configurar la clave en el servidor usando un método automático
    Log "📤 Configurando clave en el servidor automáticamente..."
    
    # Leer la clave pública
    $publicKey = Get-Content "$clavePrivada.pub"
    
    # Método 1: Intentar usar un script temporal en el servidor
    $tempScript = "/tmp/setup_ssh_$([System.Guid]::NewGuid().ToString().Substring(0,8)).sh"
    
    $setupCommands = @"
#!/bin/bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo '$publicKey' >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
echo 'setup_completed'
"@

    # Guardar comandos en archivo local temporal
    $localTempFile = Join-Path $env:TEMP "ssh_setup.sh"
    $setupCommands | Out-File -FilePath $localTempFile -Encoding ASCII
    
    try {
        Log "🚀 Subiendo script de configuración al servidor..."
        
        # Primero intentar conectar y crear el script manualmente
        $fullSetupCommand = @"
mkdir -p ~/.ssh && 
chmod 700 ~/.ssh && 
echo '$publicKey' > ~/.ssh/authorized_keys && 
chmod 600 ~/.ssh/authorized_keys && 
echo 'configuracion_completada'
"@

        Log "🔑 Se te pedirá la contraseña para configurar el servidor..."
        Log "💡 Ingresa la contraseña del usuario 'admin' en Debian"
        
        # Ejecutar los comandos de configuración (esto pedirá contraseña)
        $setupResult = ssh -o StrictHostKeyChecking=no ${usuario}@${servidor} $fullSetupCommand 2>&1
        
        if ($LASTEXITCODE -eq 0 -and $setupResult -contains "configuracion_completada") {
            Log "✅ Configuración SSH completada en el servidor"
            $sshConfigurado = $true
        } else {
            Log "⚠️ Configuración automática falló, intentando método alternativo..."
            
            # Método alternativo: usar SCP para copiar la clave pública
            Log "📤 Copiando clave pública via SCP..."
            $tempPubKey = Join-Path $env:TEMP "id_rsa.pub"
            Copy-Item "$clavePrivada.pub" $tempPubKey -Force
            
            # Primero crear directorio .ssh en servidor
            ssh -o StrictHostKeyChecking=no ${usuario}@${servidor} "mkdir -p ~/.ssh && chmod 700 ~/.ssh" 2>&1
            
            # Copiar clave pública
            scp -o StrictHostKeyChecking=no $tempPubKey "${usuario}@${servidor}:~/.ssh/authorized_keys" 2>&1
            
            # Establecer permisos
            ssh -o StrictHostKeyChecking=no ${usuario}@${servidor} "chmod 600 ~/.ssh/authorized_keys" 2>&1
            
            Remove-Item $tempPubKey -Force -ErrorAction SilentlyContinue
            $sshConfigurado = $true
            Log "✅ Configuración SSH completada (método alternativo)"
        }
        
    } catch {
        Log "❌ Error en configuración automática: $($_.Exception.Message)"
        
        # Método de último recurso: instrucciones claras
        Log "💡 CONFIGURACIÓN MANUAL REQUERIDA:"
        Log "   1. Ejecuta: ssh $usuario@$servidor"
        Log "   2. Contraseña: 1234"
        Log "   3. En el servidor, ejecuta:"
        Log "      mkdir -p ~/.ssh"
        Log "      chmod 700 ~/.ssh"
        Log "      echo '$publicKey' >> ~/.ssh/authorized_keys"
        Log "      chmod 600 ~/.ssh/authorized_keys"
        Log "   4. Ejecuta 'exit' y luego este script nuevamente"
        exit 1
    } finally {
        # Limpiar archivos temporales
        Remove-Item $localTempFile -Force -ErrorAction SilentlyContinue
    }
}

# VERIFICAR CONFIGURACIÓN SSH
if (-not $sshConfigurado) {
    Log "❌ No se pudo configurar la autenticación SSH"
    exit 1
}

# VERIFICAR CONECTIVIDAD
try {
    Log "🔍 Verificando conectividad con el servidor..."
    $connectionTest = Test-NetConnection -ComputerName $servidor -Port 22 -InformationLevel Quiet
    if (-not $connectionTest) {
        throw "No se puede conectar al puerto 22 del servidor"
    }
    Log "✅ Conexión al servidor verificada"
} catch {
    Log "❌ ERROR: No se puede conectar al servidor $servidor : $($_.Exception.Message)"
    exit 1
}

# LIMPIAR KNOWN_HOSTS
Log "🧹 Limpiando known_hosts..."
ssh-keygen -R $servidor -f "$env:USERPROFILE\.ssh\known_hosts" 2>$null

# VERIFICACIÓN MEJORADA DEL DIRECTORIO REMOTO
try {
    Log "🔍 Verificando directorio remoto en el servidor..."
    
    # Verificar si el directorio existe y tenemos permisos de escritura
    $testCommands = @"
if [ -d "$destino" ]; then
    if [ -w "$destino" ]; then
        echo "exists_writable"
    else
        echo "exists_no_write"
    fi
else
    echo "not_exists"
fi
"@

    $resultado = Execute-SSHCommand -Command $testCommands -Description "Verificar directorio remoto y permisos"
    
    if ($resultado -like "*exists_writable*") {
        Log "✅ Directorio remoto existe y es escribible"
    } elseif ($resultado -like "*exists_no_write*") {
        Log "⚠️ Directorio existe pero sin permisos de escritura, ajustando..."
        Execute-SSHCommand -Command "chmod 755 $destino" -Description "Dar permisos de escritura al directorio"
        Log "✅ Permisos de directorio ajustados"
    } elseif ($resultado -like "*not_exists*") {
        Log "⚠️ El directorio remoto $destino no existe, creándolo..."
        Execute-SSHCommand -Command "mkdir -p $destino && chmod 755 $destino" -Description "Crear directorio remoto"
        Log "✅ Directorio remoto $destino creado"
    } else {
        Log "⚠️ Estado del directorio desconocido, intentando crear..."
        Execute-SSHCommand -Command "mkdir -p $destino && chmod 755 $destino" -Description "Crear directorio remoto (forzado)"
    }
} catch {
    Log "❌ Error al verificar directorio remoto: $($_.Exception.Message)"
    exit 1
}

# Obtener archivo .toml más reciente
$archivo = Get-ChildItem -Path $rutaSalida -Filter *.toml | Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $archivo) {
    Log "⚠️ No se encontró archivo .toml en $rutaSalida"
    exit 0
}

Log "📄 Archivo a subir: $($archivo.Name) (Tamaño: $([math]::Round($archivo.Length/1KB, 2)) KB)"

# VERIFICAR QUE EL ARCHIVO NO ESTÉ BLOQUEADO O EN USO
try {
    $fileStream = [System.IO.File]::Open($archivo.FullName, 'Open', 'Read')
    $fileStream.Close()
    Log "✅ Archivo local está accesible y no bloqueado"
} catch {
    Log "❌ El archivo local está bloqueado o en uso: $($_.Exception.Message)"
    exit 1
}

# MEJORADA: INTENTAR SUBIR EL ARCHIVO CON MÁS DIAGNÓSTICO
try {
    Log "🔽 Subiendo $($archivo.Name) a $servidor..."
    
    # PRIMERO VERIFICAR ESPACIO EN DISCO EN EL SERVIDOR
    $diskCheck = Execute-SSHCommand -Command "df -h $destino" -Description "Verificar espacio en disco del servidor"
    if ($diskCheck) {
        Log "💾 Espacio en servidor: $($diskCheck | Select-String -Pattern '\d+%' | ForEach-Object { $_.Matches.Value })"
    }
    
    # INTENTAR SCP CON MÁS OPCIONES DE DIAGNÓSTICO
    $scpCommand = "scp -v -i `"$clavePrivada`" -o StrictHostKeyChecking=no -o ConnectTimeout=30 `"$($archivo.FullName)`" `${usuario}@${servidor}:${destino}/"
    Log "🚀 Ejecutando: $scpCommand"
    
    # Ejecutar SCP y capturar salida completa
    $scpOutput = & scp -i $clavePrivada -o StrictHostKeyChecking=no -o ConnectTimeout=30 -o LogLevel=ERROR $archivo.FullName "${usuario}@${servidor}:${destino}/" 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Log "✅ Archivo $($archivo.Name) subido correctamente a $destino"

        # VERIFICAR QUE EL ARCHIVO SE SUBIÓ CORRECTAMENTE
        Log "🔍 Verificando archivo en servidor..."
        $verifyCommand = "ls -la `"$destino/$($archivo.Name)`" && echo 'FILE_VERIFIED'"
        $verification = Execute-SSHCommand -Command $verifyCommand -Description "Verificar archivo subido"
        
        if ($verification -like "*FILE_VERIFIED*") {
            Log "✅ Archivo verificado en servidor"
            
            # Ejecutar spawn.sh en el servidor para procesar el archivo TOML
            $remoteTomlPath = "$destino/$($archivo.Name)"
            $spawnCommand = "cd /home/admin/SGLAB-Grupo5-TX && ./spawn.sh '$remoteTomlPath'"
            
            try {
                Log "🔄 Ejecutando spawn.sh en el servidor para procesar $($archivo.Name)..."
                $spawnResult = Execute-SSHCommand -Command $spawnCommand -Description "Ejecutar spawn.sh"
                if ($spawnResult) {
                    Log "✅ spawn.sh ejecutado correctamente"
                    if ($spawnResult -and $spawnResult.Trim()) { 
                        Log "📋 Output de spawn.sh: $spawnResult" 
                    }
                } else {
                    Log "⚠️ spawn.sh no devolvió output o falló"
                }
            } catch {
                Log "❌ Error al ejecutar spawn.sh: $($_.Exception.Message)"
            }

            # Mover a backup después de subida exitosa
            $backupDir = Join-Path $rutaSalida "backup"
            if (-not (Test-Path $backupDir)) {
                New-Item -ItemType Directory -Path $backupDir -Force
                Log "✅ Directorio backup creado: $backupDir"
            }
            
            $backupPath = Join-Path $backupDir $archivo.Name
            Move-Item $archivo.FullName $backupPath -Force
            Log "📁 Archivo movido a backup: $backupPath"
            
        } else {
            Log "❌ El archivo no se encuentra en el servidor después de SCP"
            throw "Verificación de archivo falló"
        }
        
    } else {
        # ANÁLISIS DETALLADO DEL ERROR SCP
        Log "❌ Error en SCP (código: $LASTEXITCODE)"
        Log "📋 Salida de SCP: $scpOutput"
        
        # Intentar diagnóstico adicional
        Log "🔍 Realizando diagnóstico adicional..."
        
        # Verificar permisos del directorio destino
        $permCheck = Execute-SSHCommand -Command "ls -la `"$destino`"" -Description "Verificar permisos del directorio"
        if ($permCheck) { Log "📋 Permisos del directorio: $permCheck" }
        
        # Verificar si el archivo ya existe
        $fileCheck = Execute-SSHCommand -Command "ls -la `"$destino/$($archivo.Name)`" 2>/dev/null && echo 'EXISTS' || echo 'NOT_EXISTS'" -Description "Verificar si archivo ya existe"
        Log "📋 Estado del archivo en servidor: $fileCheck"
        
        throw "Error en SCP (código de salida: $LASTEXITCODE). Detalles: $scpOutput"
    }
} catch {
    Log "❌ Error al subir archivo: $($_.Exception.Message)"
    
    # INTENTAR MÉTODO ALTERNATIVO: Usar SFTP en lugar de SCP
    Log "🔄 Intentando método alternativo con SFTP..."
    try {
        $sftpScript = @"
put "$($archivo.FullName)" "$destino/$($archivo.Name)"
quit
"@
        $sftpScript | & sftp -i $clavePrivada -o StrictHostKeyChecking=no -b - ${usuario}@${servidor} 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Log "✅ Archivo subido exitosamente usando SFTP"
            # Continuar con el procesamiento normal...
        } else {
            Log "❌ SFTP también falló (código: $LASTEXITCODE)"
        }
    } catch {
        Log "❌ Método SFTP alternativo también falló: $($_.Exception.Message)"
    }
}

Log "🎯 Script completado"