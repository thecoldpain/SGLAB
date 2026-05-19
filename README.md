# Sistema de Gestión de Laboratorios - SGLAB 
  ------Grupo 5 : TX (Techsys xtreme)-------
idea del proyecto: 
Sistema para registro y gestión del estado de equipos en laboratorios informáticos, con módulos para estudiantes y administradores.

descripcion: este es un proyecto echo con el fin de cumplir ciertos practicos para las materias relacionadas al proyecto y luego con el fin de llevar a cabo un proyecto de aprobacion de una tecnicatura en redes y software de UTU-ITI. Techsys-Xtreme como equipo llevara a cabo este desarrollo. (segundo semestre).

aclaracion de utilidad del documento: este documento sirve como guia de la estructura de archivos representada en el repositorio y intenta explicar el setup de este proyecto y menciona algunos requierimientos base de este , para mas documentacion y informacion detallada ver en docs donde hay varios tipos de documentacion del proyecto. y para ver desarrollo de las tareas relacionadas al proyecto revisar el proyecto con estado on track vinculado a este repositorio en donde se pueden ver : burndown chart, tablero kanban con todos los detalles y estados de las tareas asignadas, y gant del proyecto con las iteraciones detalladas.
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--este proyecto de gestion de laboratorio cuenta con las ultimas funciones actualizadas: - 2FA - panel de docente - manejo de sesiones de forma funcional y se trabaja para integrar migracion de base de datos con vista y uso de contenedores (docker-compose)--

notas de ultima version : por fallas en la integracion de la ya creada base de datos y ajuste a los contenedores del ya instalado docker-compose con sus servicios y la definicion del host de docker esta version aun maneja los datos por medio de toml's .

 funciones desarrolladas y/o mejoradas en las ultimas iteraciones antes de esta version : -logins de admin y docente, mejora de inicio de alumno y integracion de botones a logins de docente y admin, desarrollo y logro de funcionalidad de registro pc y registro estudiante incluyendo funcion de muestreo de alumnos ya cargados , logro de conexiondb y funcionamiento de filtrado y muestra de reportes de estado de pc, integracion de docente en config.toml luego config.env y mas issues detallados en kanban y que se pueden visualizar en burndown chart. 
## 📌 Requerimientos Clave

### 🎯 Requerimientos Funcionales (RF)

1. **Registro Estudiantil**
   - Formulario para reportar estado de equipos (N/S, Nombre, Estado, Descripción)
   - Validación de C.I. (8 dígitos)
   - Registro automático de fecha/hora

2. **Panel Administrativo**
   - Visualización de registros filtrables por fecha/ultimo/estado
   - registro de estados manualmente / importado de pcs
   - importacion de estudiantes

3. **Diagnóstico de Equipos**
   - Script PowerShell para recolectar datos técnicos
   - Tarea programada para diagnóstico automático

### 🛡️ Requerimientos No Funcionales (RNF)

1. **Usabilidad**
   - Interfaz intuitiva (<3 clics para acciones principales)
   - Tiempo respuesta <2s

2. **Seguridad**
   - Autenticación con bcrypt
   - Protección contra inyección SQL (consutas preparadas)
   - Validación cliente/servidor

3. **Compatibilidad**
   - Soporte para Chrome, Edge, Firefox
   - Diseño responsive

## 🛠️ Instalación

1. **Requisitos:*
   - Servidor en Linux (debian 12)
   - Apache 2 + PHP 8.2 + MySQL 8.0
   - PowerShell (para scripts).

2. **Configuración Inicial:**

# Clonar repositorio
git clone https://github.com/utu-iti/SGLAB-Grupo5-TX.git
cd SGLAB-Grupo5-TX

# Configurar base de datos:
mysql -u root -p < database/sglabdb.sql

## Para probar la conexión con el host desde otra consola/equipo (ping y ssh):
**
(ejemplo) desde windows:
//estando en c:\ : - ejecutar: notepad Windows/System32/drivers/etc/hosts
//abre el archivo con los hosts registrados.
//agregar al final : 
-192.168.1.89    dbserv.SGLAB-Grupo5-TX dbserv //el ip puede cambiar si el protocolo ip que se esta usando es dhcp
-ejecutar: ssh admin@dbserv 
-ejecutar ping dbserv


