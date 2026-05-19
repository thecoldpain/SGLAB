<?php
// api/registrar-estudiantes.php
// Reemplazo robusto para procesar importación de estudiantes (CSV/TXT/TOML fallback)

session_start();

// Verificar sesión admin
if (!isset($_SESSION['admin'])) {
    header('Location: ../public/login-admin.html');
    exit;
}

// Rutas
$cedulasPath = __DIR__ . '/cedulas.toml';

// Cargar autoload si existe (para parseo de TOML si está disponible)
if (file_exists(__DIR__ . '/vendor/autoload.php')) {
    require_once __DIR__ . '/vendor/autoload.php';
}

// Función auxiliar: detectar delimitador y parsear una línea
function parse_line_auto($line) {
    // eliminar BOM y trim
    $line = preg_replace('/\x{EF}\x{BB}\x{BF}/u', '', $line); // BOM UTF-8
    $line = trim($line);
    if ($line === '') return [];

    // probar coma, luego punto y coma, luego tab
    $delimiters = [',', ';', "\t"];
    foreach ($delimiters as $d) {
        $f = str_getcsv($line, $d);
        // eliminar elementos vacíos extremos y trim cada campo
        $f = array_map('trim', $f);
        // aceptar si al menos 3 columnas y la primera columna parece cédula numérica
        if (count($f) >= 3) {
            return $f;
        }
    }
    return [];
}

// Función auxiliar: construir contenido TOML simple desde array asociativo
function build_toml_from_array(array $arr) {
    $toml = "[cedulas]\n";
    foreach ($arr as $cedula => $info) {
        // limpiar clave para asegurar solo dígitos
        $clave = preg_replace('/\D/', '', trim((string)$cedula));
        if (!preg_match('/^\d{7,9}$/', $clave)) {
            error_log("[registrar-estudiantes.php] build_toml: clave inválida omitida: " . print_r($cedula, true));
            continue;
        }
        $nombre = isset($info['nombre']) ? $info['nombre'] : '';
        $apellido = isset($info['apellido']) ? $info['apellido'] : '';
        // escapar comillas dobles
        $nombre_s = str_replace('"', '\"', $nombre);
        $apellido_s = str_replace('"', '\"', $apellido);
        $toml .= "{$clave} = { nombre = \"{$nombre_s}\", apellido = \"{$apellido_s}\" }\n";
    }
    return $toml;
}

