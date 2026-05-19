# 📘 Manual de Usuario para el proyecto SGLAB

Este manual incluye:

- La configuración del respaldo automático de base de datos.
- La instalación del entorno web en Debian.
- Las funciones y estructura de la página web.
- La ejecución de scripts automatizados en Windows.
- La configuración de dependencias PHP con Composer.

---

## 📦 1. Respaldo Automático de la Base de Datos

### 🔧 1.1 Dar permisos al script

Asegurarse de que el script tenga permisos de ejecución:

```bash
chmod +x /home/tu_usuario/backups/respaldo.sh
```

> 🔁 Reemplazá `/home/tu_usuario/backups/respaldo.sh` con la ruta correcta según tu sistema.

### ⏱ 1.2 Configurar crontab

Editar el archivo crontab:

```bash
crontab -e
```

Agregar al final la siguiente línea para programar el respaldo diario a las 3:00 AM:

```bash
0 3 * * * /home/tu_usuario/backups/respaldo.sh
```

> 🕒 `0 3 * * *` indica que se ejecuta a las 3:00 AM todos los días.

### 🧪 1.3 Probar el respaldo manualmente

Ejecutar:

```bash
/home/tu_usuario/backups/respaldo.sh
```

Verificar que se haya generado:

```bash
ls -lh /home/tu_usuario/backups
```

### 📁 1.4 Ubicación del respaldo

Los archivos `.sql` generados por el script se guardan en:

```
/home/tu_usuario/backups
```

> 🗃️ Asegurate de tener suficiente espacio y permisos de escritura en ese directorio.

---

## 🌐 2. Documentación de la Página Web

### ⚙️ 2.1 Funcionalidad y acceso

- La página web se accede desde: `http://localhost/~tc1/`
- Conexión a base de datos mediante `conexiondb.php` con PDO y MySQL.

### 🔐 2.2 Roles de acceso

- **Administrador**  
  - Usuario: `admin`  
  - Contraseña: `1234`

- **Estudiante**  
  - Ingresa su cédula.  
  - Recibe un mensaje de bienvenida.  
  - Accede a un formulario para reportar el estado de su PC.

### 🗂 2.3 Validación con archivos TOML

- Se utilizan archivos `.toml` como base de datos ligera para validar credenciales.
- Evitan el uso de una base de datos tradicional para autenticación.

---

## 🖥️ 3. Scripts en Windows

### 💾 3.0 Ubicación de los scripts

Los scripts PowerShell están almacenados en:

```
C:/scripts/
```

> 🗂 Asegurate de que esta carpeta exista en todas las máquinas del laboratorio.

### 🛠 3.1 Script de diagnóstico (`diagnostico_pc.ps1`)

- Ubicación: `C:/scripts/diagnostico_pc.ps1`
- Ejecutado automáticamente al iniciar sesión mediante un archivo `.bat`:

```bat
powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -File "C:\scripts\diagnostico_pc.ps1"
```

> ✏️ Las rutas pueden modificarse en las variables al inicio del script.

### 🚀 3.2 Ejecución automática en inicio de Windows

Colocar el `.bat` en:

```
C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp
```

> 📁 Esta carpeta puede estar oculta. Activá "Elementos ocultos" en el Explorador de Archivos.

### 📤 3.3 Script de subida al servidor (`subir-toml.ps1`)

- Sube el archivo `.toml` automáticamente vía SCP.
- Usa autenticación SSH con clave privada (`id_rsa`).
- Datos de conexión:
  - Usuario: `admin`
  - Ruta remota: `/home/admin/LAB6`

### 📁 3.4 Ubicación del archivo TOML generado

El script `diagnostico_pc.ps1` guarda el resultado del diagnóstico en:

```
C:/PCinfo/
```

> 📄 Este archivo `.toml` es el que luego se transfiere al servidor mediante `subir-toml.ps1`.

---

## 🧰 4. Instalación del Entorno Web en Debian

