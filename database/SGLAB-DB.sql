-- MySQL dump 10.13  Distrib 8.0.42, for Win64 (x86_64)
--
-- Host: localhost    Database: gestion_laboratorios
-- ------------------------------------------------------
-- Server version	8.0.43

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `equipos`
--

DROP TABLE IF EXISTS `equipos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `equipos` (
  `serial` varchar(20) NOT NULL,
  `id_laboratorio` int NOT NULL,
  `hostname` varchar(20) DEFAULT NULL,
  `cpu` varchar(20) DEFAULT NULL,
  `ram` varchar(20) DEFAULT NULL,
  `disk_free` varchar(20) DEFAULT NULL,
  `disk_type` varchar(20) DEFAULT NULL,
  `ip` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`serial`),
  KEY `id_laboratorio` (`id_laboratorio`),
  CONSTRAINT `equipos_ibfk_1` FOREIGN KEY (`id_laboratorio`) REFERENCES `laboratorio` (`id_laboratorio`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `equipos`
--

LOCK TABLES `equipos` WRITE;
/*!40000 ALTER TABLE `equipos` DISABLE KEYS */;
INSERT INTO `equipos` VALUES ('DEF789012',6,'LAB6_PC1','Intel core i7','8GB','256GB','SSD','192.168.1.102');
/*!40000 ALTER TABLE `equipos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `laboratorio`
--

