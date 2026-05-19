/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.11-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: sglabdb
-- ------------------------------------------------------
-- Server version	10.11.11-MariaDB-0+deb12u1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `administrador`
--

DROP TABLE IF EXISTS `administrador`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `administrador` (
  `usuario` varchar(30) NOT NULL,
  `contrasena` varchar(255) NOT NULL,
  PRIMARY KEY (`usuario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `administrador`
--

LOCK TABLES `administrador` WRITE;
/*!40000 ALTER TABLE `administrador` DISABLE KEYS */;
/*!40000 ALTER TABLE `administrador` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `diagnostica`
--

DROP TABLE IF EXISTS `diagnostica`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `diagnostica` (
  `usuario_admin` varchar(30) NOT NULL,
  `nombre_pc` varchar(50) NOT NULL,
  PRIMARY KEY (`usuario_admin`,`nombre_pc`),
  KEY `nombre_pc` (`nombre_pc`),
  CONSTRAINT `diagnostica_ibfk_1` FOREIGN KEY (`usuario_admin`) REFERENCES `administrador` (`usuario`) ON DELETE CASCADE,
  CONSTRAINT `diagnostica_ibfk_2` FOREIGN KEY (`nombre_pc`) REFERENCES `pc` (`nombre_pc`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `diagnostica`
--

LOCK TABLES `diagnostica` WRITE;
/*!40000 ALTER TABLE `diagnostica` DISABLE KEYS */;
/*!40000 ALTER TABLE `diagnostica` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `estudiante`
--

DROP TABLE IF EXISTS `estudiante`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `estudiante` (
  `ci` int(11) NOT NULL,
  `fecha` date DEFAULT NULL,
  `hora` time DEFAULT NULL,
  `registro` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`ci`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `estudiante`
--

LOCK TABLES `estudiante` WRITE;
/*!40000 ALTER TABLE `estudiante` DISABLE KEYS */;
/*!40000 ALTER TABLE `estudiante` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formulario_registro_pc`
--

DROP TABLE IF EXISTS `formulario_registro_pc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `formulario_registro_pc` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `usuario_admin` varchar(30) DEFAULT NULL,
  `ci_estudiante` int(11) DEFAULT NULL,
  `nombre_pc` varchar(50) DEFAULT NULL,
  `estado_pc` varchar(20) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `usuario_admin` (`usuario_admin`),
  KEY `ci_estudiante` (`ci_estudiante`),
  KEY `nombre_pc` (`nombre_pc`),
  CONSTRAINT `formulario_registro_pc_ibfk_1` FOREIGN KEY (`usuario_admin`) REFERENCES `administrador` (`usuario`) ON DELETE SET NULL,
  CONSTRAINT `formulario_registro_pc_ibfk_2` FOREIGN KEY (`ci_estudiante`) REFERENCES `estudiante` (`ci`) ON DELETE SET NULL,
  CONSTRAINT `formulario_registro_pc_ibfk_3` FOREIGN KEY (`nombre_pc`) REFERENCES `pc` (`nombre_pc`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formulario_registro_pc`
--

LOCK TABLES `formulario_registro_pc` WRITE;
/*!40000 ALTER TABLE `formulario_registro_pc` DISABLE KEYS */;
/*!40000 ALTER TABLE `formulario_registro_pc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pc`
--

DROP TABLE IF EXISTS `pc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `pc` (
  `nombre_pc` varchar(50) NOT NULL,
  `estado` varchar(20) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  PRIMARY KEY (`nombre_pc`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pc`
--

LOCK TABLES `pc` WRITE;
/*!40000 ALTER TABLE `pc` DISABLE KEYS */;
/*!40000 ALTER TABLE `pc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usa`
--

DROP TABLE IF EXISTS `usa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `usa` (
  `ci_estudiante` int(11) NOT NULL,
  `nombre_pc` varchar(50) NOT NULL,
  PRIMARY KEY (`ci_estudiante`,`nombre_pc`),
  KEY `nombre_pc` (`nombre_pc`),
  CONSTRAINT `usa_ibfk_1` FOREIGN KEY (`ci_estudiante`) REFERENCES `estudiante` (`ci`) ON DELETE CASCADE,
  CONSTRAINT `usa_ibfk_2` FOREIGN KEY (`nombre_pc`) REFERENCES `pc` (`nombre_pc`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usa`
--

LOCK TABLES `usa` WRITE;
/*!40000 ALTER TABLE `usa` DISABLE KEYS */;
/*!40000 ALTER TABLE `usa` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-06-29 23:18:21