### 📄 4.1 Script de instalación (`setup.sh`)

Automatiza la instalación de:

- Apache2
- PHP (configurable)
- MariaDB o MySQL
- Módulos PHP necesarios (`pdo_mysql`, `mysqli`, `mbstring`, etc.)
- Habilitación de servicios al arranque
- Configuración opcional de base de datos y usuarios

### ▶️ 4.2 Cómo usar el script

1. Dar permisos de ejecución:

   ```bash
   chmod +x setup.sh
   ```

2. Ejecutar con privilegios:

   ```bash
   sudo ./setup.sh
   ```

> ⚠️ Recomendado revisar el script antes de ejecutar (por ejemplo: usuario, contraseña, versión de PHP).

---

### 🔄 4.3 Ejecución automática con systemd

El script `setup.sh` está preparado para ejecutarse automáticamente al iniciar el sistema a través de un servicio `systemd`.

#### 📝 Archivo de servicio: `sglab-setup.service`

Este servicio se instala en:

```
/etc/systemd/system/sglab-setup.service
```

#### 📄 Contenido del archivo de unidad

```ini
[Unit]
Description=Instalador automático del entorno web SGLAB
After=network.target

[Service]
Type=oneshot
ExecStart=/opt/SGLAB/setup.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
```

> ⚠️ Asegurate de que `setup.sh` esté en `/opt/SGLAB/` o modifica `ExecStart=` según corresponda.

#### 🛠 Pasos para activarlo

```bash
sudo nano /etc/systemd/system/sglab-setup.service
sudo chmod +x /opt/SGLAB/setup.sh
sudo systemctl daemon-reexec
sudo systemctl daemon-reload
sudo systemctl enable sglab-setup.service
```

#### 🧪 Verificar y probar

```bash
sudo systemctl start sglab-setup.service
sudo systemctl status sglab-setup.service
```

#### 🚫 Desactivar el servicio (opcional)

```bash
sudo systemctl disable --now sglab-setup.service
sudo rm /etc/systemd/system/sglab-setup.service
```

> 🛡️ Recomendado agregar validaciones dentro de `setup.sh` para evitar reinstalación si ya está todo configurado.

---

## 🔐 5. Configuración de Claves SSH y Usuarios

### 🧾 5.1 Generar claves SSH

```bash
ssh-keygen -t rsa -b 4096
ssh-copy-id usuario@ip_del_servidor
ssh usuario@ip_del_servidor
```

### 👥 5.2 Configuración de usuarios

Crear usuarios en Debian con permisos adecuados para correr scripts o administrar servicios.

---

## 🔄 6. Administración de Servicios

```bash
sudo systemctl start nombre_servicio
sudo systemctl stop nombre_servicio
sudo systemctl restart nombre_servicio
sudo systemctl status nombre_servicio
```

### 📋 Ejemplos

```bash
sudo systemctl restart apache2
sudo systemctl status mariadb
```

### 🪵 Logs útiles

- Apache: `/var/log/apache2/error.log`
- MariaDB: `/var/log/mysql/error.log` o `/var/log/mariadb/mariadb.log`

---

## 🧩 7. Instalación de Dependencias PHP con Composer

### 🛠 7.1 Instalar Composer

```bash
sudo apt install curl php-cli php-mbstring git unzip
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer
```

### 📂 7.2 Estructura del Proyecto

```
📦 SGLAB
├── api/               # Endpoints PHP
├── database/          # Esquema SQL
├── docs/              # Documentación
├── public/            # Archivos web
│   ├── css/
│   ├── js/
│   └── index.html
├── scripts/           # Scripts de diagnóstico y subida
├── tests/             # Pruebas automatizadas
└── README.md
```

> 📌 La carpeta `public/` debe configurarse como `DocumentRoot` en Apache.

---

## 📝 8. Notas Finales

- Las rutas fueron probadas en entornos locales; pueden requerir ajustes en el laboratorio.
- El proyecto es modular y puede adaptarse según las necesidades de la institución.