DROP TABLE IF EXISTS `laboratorio`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `laboratorio` (
  `id_laboratorio` int NOT NULL AUTO_INCREMENT,
  PRIMARY KEY (`id_laboratorio`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `laboratorio`
--

LOCK TABLES `laboratorio` WRITE;
/*!40000 ALTER TABLE `laboratorio` DISABLE KEYS */;
INSERT INTO `laboratorio` VALUES (1),(2),(3),(4),(5),(6);
/*!40000 ALTER TABLE `laboratorio` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `perifericos`
--

DROP TABLE IF EXISTS `perifericos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `perifericos` (
  `id_periferico` varchar(20) NOT NULL,
  `serial_equipo` varchar(20) DEFAULT NULL,
  `tipo` varchar(20) DEFAULT NULL,
  `descripcion` text,
  `activo` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id_periferico`),
  KEY `perifericos_ibfk_1` (`serial_equipo`),
  CONSTRAINT `perifericos_ibfk_1` FOREIGN KEY (`serial_equipo`) REFERENCES `equipos` (`serial`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `perifericos`
--

LOCK TABLES `perifericos` WRITE;
/*!40000 ALTER TABLE `perifericos` DISABLE KEYS */;
INSERT INTO `perifericos` VALUES ('1','DEF789012','Teclado','Teclado USB estándar',1),('2','DEF789012','Mouse','Mouse óptico USB',1);
/*!40000 ALTER TABLE `perifericos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `registro`
--

DROP TABLE IF EXISTS `registro`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `registro` (
  `fecha` datetime DEFAULT CURRENT_TIMESTAMP,
  `estado_pc` varchar(15) DEFAULT NULL,
  `descripcion` text,
  `id_usuario` int NOT NULL,
  `serial_equipo` varchar(15) DEFAULT NULL,
  KEY `id_usuario` (`id_usuario`),
  KEY `registro_ibfk_2` (`serial_equipo`),
  CONSTRAINT `registro_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `registro_ibfk_2` FOREIGN KEY (`serial_equipo`) REFERENCES `equipos` (`serial`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `registro`
--

LOCK TABLES `registro` WRITE;
/*!40000 ALTER TABLE `registro` DISABLE KEYS */;
INSERT INTO `registro` VALUES ('2025-09-23 00:00:00','roto','la intente usar pero no prendio',10,'DEF789012');
/*!40000 ALTER TABLE `registro` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `resumen_gestion_laboratorios`
--

DROP TABLE IF EXISTS `resumen_gestion_laboratorios`;
/*!50001 DROP VIEW IF EXISTS `resumen_gestion_laboratorios`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `resumen_gestion_laboratorios` AS SELECT 
 1 AS `fecha`,
 1 AS `estado_pc`,
 1 AS `descripcion_registro`,
 1 AS `usuario_nombre`,
 1 AS `usuario_rol`,
 1 AS `equipo_serial`,
 1 AS `equipo_hostname`,
 1 AS `equipo_cpu`,
 1 AS `equipo_ram`,
 1 AS `equipo_disk_free`,
 1 AS `equipo_disk_type`,
 1 AS `equipo_ip`,
 1 AS `id_laboratorio`,
 1 AS `total_perifericos`,
 1 AS `perifericos_activos`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `ci` int DEFAULT NULL,
  `nombre` varchar(10) DEFAULT NULL,
  `apellido` varchar(10) DEFAULT NULL,
  `email` varchar(30) DEFAULT NULL,
  `password` varchar(70) DEFAULT NULL,
  `rol` enum('administrador','administrativo','asistente','docente','estudante') DEFAULT NULL,
  `fecha_creacion` datetime DEFAULT CURRENT_TIMESTAMP,
  `fecha_modificacion` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `ci` (`ci`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (6,12345678,'aam','Apellido1','aam@example.com','5a63e75a6e7a09f1f2bbded46dd2acae2211c972f09f109c822cd7cc06db0db6','administrador','2025-09-22 04:57:13','2025-09-22 04:57:13'),(7,23456789,'admmaraivo','Apellido2','admmaraivo@example.com','3fb14b60d144c0c85deb4f01d8e8c95c46d301fe18d0cf3575931e488b0fda6f','administrativo','2025-09-22 04:57:13','2025-09-22 04:57:13'),(8,34567890,'aaaenie','Apellido3','aaaenie@example.com','7511d7e795929bc4f97ff62ef9779f55438e7e6ff984dadced3b0b8637c687b4','asistente','2025-09-22 04:57:13','2025-09-22 04:57:13'),(9,45678901,'ducene','Apellido4','ducene@example.com','5aac963295ac54126f1ae87e98fba8bf7c4dece5212b7db844efbfd189af1d08','docente','2025-09-22 04:57:13','2025-09-22 04:57:13'),(10,56789012,'caudanie','Apellido5','caudanie@example.com','c9391add1c2695e903be0a61ae93b225ab7c79189dad93165ccf35ac52215f2b','estudante','2025-09-22 04:57:13','2025-09-22 04:57:13');
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Final view structure for view `resumen_gestion_laboratorios`
--

/*!50001 DROP VIEW IF EXISTS `resumen_gestion_laboratorios`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `resumen_gestion_laboratorios` AS select `r`.`fecha` AS `fecha`,`r`.`estado_pc` AS `estado_pc`,`r`.`descripcion` AS `descripcion_registro`,`u`.`nombre` AS `usuario_nombre`,`u`.`rol` AS `usuario_rol`,`e`.`serial` AS `equipo_serial`,`e`.`hostname` AS `equipo_hostname`,`e`.`cpu` AS `equipo_cpu`,`e`.`ram` AS `equipo_ram`,`e`.`disk_free` AS `equipo_disk_free`,`e`.`disk_type` AS `equipo_disk_type`,`e`.`ip` AS `equipo_ip`,`l`.`id_laboratorio` AS `id_laboratorio`,count(`p`.`id_periferico`) AS `total_perifericos`,sum(`p`.`activo`) AS `perifericos_activos` from ((((`registro` `r` join `usuarios` `u` on((`r`.`id_usuario` = `u`.`id_usuario`))) join `equipos` `e` on((`r`.`serial_equipo` = `e`.`serial`))) join `laboratorio` `l` on((`e`.`id_laboratorio` = `l`.`id_laboratorio`))) left join `perifericos` `p` on((`e`.`serial` = `p`.`serial_equipo`))) group by `r`.`fecha`,`r`.`estado_pc`,`r`.`descripcion`,`u`.`nombre`,`u`.`rol`,`e`.`serial`,`e`.`hostname`,`e`.`cpu`,`e`.`ram`,`e`.`disk_free`,`e`.`disk_type`,`e`.`ip`,`l`.`id_laboratorio` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-10-02 10:26:23
