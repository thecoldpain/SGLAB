/* CONSULTAS SQL - SISTEMA GESTIÓN LABORATORIOS
 Base de datos: gestion_laboratorios:

 1. CONSULTAS DE AUTENTICACIÓN:
 Consulta 1: Login de usuario*/
SELECT id_usuario, nombre, apellido, rol FROM Usuarios 
WHERE email = ? AND password = SHA2(?, 256);

/*obtener todos los usuarios con sus roles*/
SELECT id_usuario, nombre, apellido, email, rol, fecha_creacion 
FROM Usuarios 
ORDER BY rol, nombre;

/* 2. CONSULTAS DE REGISTROS
 Consulta 2: Insertar nuevo registro*/
INSERT INTO Registro (fecha, estado_pc, descripcion, id_usuario, serial_equipo) 
VALUES (NOW(), ?, ?, ?, ?);

/* 3. CONSULTAS para gestion:
 Consulta 3: Ver registros recientes*/
SELECT r.fecha, r.estado_pc, r.descripcion, u.nombre, e.hostname 
FROM Registro r 
JOIN Usuarios u ON r.id_usuario = u.id_usuario 
JOIN Equipos e ON r.serial_equipo = e.serial 
ORDER BY r.fecha DESC 
LIMIT 10;

/*-- Consulta 4: Equipos por laboratorio con su estado más reciente(asistente/docente): */
SELECT e.serial, e.hostname, e.cpu, e.ram, l.id_laboratorio,
       (SELECT r.estado_pc FROM Registro r 
        WHERE r.serial_equipo = e.serial 
        ORDER BY r.fecha DESC LIMIT 1) as ultimo_estado
FROM Equipos e 
JOIN Laboratorio l ON e.id_laboratorio = l.id_laboratorio 
WHERE l.id_laboratorio = 6;

/* Consulta 5: Periféricos por equipo*/
SELECT e.hostname, p.tipo, p.descripcion, p.activo 
FROM Perifericos p 
JOIN Equipos e ON p.serial_equipo = e.serial 
WHERE e.serial = 'LAB6_PC1';

/* consultas para administracion:
 Consulta 6: Resumen general del sistema*/
SELECT 
    (SELECT COUNT(*) FROM Laboratorio) as total_laboratorios,
    (SELECT COUNT(*) FROM Equipos) as total_equipos,
    (SELECT COUNT(*) FROM Usuarios) as total_usuarios,
    (SELECT COUNT(*) FROM Registro WHERE DATE(fecha) = CURDATE()) as registros_hoy;
    
    