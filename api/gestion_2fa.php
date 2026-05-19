<?php
// === ARCHIVO COMPLETAMENTE NUEVO PARA 2FA ===
session_set_cookie_params([
    'lifetime' => 0, 'path' => '/', 'domain' => '', 'secure' => false, 'httponly' => true, 'samesite' => 'lax'
]);
session_start();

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
    $redirectPage = 'logout-to-admin-panel.php';
} else {
    $userType = 'teacher';
    $username = $_SESSION['teacher'];
    $redirectPage = 'logout-to-teacher-panel.php';
}

// Cargar config actual
$tomlString = file_get_contents(__DIR__ . '/config.toml');
$data = Toml::parse($tomlString);
$userData = $data[$userType];

$is2FAEnabled = isset($userData['is_2fa_enabled']) && $userData['is_2fa_enabled'] === true;

// Procesar desactivación
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action'])) {
    if ($_POST['action'] === 'disable_2fa') {
        $data[$userType]['secret_2fa'] = '';
        $data[$userType]['is_2fa_enabled'] = false;
        
        // Convertir array a TOML y guardar
        $newToml = "";
        foreach ($data as $section => $values) {
            $newToml .= "[$section]\n";
            foreach ($values as $key => $value) {
                if (is_bool($value)) {
                    $value = $value ? 'true' : 'false';
                } else {
                    $value = '"' . $value . '"';
                }
                $newToml .= "$key = $value\n";
            }
            $newToml .= "\n";
        }
        
        if (file_put_contents(__DIR__ . '/config.toml', $newToml)) {
            $success = "✅ 2FA desactivado correctamente.";
            $is2FAEnabled = false;
        } else {
            $error = "❌ Error al guardar.";
        }
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión 2FA - SGLAB</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; padding: 20px; background: #f5f5f5; }
        .container { max-width: 500px; margin: 20px auto; background: white; padding: 20px; border-radius: 10px; }
        h2 { text-align: center; }
        .status { padding: 15px; border-radius: 5px; margin: 15px 0; }
        .status-enabled { background: #d4edda; color: #155724; }
        .status-disabled { background: #fff3cd; color: #856404; }
        button { padding: 10px 20px; margin: 5px; border: none; border-radius: 5px; cursor: pointer; }
        .btn-primary { background: #007bff; color: white; }
        .btn-danger { background: #dc3545; color: white; }
        .btn-success { background: #28a745; color: white; }
        .alert { padding: 10px; border-radius: 5px; margin: 10px 0; }
        .alert-success { background: #d4edda; color: #155724; }
        .alert-error { background: #f8d7da; color: #721c24; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Gestión de 2FA</h2>
        
        <?php if (isset($success)): ?>
            <div class="alert alert-success"><?php echo $success; ?></div>
        <?php endif; ?>
        <?php if (isset($error)): ?>
            <div class="alert alert-error"><?php echo $error; ?></div>
        <?php endif; ?>
        
        <div class="status <?php echo $is2FAEnabled ? 'status-enabled' : 'status-disabled'; ?>">
            <h3>Estado: <?php echo $is2FAEnabled ? 'ACTIVADO' : 'DESACTIVADO'; ?></h3>
        </div>
        
        <div style="text-align: center;">
            <?php if (!$is2FAEnabled): ?>
                <a href="activar_2fa.php" class="btn btn-success">Activar 2FA</a>
            <?php else: ?>
                <form method="POST" style="display: inline;">
                    <input type="hidden" name="action" value="disable_2fa">
                    <button type="submit" class="btn btn-danger">Desactivar 2FA</button>
                </form>
            <?php endif; ?>
            <a href="<?php echo $redirectPage; ?>" class="btn btn-primary">Volver al Panel</a>
        </div>
    </div>
</body>
</html>
<?php // === FIN DE ARCHIVO NUEVO === ?>