```bash
📂 Estructura de Directorios/archivos
SGLAB-Grupo5-tx-main/
├── api/
│   ├── vendor/
│     ├── bin/
│       └── var-dump-server
│     ├── symfony/
│       ├── deprecation-contracts/
│       ├── polyfill-mbstring/
│       ├── var-dumper/
│     ├── yosymfony/
│       ├── parser-utils/
│       ├── toml/
│     ├── autoload.php
│     ├── includes/
│       └── GoogleAuthenticator.php
│   ├── activar_2fa
│   ├── admin.toml
│   ├── archivos-importados.php
│   ├── cedulas.php
│   ├── cedulas.toml
│   ├── composer.json
│   ├── composer.lock
│   ├── conexiondb.php
│   ├── config.env
│   ├── config.toml
│   ├── filtrar-reportes.php
│   ├── gestion_2fa
│   ├── Google2FA.php
│   ├── info.php
│   ├── listar-estudiantes.php
│   ├── logout-admin-index.php
│   ├── logout-admin-login
│   ├── logout-teacher.php
│   ├── logout-to-admin-panel.php
│   ├── logout-to-teacher-panel.php
│   ├── pcs.toml
│   ├── procesar.php
│   ├── registrar-estudiantes.php
│   ├── registropc.php
│   ├── reportes.csv
│   ├── validar.php
│   ├── validar-teacher.php
│   ├── validar-cedula.php
│   ├── verificar_2fa_login.php
│   ├── .gitkeep
│   └── .gitignore
├── database/
│   ├── .gitignore
│   ├── .gitkeep
│   ├── asignacion de permisos a usuarios.sql
│   ├── cedulas.txt
│   ├── crear usuarios de prueba con roles.sql
│   ├── DER.png
│   ├── script sql crear base de datos y tablas.sql
│   ├── script vista general gestion_laboratorio.sql
│   └── sglabdb.sql
│   ├── SGLAB-DB.sql
├── docs/
│   ├── capturas de pruebas/
│     └── 1.conexion correcta al servidor - proceso verificar directorio para diagnosticos en servidor.png
│     └── 2.proceso subir archivo a servidor.png
│     └── 3.diagnostico subido al servidor.png
│     └── 4.archivo subido y verificado en servidor - proceso procesar archivo por spawn y hacer respaldo.png
│     └── 5.respaldo de diagnostico guardado en backup.png
│   ├── .gitkeep
│   ├── actualizacion de DIAGRAMA DE IMPLEMENTACION GRUPO 5.drawio
│   ├── asignacion de permisos a usuarios DCL.png
│   ├── casos de uso_login-cambio de contraseña admin.drawio
│   ├── casos de uso_login-caso de uso_login admin.drawio
│   ├── casos de uso_login-caso de uso_login estudiante.drawio
│   ├── casos de uso_login-registro_importacion de estudiantes.drawio
│   ├── chart burndown principal.png
│   ├── chart burndown.png
│   ├── claves primarias y foraneas identificadas- y cardinalidades principales explicadas.png
│   ├── conexion entre archivos.txt
│   ├── definicion de roles.png
│   ├── DER.png
│   ├── DER_sem_2_todos_los_usuarios_v2(como esta por pajares).png
│   ├── DER_sem_2_v2.dia
│   ├── Diagr Casos de Uso(SGLAB)-Estudiante.png
│   ├── Diagr Casos de Uso(SGLAB)-PC.drawio
│   ├── Diagr Casos de Uso(SGKAB)-Visualizacion.drawio
│   ├── diagr dominio.png
│   ├── config.diagrama de base de datos captura.png
│   ├── diagrama de clases a mano.jpg
│   ├── diagrama de red -,mapa topologico.png
│   ├── diagrama de red - mapa topologico 2.jpg
│   ├── entidades principales.png
│   ├── estructuras de archivos.txt
│   ├── Estudio de Requisitos de Software(ESRE).docx
│   ├── estudio de requisitos de software.1.1 1.2 1.3 y 1.4 final.html
│   ├── Manual_usuario.md
│   ├── mostrando tablas creadas.png
│   ├── Practico 1 Obligatorio Redes MS-2.html
│   ├── primer Diagrama de Casos de Uso.png
│   ├── Requisitos de Software 830_9126.html
│   ├── restricciones no estructurales 2, perifericos y laboratorio relacionado a equipos y el registro.png
│   ├── restricciones no estructurales-entidades principales.png
│   ├── roles y usuarios gestion_laboratorios.png
│   ├── scripts para probar servicios.txt
│   ├── SQL-data definition langage(DDL).png
│   ├── SQL-data manipulation language(DML).png
│   └──usuarios creados con sus roles.png
├── public/
│   ├── css/
│     └── .gitkeep
│     └── custom-index.css
│     └── estilos.css
│     └── login-admin.css 
│   ├── js/
│     └── .gitkeep
│     └── cargar-cedulas.js 
│   ├── .gitkeep
│   ├── estados-pcs.html
│   ├── filtrar-reportes-pcs.html
│   ├── importar-estudiantes.html
│   ├── importar-registrar-pcs.html
│   ├── index.html
│   ├── login-admin.html
│   ├── login-teacher.html
│   ├── panel-registros.html
│   └── panel-teacher.html
├── scripts/
│   ├── .gitkeep
│   ├── diagnostico_pc.ps1
│   └── subir-toml.ps1
├── tests/
│   ├── .gitkeep
│   ├── diagnostico.bat
│   ├── respaldo.sh
│   ├── provisioner.sh
│   ├── spawn.sh
│   └── setup.sh
├── respaldo/
│   ├── PCInfo
│    └──  2025-08-14-08-HELLRAZER-LAPTO-Exito.toml
│    └──  2025-08-18-09-HELLRAZER-LAPTO-Exito.toml
│    └──  2025-09-02-05-HELLRAZER-LAPTO-Exito.toml
│    └──  2025-09-29-05-HELLRAZER-LAPTO-Exito.toml
│    └──  2025-09-29-06-HELLRAZER-LAPTO-Exito.toml
│    └──  subir_archivos.log
│   ├── Backup
│    └── 2025-09-30-07-HELLRAZER-LAPTO-Exito.toml
│    └── 2025-11-09-01-HELLRAZER-LAPTO-Exito.toml
│    └── 2025-11-09-05-HELLRAZER-LAPTO-Exito.toml
│    └── 2025-11-09-06-HELLRAZER-LAPTO-Exito.toml
│    └── 2025-11-10-08-HELLRAZER-LAPTO-Exito.toml
│    └── 2025-11-10-08-HELLRAZER-LAPTO-Fallo.toml
└── README.md
└── SECURITY.md
└── docker-compose.yaml
└── history_admin.txt