// Leer estudiantes existentes (intentar con la librería TOML si está disponible)
$estudiantesExistentes = [];
if (file_exists($cedulasPath)) {
    // intentar parsear con la librería si la clase existe
    if (class_exists('\Yosymfony\Toml\Toml')) {
        try {
            $data = \Yosymfony\Toml\Toml::parseFile($cedulasPath);
            if (isset($data['cedulas']) && is_array($data['cedulas'])) {
                $estudiantesExistentes = $data['cedulas'];
            }
        } catch (Exception $e) {
            // fallback: intentar parseo simple por líneas (soporte limitado)
            error_log("[registrar-estudiantes.php] Toml::parseFile falló: " . $e->getMessage());
            // parseo sencillo: buscar líneas del tipo: 53017311 = { nombre = "...", apellido = "..." }
            $lines = file($cedulasPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
            foreach ($lines as $ln) {
                if (preg_match('/^\s*([0-9A-Za-z_-]+)\s*=\s*\{\s*nombre\s*=\s*"([^"]*)"\s*,\s*apellido\s*=\s*"([^"]*)"\s*\}\s*$/u', trim($ln), $m)) {
                    $estudiantesExistentes[$m[1]] = ['nombre' => $m[2], 'apellido' => $m[3]];
                }
            }
        }
    } else {
        // sin librería, intento parseo simple
        $lines = file($cedulasPath, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        foreach ($lines as $ln) {
            if (preg_match('/^\s*([0-9A-Za-z_-]+)\s*=\s*\{\s*nombre\s*=\s*"([^"]*)"\s*,\s*apellido\s*=\s*"([^"]*)"\s*\}\s*$/u', trim($ln), $m)) {
                $estudiantesExistentes[$m[1]] = ['nombre' => $m[2], 'apellido' => $m[3]];
            }
        }
    }
}

// ---------- NORMALIZAR ENTRADAS EXISTENTES (evitar claves 0,1,2...) ----------
$estudiantesNormalizados = [];
foreach ($estudiantesExistentes as $k => $v) {
    $k_str = trim((string)$k);
    // si la clave ya es una cédula válida (7-9 dígitos), conservarla
    if (preg_match('/^\d{7,9}$/', $k_str)) {
        $estudiantesNormalizados[$k_str] = [
            'nombre' => $v['nombre'] ?? '',
            'apellido' => $v['apellido'] ?? ''
        ];
        continue;
    }
    // si el valor contiene campo 'cedula', usarlo como clave
    if (is_array($v) && isset($v['cedula'])) {
        $ced = preg_replace('/\D/', '', (string)$v['cedula']);
        if (preg_match('/^\d{7,9}$/', $ced)) {
            $estudiantesNormalizados[$ced] = [
                'nombre' => $v['nombre'] ?? '',
                'apellido' => $v['apellido'] ?? ''
            ];
            error_log("[registrar-estudiantes.php] Normalizada entrada con clave no estándar ({$k}) -> cedula {$ced}");
            continue;
        }
    }
    // no se pudo inferir cedula: registrar y descartar
    error_log("[registrar-estudiantes.php] Ignorada entrada inválida en cedulas.toml (clave: " . print_r($k, true) . ")");
}
$estudiantesExistentes = $estudiantesNormalizados;

// Manejo del POST (import)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && (isset($_POST['importar']) || isset($_FILES['archivo']))) {
    try {
        if (!isset($_FILES['archivo'])) {
            throw new Exception("No se recibió archivo.");
        }

        // Validación básica del archivo subido
        if ($_FILES['archivo']['error'] !== UPLOAD_ERR_OK) {
            throw new Exception("Error en la subida del archivo (código " . $_FILES['archivo']['error'] . ").");
        }

        $nombre_archivo = $_FILES['archivo']['name'] ?? '';
        $ext = strtolower(pathinfo($nombre_archivo, PATHINFO_EXTENSION));
        if (!in_array($ext, ['csv','txt','toml'])) {
            throw new Exception("Extensión no permitida. Use .csv, .txt o .toml");
        }

        $tmpfile = $_FILES['archivo']['tmp_name'];

        $nuevosEstudiantes = [];
        $contador = 0;
        $linea_numero = 0;

        // Si el archivo subido es TOML -> parsearlo directamente
        if ($ext === 'toml') {
            if (class_exists('\Yosymfony\Toml\Toml')) {
                try {
                    $data = \Yosymfony\Toml\Toml::parseFile($tmpfile);
                    if (isset($data['cedulas']) && is_array($data['cedulas'])) {
                        foreach ($data['cedulas'] as $ced => $info) {
                            $cedula = trim((string)$ced);
                            $nombre = trim($info['nombre'] ?? '');
                            $apellido = trim($info['apellido'] ?? '');
                            if (preg_match('/^\d{7,9}$/', $cedula)) {
                                $nuevosEstudiantes[$cedula] = ['nombre' => $nombre, 'apellido' => $apellido];
                                $contador++;
                            } else {
                                error_log("Linea TOML: Cedula inválida: $cedula");
                            }
                        }
                    }
                } catch (Exception $e) {
                    throw new Exception("Error al parsear TOML subido: " . $e->getMessage());
                }
            } else {
                throw new Exception("No está disponible la librería TOML para procesar archivos .toml");
            }
        } else {
            // Procesar CSV/TXT: leer línea por línea y parsear automáticamente
            $handle = fopen($tmpfile, 'r');
            if ($handle === false) throw new Exception("No se pudo abrir el archivo temporal para lectura.");

            while (($line = fgets($handle)) !== false) {
                $linea_numero++;
                $line = preg_replace('/\x{EF}\x{BB}\x{BF}/u', '', $line); // remover BOM
                $line = trim($line);
                if ($line === '') continue;

                $fila = parse_line_auto($line);

                if (count($fila) >= 3) {
                    $cedula = trim($fila[0]);
                    $nombre = trim($fila[1]);
                    $apellido = trim($fila[2]);

                    // validar cedula (7-9 dígitos)
                    if (preg_match('/^\d{7,9}$/', $cedula)) {
                        $nuevosEstudiantes[$cedula] = ['nombre' => $nombre, 'apellido' => $apellido];
                        $contador++;
                    } else {
                        error_log("Línea $linea_numero: Cédula inválida '{$cedula}' (line: " . $line . ")");
                    }
                } else {
                    // Si no se detectaron 3 columnas, registrar y seguir
                    error_log("Línea $linea_numero: formato inválido (columnas: " . count($fila) . "): " . $line);
                }
            }
            fclose($handle);
        }

        if ($contador === 0) {
            throw new Exception("No se encontraron estudiantes válidos en el archivo. Verifique el formato: cédula,nombre,apellido");
        }

        // Combinar: mantener existentes normalizados y sobreescribir con nuevos
        $todosEstudiantes = $estudiantesExistentes;
        foreach ($nuevosEstudiantes as $c => $info) {
            $c_clean = preg_replace('/\D/', '', (string)$c);
            if (preg_match('/^\d{7,9}$/', $c_clean)) {
                $todosEstudiantes[$c_clean] = [
                    'nombre' => $info['nombre'] ?? '',
                    'apellido' => $info['apellido'] ?? ''
                ];
            } else {
                error_log("[registrar-estudiantes.php] Ignorada nueva entrada con cedula inválida: " . print_r($c, true));
            }
        }

        // Generar contenido TOML manualmente (evitar Toml::dump problemas)
        $tomlContent = build_toml_from_array($todosEstudiantes);

        // Intentar guardar (usar LOCK_EX)
        $bytes = file_put_contents($cedulasPath, $tomlContent, LOCK_EX);
        if ($bytes === false) {
            throw new Exception("No se pudo escribir en cedulas.toml. Verifique permisos de escritura.");
        }

        // Éxito: redirigir a la página con el contador
        header('Location: ../public/importar-estudiantes.html?success=' . $contador);
        exit;

    } catch (Exception $e) {
        error_log("[registrar-estudiantes.php] Error procesando archivo: " . $e->getMessage());
        // Puedes añadir más detalles al log para debugging:
        error_log("[registrar-estudiantes.php] Debug: cedulasPath={$cedulasPath}, uploadedName={$nombre_archivo}, ext={$ext}");
        header('Location: ../public/importar-estudiantes.html?error=' . urlencode($e->getMessage()));
        exit;
    }
} else {
    header('Location: ../public/importar-estudiantes.html');
    exit;
}
