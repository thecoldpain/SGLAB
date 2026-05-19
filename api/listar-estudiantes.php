<?php
session_start();
if(!isset($_SESSION['admin'])) {
	header('Location: ../public/login-admin.html');
	exit;
}

require_once __DIR__ . '/vendor/autoload.php';
use Yosymfony\Toml\Toml;

$cedulasPath = __DIR__ . '/cedulas.toml';
$estudiantes = [];

if (file_exists($cedulasPath)) {
	try {
		$data = Toml::parseFile($cedulasPath);
		if (isset($data['cedulas']) && is_array($data['cedulas'])) {
			foreach ($data['cedulas'] as $cedula => $info) {
				$estudiantes[] = [
					'cedula' => $cedula,
					'nombre' => $info['nombre'] ?? '',
					'apellido' => $info['apellido'] ?? ''
				];
			}
		}
	} catch (Exception $e) {
		error_log("Error al cargar estudiantes: " . $e->getMessage());
	}
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
    <link href="../public/css/custom-index.css" rel="stylesheet" />
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css" rel="stylesheet" />
    <title>Estudiantes Importados</title>
</head>
<body>
  <!-- Barra de navegación -->
  <nav class="navbar navbar-expand-lg navbar-dark bg-dark px-3" role="navigation" aria-label="Menú principal">
    <a class="navbar-brand" href="#">SGLAB</a>
    <button
      class="navbar-toggler"
      type="button"
      data-bs-toggle="collapse"
      data-bs-target="#navbarContent"
      aria-controls="navbarContent"
      aria-expanded="false"
      aria-label="Toggle navigation"
    >
      <span class="navbar-toggler-icon"></span>
    </button>

    <div class="collapse navbar-collapse justify-content-between" id="navbarContent">
      <ul class="navbar-nav me-auto mb-2 mb-lg-0">
        <li class="nav-item">
          <a class="nav-link" href="../public/index.html">Inicio</a>
        </li>
      </ul>
      <a class="btn" href="../public/panel-registros.html" style="background-color: #3d91ce; color: white; margin-right: 0.5rem;">Dashboard</a>
      <a class="btn btn-danger" href="../public/login-admin.html">Login Administrativo</a>
    </div>
  </nav>

  <!-- Encabezado principal -->
  <header class="container d-flex justify-content-center align-items-center" style="min-height: 200px;">
    <div class="text-center p-4 bg-light rounded shadow-sm" style="max-width: 600px; width: 100%;">
      <h1 class="display-4 mb-3 text-primary">Estudiantes Importados</h1>
      <p class="lead fst-italic text-secondary">Lista de estudiantes registrados en el sistema</p>
    </div>
  </header>

  <main class="container py-5">
    <div class="row justify-content-center">
      <div class="col-12 col-md-10 col-lg-8">
        <div class="card shadow">
          <div class="card-body">
            <h2 class="card-title text-center mb-4 text-primary fw-bold">
              <i class="bi bi-people me-2"></i>Lista de Estudiantes
            </h2>

            <?php if (empty($estudiantes)): ?>
              <div class="alert alert-info text-center">
                <i class="bi bi-info-circle me-2"></i>No hay estudiantes importados aún.
              </div>
            <?php else: ?>
              <div class="table-responsive">
                <table class="table table-striped table-hover">
                  <thead class="table-dark">
                    <tr>
                      <th><i class="bi bi-credit-card-2-front me-1"></i>Cédula</th>
                      <th><i class="bi bi-person me-1"></i>Nombre</th>
                      <th><i class="bi bi-person-badge me-1"></i>Apellido</th>
                    </tr>
                  </thead>
                  <tbody>
                    <?php foreach ($estudiantes as $estudiante): ?>
                      <tr>
                        <td><?php echo htmlspecialchars($estudiante['cedula']); ?></td>
                        <td><?php echo htmlspecialchars($estudiante['nombre']); ?></td>
                        <td><?php echo htmlspecialchars($estudiante['apellido']); ?></td>
                      </tr>
                    <?php endforeach; ?>
                  </tbody>
                </table>
              </div>
              <div class="text-center mt-3">
                <p class="text-muted">Total de estudiantes: <strong><?php echo count($estudiantes); ?></strong></p>
              </div>
            <?php endif; ?>

            <div class="text-center mt-4">
              <a href="../public/importar-estudiantes.html" class="btn btn-secondary">
                <i class="bi bi-arrow-left me-2"></i>Volver
              </a>
            </div>
          </div>
        </div>
      </div>
    </div>
  </main>

  <footer class="container-fluid border-top mt-5 py-3 bg-dark text-white text-center">
    <p class="mb-0">&copy; 2025 - Grupo5TX - Derechos reservados.</p>
  </footer>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/js/bootstrap.bundle.min.js" integrity="sha384-zRLPTHDkp7zUmiImZ6jBd12C2vjbsFCOogUM8j8fQnWeK9HAAaMaNs4PvkXlOzhn" crossorigin="anonymous"></script>
  <script>
    document.addEventListener('DOMContentLoaded', function() {
      const toggler = document.querySelector('.navbar-toggler');
      const collapse = document.querySelector('#navbarContent');
      toggler.addEventListener('click', function() {
        collapse.classList.toggle('show');
      });
    });
  </script>
</body>
</html>