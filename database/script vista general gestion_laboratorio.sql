USE gestion_laboratorios;
CREATE VIEW resumen_gestion_laboratorios AS
SELECT 
    r.fecha,r.estado_pc,r.descripcion as descripcion_registro, u.nombre as usuario_nombre, u.rol as usuario_rol, e.serial as equipo_serial, e.hostname as equipo_hostname, e.cpu as equipo_cpu,
    e.ram as equipo_ram, e.disk_free as equipo_disk_free, e.disk_type as equipo_disk_type, e.ip as equipo_ip, l.id_laboratorio,
    COUNT(p.id_periferico) as total_perifericos,
    SUM(p.activo) as perifericos_activos
FROM 
    registro r
    INNER JOIN usuarios u ON r.id_usuario = u.id_usuario
    INNER JOIN equipos e ON r.serial_equipo = e.serial
    INNER JOIN laboratorio l ON e.id_laboratorio = l.id_laboratorio
    LEFT JOIN perifericos p ON e.serial = p.serial_equipo
GROUP BY 
    r.fecha, r.estado_pc, r.descripcion, u.nombre, u.rol, e.serial, e.hostname, e.cpu, e.ram, e.disk_free, e.disk_type, e.ip, l.id_laboratorio;