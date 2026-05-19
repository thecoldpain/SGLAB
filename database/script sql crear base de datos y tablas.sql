CREATE DATABASE gestion_laboratorios;
USE gestion_laboratorios;

CREATE TABLE Laboratorio (
    id_laboratorio INT AUTO_INCREMENT PRIMARY KEY
);

CREATE TABLE Equipos (
    serial VARCHAR(20) PRIMARY KEY,
    id_laboratorio INT NOT NULL,
    hostname VARCHAR(20),
    cpu VARCHAR(20),
    ram VARCHAR(20),
    disk_free INT,
    disk_type VARCHAR(20),
    ip INT,
    FOREIGN KEY (id_laboratorio) REFERENCES Laboratorio(id_laboratorio)
);

CREATE TABLE Usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    ci INT UNIQUE NOT NULL,
    nombre VARCHAR(20) NOT NULL,
    apellido VARCHAR(20) NOT NULL,
    email VARCHAR(20) UNIQUE NOT NULL,
    password VARCHAR(20) NOT NULL,
    rol ENUM('estudiante', 'docente', 'asistente', 'administrativo') NOT NULL,
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    fecha_modificacion DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE Perifericos (
    id_periferico INT AUTO_INCREMENT PRIMARY KEY,
    serial_equipo VARCHAR(20) NOT NULL,
    tipo VARCHAR(20) NOT NULL,
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (serial_equipo) REFERENCES Equipos(serial)
);

CREATE TABLE Registro (
    fecha DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado_pc VARCHAR(20) NOT NULL,
    descripcion TEXT,
    id_usuario INT NOT NULL,
    serial_equipo VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario),
    FOREIGN KEY (serial_equipo) REFERENCES Equipos(serial)
);
