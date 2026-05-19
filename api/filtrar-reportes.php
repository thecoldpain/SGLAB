<?php
$filtro = $_POST['filtro'] ?? '';
$estadoFiltro = strtoupper($_POST['estado'] ?? '');
$archivo = 'reportes.csv';
$reportes = [];

// Verificar si el archivo existe
if (!file_exists($archivo)) {
    die('<p class="text-danger">No se encontró el archivo de reportes.</p>');
}

// Leer los datos del CSV - MODIFICACIÓN: Ahora leemos 8 columnas
$lineas = file($archivo, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
foreach ($lineas as $linea) {
    $datos = str_getcsv($linea);
    // MODIFICACIÓN: Ahora verificamos que tenga al menos 6 campos, pero procesamos hasta 8
    if (count($datos) >= 6) {
        $reportes[] = [
            'pc' => $datos[0],
            'nombre' => $datos[1],
            'estado' => $datos[2],
            'fecha' => $datos[3],
            'hora' => $datos[4],
            'comentario' => $datos[5],
            'laboratorio' => $datos[6] ?? '',  // NUEVO CAMPO - con ?? '' para compatibilidad con registros antiguos
            'perifericos' => $datos[7] ?? ''   // NUEVO CAMPO - con ?? '' para compatibilidad con registros antiguos
        ];
    }
}

// Aplicar filtro de estado si se proporciona (para todos los filtros)
$reportesFiltrados = $reportes;
if ($estadoFiltro) {
    $reportesFiltrados = array_filter($reportes, fn($r) => $r['estado'] === $estadoFiltro);
}

// Aplicar filtro principal
$resultado = [];

if ($filtro === 'estado') {
    if (!$estadoFiltro) {
        die('<p class="text-danger">Debe seleccionar un estado para filtrar por estado.</p>');
    }
    $resultado = $reportesFiltrados;
} elseif ($filtro === 'ultimo') {
    if (!empty($reportesFiltrados)) {
        usort($reportesFiltrados, fn($a, $b) => strtotime($b['fecha'] . ' ' . $b['hora']) <=> strtotime($a['fecha'] . ' ' . $a['hora']));
        $resultado = [$reportesFiltrados[0]];
    } else {
        $resultado = [];
    }
} elseif ($filtro === 'orden_fecha') {
    usort($reportesFiltrados, fn($a, $b) => strtotime($b['fecha'] . ' ' . $b['hora']) <=> strtotime($a['fecha'] . ' ' . $a['hora']));
    $resultado = $reportesFiltrados;
} else {
    $resultado = $reportesFiltrados;
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Resultados del Filtro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="container py-4">
    <h2 class="mb-3">Resultados del Filtro</h2>

    <?php if (empty($resultado)): ?>
        <div class="alert alert-warning">No se encontraron resultados.</div>
    <?php else: ?>
        <table class="table table-striped table-bordered">
            <thead class="table-light">
                <tr>
                    <th>ID de PC</th>
                    <th>Nombre</th>
                    <th>Estado</th>
                    <th>Fecha</th>
                    <th>Hora</th>
                    <th>Comentario</th>
                    <th>Laboratorio</th>    <!-- NUEVA COLUMNA -->
                    <th>Periféricos</th>    <!-- NUEVA COLUMNA -->
                </tr>
            </thead>
            <tbody>
                <?php foreach ($resultado as $r): ?>
                <tr>
                    <td><?= htmlspecialchars($r['pc']) ?></td>
                    <td><?= htmlspecialchars($r['nombre']) ?></td>
                    <td><?= htmlspecialchars($r['estado']) ?></td>
                    <td><?= htmlspecialchars($r['fecha']) ?></td>
                    <td><?= htmlspecialchars($r['hora']) ?></td>
                    <td><?= htmlspecialchars($r['comentario']) ?></td>
                    <td><?= htmlspecialchars($r['laboratorio']) ?></td>    <!-- NUEVA COLUMNA -->
                    <td><?= htmlspecialchars($r['perifericos']) ?></td>     <!-- NUEVA COLUMNA -->
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    <?php endif; ?>

    <a href="../public/filtrar-reportes-pcs.html" class="btn btn-secondary mt-3">Volver al filtrado</a>
</body>
</html>