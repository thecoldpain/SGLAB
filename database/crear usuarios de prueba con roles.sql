ALTER TABLE Usuarios MODIFY COLUMN rol ENUM('administrador', 'administrativousuariosusuarios', 'asistente', 'docente', 'estudante');
INSERT INTO Usuarios (ci, nombre, apellido, email, password, rol) VALUES
('12345678', 'aam', 'Apellido1', 'aam@example.com', SHA2('contraseña1', 256), 'administrador'),
('23456789', 'admmaraivo', 'Apellido2', 'admmaraivo@example.com', SHA2('contraseña2', 256), 'administrativo'),
('34567890', 'aaaenie', 'Apellido3', 'aaaenie@example.com', SHA2('contraseña3', 256), 'asistente'),
('45678901', 'ducene', 'Apellido4', 'ducene@example.com', SHA2('contraseña4', 256), 'docente'),
('56789012', 'caudanie', 'Apellido5', 'caudanie@example.com', SHA2('contraseña5', 256), 'estudante');
SELECT id_usuario, ci, nombre, apellido, email, rol FROM Usuarios;
