#!/bin/bash

# Script de instalación automática LAMP para Debian
# Compatible con systemd - sin interacción

set -e  # Detener en caso de error

LOG_FILE="/var/log/usuarios_creados.txt"
exec > /var/log/setup.log 2>&1
set -x  # Debug para log

echo "Iniciando configuración del servidor LAMP..."

# 1. Actualizar el sistema
echo "Actualizando el sistema..."
apt-get update && apt-get upgrade -y

# 2. Instalar paquetes esenciales
echo "Instalando paquetes comunes..."
apt-get install -y curl wget git ufw sudo htop unzip net-tools software-properties-common

# 3. Instalar y configurar SSH
echo "Instalando servidor SSH..."
apt-get install -y openssh-server
systemctl enable ssh
systemctl start ssh

# 4. Configurar firewall (UFW)
echo "Configurando el firewall UFW..."
ufw allow OpenSSH
ufw allow http
ufw allow https
ufw --force enable

# 5. Crear usuarios: admin (sudo) y estudiante (normal)
if [ ! -w "/var/log" ]; then
    echo "Error: No tienes permisos para escribir en /var/log. Ejecuta como root."
    exit 1
fi

echo "Usuarios creados el $(date '+%Y-%m-%d %H:%M:%S'):" >> "$LOG_FILE"

# Usuario admin
if id "admin" &>/dev/null; then
    echo "El usuario admin ya existe, omitiendo creación." >> "$LOG_FILE"
else
    useradd -m -s /bin/bash admin
    echo "admin:1234" | chpasswd
    usermod -aG sudo admin
    echo "- admin (contraseña: 1234, con sudo)" >> "$LOG_FILE"
fi

# Usuario estudiante
if id "estudiante" &>/dev/null; then
    echo "El usuario estudiante ya existe, omitiendo creación." >> "$LOG_FILE"
else
    useradd -m -s /bin/bash estudiante
    echo "estudiante:4321" | chpasswd
    echo "- estudiante (contraseña: 4321, sin sudo)" >> "$LOG_FILE"
fi

echo "" >> "$LOG_FILE"

# 6. Instalar Apache
echo "Instalando servidor Apache..."
apt-get install -y apache2
systemctl enable apache2
systemctl start apache2

# 7. Instalar MariaDB (MySQL compatible)
echo "Instalando MariaDB Server..."
DEBIAN_FRONTEND=noninteractive apt-get install -y mariadb-server
systemctl enable mariadb
systemctl start mariadb

# 8. Instalar PHP y módulos comunes
echo "Instalando PHP y módulos recomendados..."
apt-get install -y php libapache2-mod-php php-mysql php-cli php-curl php-gd php-mbstring php-xml php-zip

# 9. Crear archivo info.php
echo "<?php phpinfo(); ?>" > /var/www/html/info.php
chown www-data:www-data /var/www/html/info.php

# 10. Reiniciar Apache para aplicar cambios
systemctl restart apache2

# 11. Limpieza
apt-get autoremove -y

echo "Instalación completada."
echo "Podés verificar PHP en http://TU_IP/info.php"

# Agregar mensaje al MOTD
echo "El script setup.sh se ejecutó correctamente el $(date '+%Y-%m-%d %H:%M:%S')" > /etc/motd

exit 0
