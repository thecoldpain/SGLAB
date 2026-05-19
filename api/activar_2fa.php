<?php
// === ARCHIVO CORREGIDO PARA PROBLEMAS TOML ===
session_set_cookie_params([
    'lifetime' => 0, 'path' => '/', 'domain' => '', 'secure' => false, 'httponly' => true, 'samesite' => 'lax'
]);
session_start();

// DEBUG: Mostrar errores
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Verificar que el usuario esté logueado
if (!isset($_SESSION['admin']) && !isset($_SESSION['teacher'])) {
    header("Location: ../public/index.html");
    exit();
}

require_once __DIR__ . '/vendor/autoload.php';
use Yosymfony\Toml\Toml;

// Determinar usuario actual
if (isset($_SESSION['admin'])) {
    $userType = 'admin';
    $username = $_SESSION['admin'];
    $redirectPage = '../public/panel-registros.html';
} else {
    $userType = 'teacher'; 
    $username = $_SESSION['teacher'];
    $redirectPage = '../public/panel-teacher.html';
}

// ✅ CORRECCIÓN: Verificar que GoogleAuthenticator existe
$googleAuthPath = __DIR__ . '/includes/GoogleAuthenticator.php';
if (!file_exists($googleAuthPath)) {
    die("❌ Error: No se encuentra GoogleAuthenticator.php en: " . $googleAuthPath);
}

require_once $googleAuthPath;

try {
    $authenticator = new GoogleAuthenticator();
} catch (Exception $e) {
    die("❌ Error al crear GoogleAuthenticator: " . $e->getMessage());
}

// ✅ CORRECCIÓN: Verificar que config.toml existe y es escribible
$configFile = __DIR__ . '/config.toml';
if (!file_exists($configFile)) {
    die("❌ Error: No se encuentra config.toml");
}

if (!is_writable($configFile)) {
    die("❌ Error: config.toml no tiene permisos de escritura. Permisos actuales: " . substr(sprintf('%o', fileperms($configFile)), -4));
}

// Cargar config actual
try {
    $tomlString = file_get_contents($configFile);
    $data = Toml::parse($tomlString);
} catch (Exception $e) {
    die("❌ Error al leer config.toml: " . $e->getMessage());
}

// Generar nuevo secreto si no existe en sesión
if (empty($_SESSION['temp_2fa_secret'])) {
    try {
        $secret = $authenticator->createSecret();
        
        // ✅ CORRECCIÓN: URL del QR más simple y confiable
        $appName = "SGLAB";
        $qrUrl = $authenticator->getQRCodeGoogleUrl($username, $secret, $appName);
        
        $_SESSION['temp_2fa_secret'] = $secret;
        $_SESSION['temp_2fa_qr'] = $qrUrl;
        
        error_log("QR URL generada: " . $qrUrl);
        
    } catch (Exception $e) {
        die("❌ Error al generar secreto 2FA: " . $e->getMessage());
    }
}

