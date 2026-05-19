#!/bin/bash
# provisioner.sh - Aprovisionamiento completo del servidor SGLAB
# Integrado con setup.sh existente y configuración para PCs Windows

set -e

echo "=== SGLAB - Aprovisionamiento completo del servidor ==="

# Variables
PROJECT_DIR="/var/www/sglab"
DB_DIR="$PROJECT_DIR/database"
SCRIPTS_DIR="$PROJECT_DIR/scripts"
TESTS_DIR="$PROJECT_DIR/tests"
BACKUP_DIR="/home/admin/SGLAB-Grupo5-TX/respaldos"

# 1. Ejecutar setup.sh existente si existe
if [ -f "$TESTS_DIR/setup.sh" ]; then
    echo "Ejecutando setup.sh existente..."
    chmod +x "$TESTS_DIR/setup.sh"
    # Ejecutar en modo no interactivo para evitar conflictos
    DEBIAN_FRONTEND=noninteractive "$TESTS_DIR/setup.sh"
else
    echo "⚠️ setup.sh no encontrado, ejecutando configuración base..."
    apt-get update && apt-get install -y apache2 php8.2 mysql-server
fi

# 2. Configurar estructura de proyecto SGLAB
echo "Configurando estructura del proyecto..."
mkdir -p $PROJECT_DIR/{public,api,scripts,database,config,logs}
mkdir -p $BACKUP_DIR

# 3. Configurar Apache para SGLAB
echo "Configurando Apache para SGLAB..."
cat > /etc/apache2/sites-available/sglab.conf << 'EOF'
<VirtualHost *:80>
    ServerName sglab.local
    DocumentRoot /var/www/sglab/public
    LogLevel debug

    <Directory /var/www/sglab/public>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
        DirectoryIndex index.php index.html
    </Directory>

    ErrorLog /var/www/sglab/logs/error.log
    CustomLog /var/www/sglab/logs/access.log combined
</VirtualHost>
EOF

a2ensite sglab.conf
a2dissite 000-default.conf
a2enmod rewrite
systemctl restart apache2

# 4. Configurar base de datos SGLAB
echo "Configurando base de datos..."
if [ -f "$DB_DIR/sglabdb.sql" ]; then
    mysql -u root << EOF
CREATE DATABASE IF NOT EXISTS sglabdb;
CREATE USER IF NOT EXISTS 'tecnicatura'@'localhost' IDENTIFIED BY '1234';
GRANT ALL PRIVILEGES ON sglabdb.* TO 'tecnicatura'@'localhost';
FLUSH PRIVILEGES;
EOF
    mysql -u root sglabdb < "$DB_DIR/sglabdb.sql"
    echo "✅ Base de datos sglabdb importada"
fi

# 5. Configurar PHP para SGLAB
echo "Configurando PHP..."
cat > /etc/php/8.2/apache2/conf.d/sglab.ini << 'EOF'
memory_limit = 256M
upload_max_filesize = 64M
post_max_size = 64M
max_execution_time = 120
display_errors = Off
log_errors = On
error_log = /var/www/sglab/logs/php_errors.log
EOF

# 6. Configurar directorio para reportes TOML de Windows
echo "Configurando recepción de reportes Windows..."
mkdir -p /home/admin/PCInfo
chown admin:admin /home/admin/PCInfo

# Configurar SSH para conexión desde PCs Windows
mkdir -p /home/admin/.ssh
if [ ! -f "/home/admin/.ssh/id_rsa" ]; then
    sudo -u admin ssh-keygen -t rsa -b 4096 -f "/home/admin/.ssh/id_rsa" -N ""
fi
chmod 700 /home/admin/.ssh
chmod 600 /home/admin/.ssh/id_rsa
chown -R admin:admin /home/admin/.ssh

# 7. Configurar API endpoint para recibir diagnósticos Windows
echo "Configurando API para diagnósticos..."
cat > $PROJECT_DIR/api/receive_diagnostic.php << 'EOF'
<?php
// API para recibir diagnósticos TOML de PCs Windows
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents('php://input'), true);
    
    if (isset($data['toml_content'])) {
        $filename = "diagnostic_" . date('Y-m-d_His') . ".toml";
        file_put_contents("/home/admin/PCInfo/$filename", $data['toml_content']);
        echo json_encode(['status' => 'success', 'file' => $filename]);
    } else {
        http_response_code(400);
        echo json_encode(['status' => 'error', 'message' => 'No TOML content']);
    }
}
?>
EOF

# 8. Configurar respaldos automáticos (integrado con respaldo.sh)
echo "Configurando respaldos automáticos..."
if [ -f "$TESTS_DIR/respaldo.sh" ]; then
    chmod +x "$TESTS_DIR/respaldo.sh"
    # Agregar a crontab para respaldo diario a las 2 AM
    (crontab -l 2>/dev/null; echo "0 2 * * * $TESTS_DIR/respaldo.sh") | crontab -
fi

# 9. Configurar permisos
echo "Configurando permisos..."
chown -R www-data:www-data $PROJECT_DIR
chmod -R 755 $PROJECT_DIR/public
chmod 755 $SCRIPTS_DIR/*.ps1 2>/dev/null || true

# 10. Instalar dependencias para integración Windows
echo "Instalando herramientas de integración Windows..."
apt-get install -y openssh-server smbclient curl

# Configurar Samba para compartir archivos (opcional)
apt-get install -y samba
cat >> /etc/samba/smb.conf << EOF

[SGLAB-Reports]
    path = /home/admin/PCInfo
    available = yes
    valid users = admin
    read only = no
    browseable = yes
    public = no
    writable = yes
EOF

# Configurar contraseña Samba para admin
(echo "1234"; echo "1234") | smbpasswd -a admin
systemctl restart smbd nmbd

echo "=== Aprovisionamiento del servidor SGLAB completado ==="
echo "📊 Servidor web: http://$(hostname -I | awk '{print $1}')"
echo "📁 Reportes TOML: /home/admin/PCInfo/"
echo "🔑 SSH: admin@$(hostname -I | awk '{print $1}')"
echo "💾 Samba: \\\\$(hostname -I | awk '{print $1}')\\SGLAB-Reports"