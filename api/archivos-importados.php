<?php
session_start();
if(!isset($_SESSION['admin'])) {
	header('Location: ../public/login-admin.html');
	exit;
}

$directorio = 'registropc';
$archivos = [];

// Verificamos que la carpeta exista
if (is_dir($directorio)) {
    $archivos = array_diff(scandir($directorio), ['.', '..']);
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Archivos Importados</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
</head>
<body class="container py-5">
    <h2 class="mb-4">Archivos Importados por el Administrador</h2>

    <?php if (empty($archivos)): ?>
        <div class="alert alert-info">No hay archivos importados aún.</div>
    <?php else: ?>
        <table class="table table-bordered table-striped">
            <thead class="table-dark">
                <tr>
                    <th>Nombre del Archivo</th>
                    <th>Fecha de Subida</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($archivos as $archivo): ?>
                    <tr>
                        <td><?= htmlspecialchars($archivo) ?></td>
                        <td>
                            <?php
                                $fecha = filemtime($directorio . $archivo);
                                echo date("Y-m-d H:i:s", $fecha);
                            ?>
                        </td>
                        <td>
                            <a href="<?= $directorio . $archivo ?>" class="btn btn-sm btn-primary" target="_blank">Ver</a>
                            <a href="<?= $directorio . $archivo ?>" class="btn btn-sm btn-success" download>Descargar</a>
                        </td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    <?php endif; ?>

    <a href="../public/importar-estudiantes.html" class="btn btn-secondary mt-4">Volver al formulario</a>
</body>
</html>
