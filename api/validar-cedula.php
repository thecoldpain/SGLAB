<?php
session_start();
require_once __DIR__ . '/vendor/autoload.php';

use Yosymfony\Toml\Toml;

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ../index.html');
    exit;
}

$cedula = $_POST['cedula'] ?? '';

try {
    $data = Toml::parseFile(__DIR__ . '/cedulas.toml');
    $cedulas = $data['cedulas'];

    if (isset($cedulas[$cedula])) {
        $persona = $cedulas[$cedula];
        $nombreCompleto = htmlspecialchars($persona['nombre'] . ' ' . $persona['apellido']);
        echo <<<HTML
        <!DOCTYPE html>
        <html lang="es">
        <head>
            <meta charset="UTF-8" />
            <meta http-equiv="refresh" content="3; url=../public/estados-pcs.html">
            <title>Bienvenido</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous" />
        </head>
        <body class="d-flex flex-column justify-content-center align-items-center vh-100">
            <h1>Bienvenido, $nombreCompleto</h1>
            <p>Redirigiendo al formulario...</p>
        </body>
        </html>
        HTML;
    } else {
        echo <<<HTML
        <!DOCTYPE html>
        <html lang="es">
        <head>
            <meta charset="UTF-8" />
            <title>Cédula inválida</title>
            <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous" />
        </head>
        <body class="d-flex flex-column justify-content-center align-items-center vh-100">
            <h2 class="text-danger">Cédula no válida</h2>
            <p><a href="../public/index.html" class="btn btn-primary mt-3">Volver</a></p>
        </body>
        </html>
        HTML;
    }
} catch (Exception $e) {
    echo "Error al leer archivo de cédulas: " . htmlspecialchars($e->getMessage());
}
