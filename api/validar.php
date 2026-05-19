<?php
session_set_cookie_params([
 'lifetime' => 0, 'path' => '/', 'domain' => '', 'secure' => false, 'httponly' => true, 'samesite' => 'lax' ]);
session_start();
require_once __DIR__ . '/vendor/autoload.php';
use Yosymfony\Toml\Toml;

try{

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    throw new Exception('Metodo no permitido');
}

$usuario = $_POST['usuario'] ?? '';
$contraseña = $_POST['contraseña'] ?? '';
    
    if($usuario === '' || $contraseña === '') {
    throw new Exception('Complete usuario y contraseña');
}
    $tomlString = file_get_contents(__DIR__ . '/config.toml');
    $data = Toml::parse($tomlString);
    $admin = $data['admin'];
    $usuario_valido = $admin['username'];
    $contraseña_valida = $admin['password'];

    if ($usuario === $usuario_valido && $contraseña === $contraseña_valida) {
        session_regenerate_id(true);
        $_SESSION['admin'] = $usuario;
        
        // === INICIO DE CÓDIGO AGREGADO PARA 2FA ===
        if (isset($admin['is_2fa_enabled']) && $admin['is_2fa_enabled'] === true && 
            isset($admin['secret_2fa']) && !empty($admin['secret_2fa'])) {
            $_SESSION['pending_2fa_user'] = $usuario;
            $_SESSION['pending_2fa_type'] = 'admin';
            $_SESSION['pending_2fa_auth'] = true;
            header('Location: verificar_2fa_login.php');
            exit;
        }
        // === FIN DE CÓDIGO AGREGADO PARA 2FA ===
        
        header('Location: ../public/panel-registros.html');
        exit;
    } else {
        throw new Exception('Usuario o contraseña inconrrectos');
    }
} catch (Exception $e) {
    header('Location: ../public/login-admin.html?error=' . urlencode($e->getMessage()));
    exit;
    }
?>