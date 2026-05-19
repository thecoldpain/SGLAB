<?php
header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/vendor/autoload.php';

use Yosymfony\Toml\Toml;

try {
	$cedulasPath = __DIR__ . '/cedulas.toml';

	if(!file_exists($cedulasPath)) {
	http_response_code(404);
	echo json_encode(['error' => 'Archivo cedulas.toml no encontrado']);
	exit;
	}

    $data = Toml::parseFile($cedulasPath);
   if (!isset($data['cedulas'])|| !is_array($data['cedulas'])) {
	http_response_code(500);
	echo json_encode(['error' => 'formato invalido en cedulas.toml']);
	exit;
}
	$cedulas =array_keys($data['cedulas']);
	echo json_encode($cedulas, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

} catch (Exception $e) {
	error_log("Error al cargar cedulas: " . $e->getMessage());
		http_response_code(500);
	echo json.encode(['error' => 'Error al procesar las cedulas']);
}
