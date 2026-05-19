<?php
// === ARCHIVO COMPLETAMENTE NUEVO PARA 2FA ===
session_set_cookie_params([
    'lifetime' => 0, 'path' => '/', 'domain' => '', 'secure' => false, 'httponly' => true, 'samesite' => 'lax'
]);
session_start();

// Verificar que viene del login
if (!isset($_SESSION['pending_2fa_auth']) || !$_SESSION['pending_2fa_auth']) {
    header("Location: ../public/index.html");
    exit();
}

require_once __DIR__ . '/vendor/autoload.php';
use Yosymfony\Toml\Toml;

$userType = $_SESSION['pending_2fa_type'];
$username = $_SESSION['pending_2fa_user'];

// Cargar config para obtener el secreto
$tomlString = file_get_contents(__DIR__ . '/config.toml');
$data = Toml::parse($tomlString);
$userData = $data[$userType];

// Determinar redirección
$redirectPage = $userType === 'admin' ? '../public/panel-registros.html' : '../public/panel-teacher.html';
$loginPage = $userType === 'admin' ? '../public/login-admin.html' : '../public/login-teacher.html';

// Procesar código 2FA
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    require_once 'includes/GoogleAuthenticator.php';
    
    $authenticator = new GoogleAuthenticator();
    $codigo = $_POST['codigo_2fa'] ?? '';
    
    if ($codigo === '') {
        $error = "Por favor ingrese el código de verificación";
    } elseif ($authenticator->verifyCode($userData['secret_2fa'], $codigo)) {
        // Código correcto - completar login
        session_regenerate_id(true);
        if ($userType === 'admin') {
            $_SESSION['admin'] = $username;
        } else {
            $_SESSION['teacher'] = $username;
        }
        
        // Limpiar datos temporales
        unset($_SESSION['pending_2fa_user']);
        unset($_SESSION['pending_2fa_type']);
        unset($_SESSION['pending_2fa_auth']);
        
        header('Location: ' . $redirectPage);
        exit();
    } else {
        $error = "Código de verificación incorrecto";
    }
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verificación 2FA - SGLAB</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            margin: 0; 
            padding: 20px; 
            background: #f5f5f5;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container { 
            max-width: 400px; 
            background: white; 
            padding: 30px; 
            border-radius: 10px; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center; 
        }
        h2 { color: #333; margin-bottom: 20px; }
        .user-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin: 15px 0;
        }
        input[type="text"] { 
            padding: 15px; 
            width: 200px; 
            border: 1px solid #ddd; 
            border-radius: 5px; 
            font-size: 16px; 
            text-align: center; 
            margin: 10px 0;
        }
        button { 
            padding: 15px 30px; 
            background: #28a745; 
            color: white; 
            border: none; 
            border-radius: 5px; 
            cursor: pointer; 
            font-size: 16px; 
            width: 100%;
        }
        .error { 
            color: #dc3545; 
            margin: 10px 0; 
            padding: 10px;
            background: #f8d7da;
            border-radius: 5px;
        }
        .cancel-btn {
            background: #6c757d;
            text-decoration: none;
            padding: 10px 20px;
            color: white;
            border-radius: 5px;
            display: inline-block;
            margin-top: 10px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>Verificación de Dos Factores</h2>
        
        <div class="user-info">
            <strong>Usuario:</strong> <?php echo htmlspecialchars($username); ?><br>
            <strong>Tipo:</strong> <?php echo htmlspecialchars($userType); ?>
        </div>
        
        <p>Ingresa el código de 6 dígitos de Google Authenticator:</p>
        
        <?php if (isset($error)): ?>
            <div class="error"><?php echo $error; ?></div>
        <?php endif; ?>
        
        <form method="POST" action="">
            <input type="text" name="codigo_2fa" placeholder="000000" maxlength="6" pattern="[0-9]{6}" required autofocus>
            <button type="submit">Verificar y Acceder</button>
        </form>
        
        <div style="margin-top: 20px;">
            <a href="<?php echo $loginPage; ?>" class="cancel-btn">Volver al login</a>
        </div>
    </div>
</body>
</html>
<?php // === FIN DE ARCHIVO NUEVO === ?>
