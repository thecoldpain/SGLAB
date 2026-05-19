CREATE USER IF NOT EXISTS 'aam'@'localhost' IDENTIFIED BY 'clave_aam';
CREATE USER IF NOT EXISTS 'admmaraivo'@'localhost' IDENTIFIED BY 'clave_admmaraivo';
CREATE USER IF NOT EXISTS 'aaaenie'@'localhost' IDENTIFIED BY 'clave_aaaenie';
CREATE USER IF NOT EXISTS 'ducene'@'localhost' IDENTIFIED BY 'clave_ducene';
CREATE USER IF NOT EXISTS 'caudanie'@'localhost' IDENTIFIED BY 'clave_caudanie';

/*Asigno los permisos según sus roles*/
GRANT ALL PRIVILEGES ON gestion_laboratorios.* TO 'aam'@'localhost';  -- Admin
GRANT SELECT, INSERT, UPDATE, DELETE ON gestion_laboratorios.* TO 'admmaraivo'@'localhost';  -- Administrativo
GRANT SELECT, INSERT, UPDATE, DELETE ON gestion_laboratorios.Equipos TO 'aaaenie'@'localhost';  -- Asistente
GRANT SELECT, INSERT, UPDATE, DELETE ON gestion_laboratorios.Perifericos TO 'aaaenie'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON gestion_laboratorios.Registro TO 'aaaenie'@'localhost';
GRANT SELECT, INSERT, UPDATE ON gestion_laboratorios.* TO 'ducene'@'localhost';  -- Docente
GRANT INSERT ON gestion_laboratorios.Registro TO 'caudanie'@'localhost';  -- Estudiante