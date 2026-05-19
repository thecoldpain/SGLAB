<?php
session_start();
if(!isset($_SESSION['admin'])) {
    header('location: ../public/login-admin.html');
    exit;
}
// ESTABLECER ZONA HORARIA - NUEVA LÍNEA AGREGADA
date_default_timezone_set('America/Montevideo'); // Ajustar a tu zona horaria

// MUESTRA POSIBLES ERRORES DEL SCRIPT
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

if (isset($_POST['importar'])) {

    // --- PROCESAR IMPORTACIÓN DEL ARCHIVO CSV O TXT ---

    if (isset($_FILES['archivo']) && $_FILES['archivo']['error'] === UPLOAD_ERR_OK) {
        $nombreArchivo = $_FILES['archivo']['name'];
        $temporal = $_FILES['archivo']['tmp_name'];

        $ext = strtolower(pathinfo($nombreArchivo, PATHINFO_EXTENSION));
        $allowedExtensions = ['csv', 'txt'];
        if (!in_array($ext, $allowedExtensions)) {
            die('<p class="text-danger">Error: Solo se permiten archivos .CSV o .TXT</p><a href="../public/importar-registrar-pcs.html">Volver</a>');
        }

        // CORRECCIÓN: Ruta de carpeta destino - SOLUCIÓN SIMPLIFICADA
        // Usar el directorio actual en lugar de intentar crear uno nuevo
        $carpetaDestino = __DIR__ . '/';
        
        // Verificar si podemos escribir en el directorio
        if (!is_writable($carpetaDestino)) {
            die('<p class="text-danger">Error: No hay permisos de escritura en el directorio. Contacta al administrador.</p><a href="../public/importar-registrar-pcs.html">Volver</a>');
        }

        $nombreGuardado ="pcs.toml";
        $rutaFinal = $carpetaDestino . $nombreGuardado;

        if (!move_uploaded_file($temporal, $rutaFinal)) {
            die('<p class="text-danger">Error al guardar el archivo en el servidor. Verifica los permisos.</p><a href="../public/importar-registrar-pcs.html">Volver</a>');
        }

        $handle = fopen($rutaFinal, 'r');
        if ($handle === false) {
            die('<p class="text-danger">Error al abrir el archivo para leer.</p><a href="../public/importar-registrar-pcs.html">Volver</a>');
        }

        $archivoReportes = 'reportes.csv';
        $fpReportes = fopen($archivoReportes, 'a');
        if (!$fpReportes) {
            fclose($handle);
            die('<p class="text-danger">Error al abrir el archivo reportes.csv para escribir.</p><a href="../public/importar-registrar-pcs.html">Volver</a>');
        }

        $lineasImportadas = 0;
        $errores = 0;

        // Procesar tanto CSV como TXT
        if ($ext === 'csv') {
            // Procesamiento para CSV
            while (($datos = fgetcsv($handle)) !== false) {
                if (count($datos) >= 6) {
                    $pc = trim($datos[0]);
                    $nombre = strtoupper(trim($datos[1]));
                    $estado = strtoupper(trim($datos[2]));
                    $fecha = trim($datos[3]);
                    $hora = trim($datos[4]);
                    $comentario = trim($datos[5]);
                    $laboratorio = isset($datos[6]) ? trim($datos[6]) : '';
                    $perifericos = isset($datos[7]) ? trim($datos[7]) : '';

                    // MODIFICACIÓN: Incluir laboratorio y periféricos si existen en el archivo importado
                    fputcsv($fpReportes, [$pc, $nombre, $estado, $fecha, $hora, $comentario, $laboratorio, $perifericos]);
                    $lineasImportadas++;
                } else {
                    $errores++;
                }
            }
        } else {
            // Procesamiento para TXT - asumiendo formato similar separado por comas
            while (($linea = fgets($handle)) !== false) {
                $linea = trim($linea);
                if (!empty($linea)) {
                    $datos = str_getcsv($linea);
                    if (count($datos) >= 6) {
                        $pc = trim($datos[0]);
                        $nombre = strtoupper(trim($datos[1]));
                        $estado = strtoupper(trim($datos[2]));
                        $fecha = trim($datos[3]);
                        $hora = trim($datos[4]);
                        $comentario = trim($datos[5]);
                        $laboratorio = isset($datos[6]) ? trim($datos[6]) : '';
                        $perifericos = isset($datos[7]) ? trim($datos[7]) : '';

                        // MODIFICACIÓN: Incluir laboratorio y periféricos si existen en el archivo importado
                        fputcsv($fpReportes, [$pc, $nombre, $estado, $fecha, $hora, $comentario, $laboratorio, $perifericos]);
                        $lineasImportadas++;
                    } else {
                        $errores++;
                    }
                }
            }
        }

        fclose($handle);
        fclose($fpReportes);

        echo '<!DOCTYPE html>
        <html lang="es">
        <head>
            <meta charset="UTF-8">
            <title>Importación de Reportes</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
        </head>
        <body class="container py-5">
            <h2>Importación finalizada</h2>
            <p>Archivo guardado en: <strong>' . htmlspecialchars($nombreGuardado) . '</strong></p>
            <p>Registros importados: <strong>' . $lineasImportadas . '</strong></p>
            <p>Filas ignoradas por error: <strong>' . $errores . '</strong></p>
            <a href="../public/importar-registrar-pcs.html" class="btn btn-secondary mt-3">Volver</a>
        </body>
        </html>';
    } else {
        echo '<p class="text-danger">Error al subir el archivo. Asegúrate de seleccionar un archivo CSV o TXT válido.</p><a href="../public/importar-registrar-pcs.html">Volver</a>';
    }
} elseif (isset($_POST['registro_manual'])) {
    // --- PROCESAR REGISTRO MANUAL ---
    $pc = $_POST['id_pc'] ?? '';
    $nombre = strtoupper(trim($_POST['nombreyapellido'] ?? ''));
    $estado = strtoupper(trim($_POST['estado'] ?? ''));
    $comentario = trim($_POST['comentarios'] ?? '');
    $laboratorio = $_POST['laboratorio'] ?? ''; // NUEVO CAMPO
    $perifericos = $_POST['perifericos'] ?? []; // NUEVO CAMPO

    // Convertir array de periféricos a string
    $perifericos_str = '';
    if (!empty($perifericos) && is_array($perifericos)) {
        $perifericos_str = implode(', ', $perifericos);
    }

    if ($pc && $nombre && $estado && $laboratorio) {
        $fecha = date('Y-m-d');
        $hora = date('H:i:s');

        $archivoReportes = 'reportes.csv';

        $fp = fopen($archivoReportes, 'a');
        if ($fp) {
            // MODIFICACIÓN: Agregar laboratorio y periféricos
            fputcsv($fp, [$pc, $nombre, $estado, $fecha, $hora, $comentario, $laboratorio, $perifericos_str]);
            fclose($fp);

            echo '<!DOCTYPE html>
            <html lang="es">
            <head>
                <meta charset="UTF-8">
                <title>Registro Manual</title>
                <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
            </head>
            <body class="container py-5">
                <h2>Registro manual guardado correctamente</h2>
                <a href="../public/importar-registrar-pcs.html" class="btn btn-secondary mt-3">Volver</a>
            </body>
            </html>';
        } else {
            echo '<p class="text-danger">No se pudo abrir el archivo para guardar.</p><a href="../public/importar-registrar-pcs.html">Volver</a>';
        }
    } else {
        echo '<p class="text-danger">Faltan datos obligatorios en el formulario manual.</p><a href="../public/importar-registrar-pcs.html">Volver</a>';
    }
} else {
    header('Location: ../public/importar-registrar-pcs.html');
    exit;
}
?>