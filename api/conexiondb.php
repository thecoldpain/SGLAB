
<?php
//Datos de cuenta de usuario de la base de datos
$host = 'localhost';
$db = 'sglabdb';
$user = 'admin';
$pass = '1234';
$charset = 'utf8mb4';

//Conexion PDO-Mysql
$dsn = "mysql:host=$host;dbname=$db;charset=$charset";

try {
    $pdo = new PDO($dsn, $user, $pass);
    echo "Conexión exitosa a la base de datos.";
} catch (PDOException $e) {
    echo "Error en la conexión: " . $e->getMessage();
}
?>