// Procesar verificación
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['codigo'])) {
    $codigo = trim($_POST['codigo']);
    
    if (empty($codigo)) {
        $error = "❌ Por favor ingresa un código";
    } elseif (empty($_SESSION['temp_2fa_secret'])) {
        $error = "❌ Error: No se encontró el secreto temporal";
    } else {
        $secret = $_SESSION['temp_2fa_secret'];
        
        // ✅ CORRECCIÓN: Verificar el código
        if ($authenticator->verifyCode($secret, $codigo)) {
            // Guardar en config.toml
            $data[$userType]['secret_2fa'] = $secret;
            $data[$userType]['is_2fa_enabled'] = true;
            
            // ✅ CORRECCIÓN COMPLETA: Método robusto para generar TOML
            $backupFile = $configFile . '.backup_' . date('Y-m-d_H-i-s');
            
            // Primero hacer backup
            if (!copy($configFile, $backupFile)) {
                $error = "❌ Error: No se pudo hacer backup del archivo de configuración";
            } else {
                // ✅ SOLUCIÓN DEFINITIVA: Generar TOML manualmente con formato correcto
                $newToml = generateTomlManually($data);
                
                // Validar el TOML generado ANTES de guardar
                try {
                    $testParse = Toml::parse($newToml);
                    error_log("✅ TOML validation passed before saving");
                } catch (Exception $e) {
                    $error = "❌ Error: El TOML generado es inválido. No se guardarán cambios. Error: " . $e->getMessage();
                    error_log("❌ TOML validation failed: " . $e->getMessage());
                    error_log("Generated TOML:\n" . $newToml);
                }
                
                if (!isset($error)) {
                    // Intentar guardar el nuevo contenido
                    $result = file_put_contents($configFile, $newToml, LOCK_EX);
                    
                    if ($result !== false) {
                        // ✅ CORRECCIÓN: Verificar que se guardó correctamente
                        try {
                            // Esperar un momento para que el archivo se escriba completamente
                            usleep(100000); // 100ms
                            
                            // Intentar leer el archivo recién guardado para verificar
                            $verifyContent = file_get_contents($configFile);
                            $verifyData = Toml::parse($verifyContent);
                            
                            if (isset($verifyData[$userType]['secret_2fa']) && 
                                $verifyData[$userType]['secret_2fa'] === $secret) {
                                
                                // Éxito - limpiar sesión
                                unset($_SESSION['temp_2fa_secret']);
                                unset($_SESSION['temp_2fa_qr']);
                                $success = "✅ 2FA activado correctamente.";
                                
                                // Eliminar backup exitoso
                                unlink($backupFile);
                                
                            } else {
                                // Revertir el backup si la verificación falla
                                copy($backupFile, $configFile);
                                $error = "❌ Error: La verificación del guardado falló. Se restauró el backup.";
                            }
                            
                        } catch (Exception $e) {
                            // Revertir el backup si no se puede leer el TOML
                            copy($backupFile, $configFile);
                            $error = "❌ Error: El archivo guardado tiene formato TOML inválido. Se restauró el backup. Error: " . $e->getMessage();
                            error_log("❌ TOML readback failed: " . $e->getMessage());
                        }
                        
                    } else {
                        $error = "❌ Error: No se pudo guardar en config.toml. Verifica los permisos del archivo.";
                    }
                }
            }
        } else {
            $error = "❌ Código inválido. Asegúrate de usar el código más reciente de Google Authenticator.";
        }
    }
}

/**
 * ✅ FUNCIÓN ROBUSTA PARA GENERAR TOML MANUALMENTE
 */
