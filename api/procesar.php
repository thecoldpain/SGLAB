<?php
// procesar.php
date_default_timezone_set('America/Montevideo'); // Ajustar a tu zona horaria

$id_pc = $_POST['id-pc'] ?? '';
$nombre = strtoupper(trim($_POST['nombreyapellido'] ?? ''));
$estado = strtoupper(trim($_POST['estado'] ?? ''));
$comentario = trim($_POST['comentarios'] ?? '');
$laboratorio = $_POST['laboratorio'] ?? ''; // Nuevo campo
$perifericos = $_POST['perifericos'] ?? []; // Nuevo campo - array de checkboxes

// Convertir array de periféricos a string
$perifericos_str = '';
if (!empty($perifericos) && is_array($perifericos)) {
    $perifericos_str = implode(', ', $perifericos);
}

if ($id_pc && $nombre && $estado && $laboratorio) {
    $fecha = date('Y-m-d');  // Fecha actual
    $hora = date('H:i:s');   // Hora actual

    $archivo = 'reportes.csv';

    // Abrir archivo para añadir línea
    $fp = fopen($archivo, 'a');
    if ($fp) {
        // Escribir datos en CSV con las nuevas columnas
        fputcsv($fp, [
            $id_pc, 
            $nombre, 
            $estado, 
            $fecha, 
            $hora, 
            $comentario,
            $laboratorio,      // Nueva columna
            $perifericos_str   // Nueva columna
        ]);
        fclose($fp);
        ?>
        <!DOCTYPE html>
        <html lang="es">
        <head>
            <meta charset="UTF-8">
            <title>Reporte Guardado</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet">
        </head>
        <body class="container py-4">
            <h2 class="mb-3">Reporte Procesado</h2>
            <div class="alert alert-info">Reporte guardado correctamente.</div>
            <a href="../public/index.html" class="btn btn-primary mt-3">Volver al inicio</a>
        </body>
        </html>
        <?php
    } else {
        echo "No se pudo abrir el archivo para guardar el reporte.";
    }
} else {
    echo "Faltan datos obligatorios.";
}
?>