function generateTomlManually($data) {
    $output = "# Configuración SGLAB\n# Generado automáticamente - No editar manualmente\n\n";
    
    foreach ($data as $section => $entries) {
        // Validar que la sección sea un array
        if (!is_array($entries)) {
            error_log("⚠️ Sección '$section' no es un array, se omite");
            continue;
        }
        
        $output .= "[$section]\n";
        
        foreach ($entries as $key => $value) {
            // Validar clave
            if (!is_string($key)) {
                error_log("⚠️ Clave no string en sección '$section', se omite");
                continue;
            }
            
            // Escapar la clave si es necesario
            $safeKey = $key;
            if (preg_match('/[^a-zA-Z0-9_-]/', $key)) {
                $safeKey = '"' . addcslashes($key, '"\\') . '"';
            }
            
            // Procesar el valor según su tipo
            if (is_bool($value)) {
                $output .= "$safeKey = " . ($value ? 'true' : 'false') . "\n";
            } elseif (is_int($value) || is_float($value)) {
                $output .= "$safeKey = $value\n";
            } elseif (is_string($value)) {
                // Escapar el string correctamente para TOML
                $escapedValue = addcslashes($value, "\"\\\0\n\r\t");
                $output .= "$safeKey = \"$escapedValue\"\n";
            } elseif (is_null($value)) {
                $output .= "$safeKey = \"\"\n";
            } else {
                // Para otros tipos, convertirlos a string
                $stringValue = strval($value);
                $escapedValue = addcslashes($stringValue, "\"\\\0\n\r\t");
                $output .= "$safeKey = \"$escapedValue\"\n";
                error_log("⚠️ Valor de tipo " . gettype($value) . " convertido a string en [$section].$key");
            }
        }
        $output .= "\n";
    }
    
    return $output;
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Activar 2FA - SGLAB</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            margin: 0; 
            padding: 20px; 
            background: #f5f5f5;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container { 
            max-width: 500px; 
            background: white; 
            padding: 30px; 
            border-radius: 10px; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h2 { text-align: center; margin-bottom: 20px; color: #333; }
        .qr-container { text-align: center; margin: 20px 0; }
        .qr-code { 
            max-width: 100%; 
            border: 1px solid #ddd; 
            border-radius: 5px; 
            background: white;
            padding: 10px;
        }
        .qr-placeholder {
            width: 200px;
            height: 200px;
            border: 2px dashed #ccc;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto;
            color: #666;
        }
        .secret-box { 
            background: #f8f9fa; 
            padding: 15px; 
            margin: 15px 0; 
            border-radius: 5px; 
            border-left: 4px solid #007bff;
        }
        .secret-code { 
            font-family: 'Courier New', monospace; 
            font-size: 16px; 
            font-weight: bold; 
            color: #333;
            background: white;
            padding: 10px;
            border-radius: 3px;
            word-break: break-all;
        }
        .form-group { 
            text-align: center; 
            margin: 20px 0; 
        }
        input[type="text"] { 
            padding: 12px; 
            width: 200px; 
            border: 2px solid #ddd; 
            border-radius: 5px; 
            font-size: 16px; 
            text-align: center; 
            margin: 10px 0;
        }
        input[type="text"]:focus {
            border-color: #007bff;
            outline: none;
        }
        button { 
            padding: 12px 30px; 
            background: #28a745; 
            color: white; 
            border: none; 
            border-radius: 5px; 
            cursor: pointer; 
            font-size: 16px; 
            transition: background 0.3s;
        }
        button:hover { 
            background: #218838; 
        }
        .alert { 
            padding: 15px; 
            border-radius: 5px; 
            margin: 15px 0; 
            text-align: center;
        }
        .alert-success { 
            background: #d4edda; 
            color: #155724; 
            border: 1px solid #c3e6cb; 
        }
        .alert-error { 
            background: #f8d7da; 
            color: #721c24; 
            border: 1px solid #f5c6cb; 
        }
        .steps { 
            margin: 20px 0; 
        }
        .step { 
            margin: 10px 0; 
            padding: 10px; 
            background: #e9ecef; 
            border-radius: 5px; 
        }
        .back-link {
            text-align: center;
            margin-top: 20px;
        }
        .back-link a {
            color: #007bff;
            text-decoration: none;
        }
        .back-link a:hover {
            text-decoration: underline;
        }
        .debug-info {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 5px;
            margin-top: 20px;
            font-size: 12px;
            color: #666;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>🔒 Activar Autenticación de Dos Factores</h2>
        
        <?php if (isset($success)): ?>
            <div class="alert alert-success">
                <?php echo $success; ?>
                <br><br>
                <strong>¡Importante!</strong> La próxima vez que inicies sesión, se te pedirá el código de Google Authenticator.
            </div>
            <div style="text-align: center;">
                <a href="<?php echo $redirectPage; ?>" style="display: inline-block; padding: 10px 20px; background: #007bff; color: white; text-decoration: none; border-radius: 5px;">
                    Volver al Panel
                </a>
            </div>
        <?php else: ?>
        
        <?php if (isset($error)): ?>
            <div class="alert alert-error">
                <?php echo $error; ?>
                <?php if (strpos($error, 'permisos') !== false): ?>
                    <br><br>
                    <strong>Solución:</strong> Ejecuta en el servidor:<br>
                    <code>chmod 664 <?php echo $configFile; ?></code>
                <?php endif; ?>
            </div>
        <?php endif; ?>

        <div class="steps">
            <div class="step">
                <strong>Paso 1:</strong> Descarga Google Authenticator en tu teléfono
            </div>
            <div class="step">
                <strong>Paso 2:</strong> Escanea este código QR con la app
            </div>
        </div>
        
        <div class="qr-container">
            <?php if (!empty($_SESSION['temp_2fa_qr'])): ?>
                <img src="<?php echo htmlspecialchars($_SESSION['temp_2fa_qr']); ?>" 
                     alt="QR Code para Google Authenticator" 
                     class="qr-code"
                     onerror="this.style.display='none'; document.getElementById('qr-fallback').style.display='block';">
                <div id="qr-fallback" style="display: none;" class="qr-placeholder">
                    ❌ QR no disponible<br>
                    Usa el código secreto
                </div>
            <?php else: ?>
                <div class="qr-placeholder">
                    ⚠️ QR no generado
                </div>
            <?php endif; ?>
        </div>
        
        <div class="secret-box">
            <p><strong>🔑 Código secreto (guárdalo en un lugar seguro):</strong></p>
            <div class="secret-code"><?php echo !empty($_SESSION['temp_2fa_secret']) ? $_SESSION['temp_2fa_secret'] : 'No disponible'; ?></div>
            <p style="font-size: 12px; color: #666; margin-top: 10px;">
                ⚠️ <strong>Importante:</strong> Si el QR no funciona, ingresa este código manualmente en Google Authenticator.
            </p>
        </div>
        
        <div style="text-align: center;">
            <p><strong>Paso 3:</strong> Ingresa el código de 6 dígitos de Google Authenticator</p>
            <form method="POST" action="">
                <div class="form-group">
                    <input type="text" 
                           name="codigo" 
                           placeholder="000000" 
                           maxlength="6" 
                           pattern="[0-9]{6}" 
                           required
                           autocomplete="off"
                           autofocus>
                </div>
                <button type="submit">✅ Activar 2FA</button>
            </form>
        </div>
        
        <div class="back-link">
            <a href="gestion_2fa.php">← Volver a Gestión 2FA</a>
        </div>

        <!-- DEBUG INFO -->
        <div class="debug-info">
            <strong>Debug info:</strong><br>
            - Usuario: <?php echo $username; ?><br>
            - Secreto: <?php echo !empty($_SESSION['temp_2fa_secret']) ? '✓ Generado' : '✗ No generado'; ?><br>
            - QR URL: <?php echo !empty($_SESSION['temp_2fa_qr']) ? '✓ Generada' : '✗ No generada'; ?><br>
            - Config file: <?php echo is_writable($configFile) ? '✓ Escribible' : '✗ No escribible'; ?><br>
            <?php if (!empty($_SESSION['temp_2fa_qr'])): ?>
            - <a href="<?php echo $_SESSION['temp_2fa_qr']; ?>" target="_blank">Ver URL del QR</a>
            <?php endif; ?>
        </div>
        
        <?php endif; ?>
    </div>

    <script>
        console.log('activar_2fa.php cargado');
        <?php if (!empty($_SESSION['temp_2fa_qr'])): ?>
        console.log('QR URL:', '<?php echo $_SESSION['temp_2fa_qr']; ?>');
        <?php endif; ?>
        
        // Verificar si la imagen QR se cargó correctamente
        document.addEventListener('DOMContentLoaded', function() {
            const qrImage = document.querySelector('.qr-code');
            if (qrImage) {
                qrImage.onload = function() {
                    console.log('✅ QR image loaded successfully');
                };
                qrImage.onerror = function() {
                    console.log('❌ QR image failed to load');
                };
            }
        });
    </script>
</body>
</html>