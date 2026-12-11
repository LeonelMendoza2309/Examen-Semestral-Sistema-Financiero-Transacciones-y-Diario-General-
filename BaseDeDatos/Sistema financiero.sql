CREATE DATABASE  IF NOT EXISTS `sistema_financiero` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `sistema_financiero`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: sistema_financiero
-- ------------------------------------------------------
-- Server version	8.0.46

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
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `table_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `record_id` int NOT NULL,
  `action` enum('INSERT','UPDATE','DELETE','AUTHORIZE','ANULAR') COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `valores_anteriores` json DEFAULT NULL,
  `valores_nuevos` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_audit_user` (`user_id`),
  CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
INSERT INTO `audit_logs` VALUES (1,'informes',1,'INSERT',2,'2026-12-11 04:27:27','::1',NULL,'{\"Tipo\": \"Balance general\", \"Estado\": \"Pendiente\", \"FechaDesde\": \"2026-01-01\", \"FechaHasta\": \"2026-12-10\", \"HashContenido\": \"b81014660afe85ff6809427c4646890fd97cc79e929b0ef088f31472847e8c1ffb5b6134c946dcb9e08e4228d29de6a86b7385d6a6008b259a25de168f854056\"}'),(2,'informes',1,'AUTHORIZE',3,'2026-12-11 04:32:01','::1','{\"Estado\": \"Pendiente\"}','{\"Estado\": \"Autorizado\", \"AutorizadoPor\": 3, \"HashContenido\": \"b81014660afe85ff6809427c4646890fd97cc79e929b0ef088f31472847e8c1ffb5b6134c946dcb9e08e4228d29de6a86b7385d6a6008b259a25de168f854056\", \"HuellaCertificado\": \"6ce4f14524b36b09d8eb75c4cf1056956fe7349d13a169a38505b080da80ad5b\"}'),(3,'usuarios',4,'INSERT',1,'2026-12-11 04:59:40','::1',NULL,'{\"Id\": 4, \"Roles\": \"Administrador\", \"Correo\": \"ibe@lab.com\", \"Estado\": true, \"Nombre\": \"ibe\", \"Usuario\": \"ibe\"}'),(4,'cuentas',23,'INSERT',2,'2026-12-11 05:13:50','::1',NULL,'{\"Id\": 23, \"Clase\": 1, \"Codigo\": \"1202\", \"Estado\": true, \"Nombre\": \"caja2\", \"Naturaleza\": \"Deudora\"}'),(5,'cuentas',24,'INSERT',2,'2026-12-11 05:24:58','::1',NULL,'{\"Id\": 24, \"Clase\": 1, \"Codigo\": \"1203\", \"Estado\": true, \"Nombre\": \"caja3\", \"Naturaleza\": \"Deudora\"}'),(6,'informes',2,'INSERT',2,'2026-12-11 05:25:30','::1',NULL,'{\"Tipo\": \"Diario general\", \"Estado\": \"Pendiente\", \"FechaDesde\": \"2026-01-01\", \"FechaHasta\": \"2026-12-11\", \"HashContenido\": \"4076bf460502363e73928916e7b6a9de12cf8f0a59bd5d52a408a392c7ef38e7485879896518ec432097b2ab0ea597e80440f71d79ea88fecd6f1067ceaaad48\"}'),(7,'informes',2,'AUTHORIZE',3,'2026-12-11 05:26:24','::1','{\"Estado\": \"Pendiente\"}','{\"Estado\": \"Autorizado\", \"AutorizadoPor\": 3, \"HashContenido\": \"4076bf460502363e73928916e7b6a9de12cf8f0a59bd5d52a408a392c7ef38e7485879896518ec432097b2ab0ea597e80440f71d79ea88fecd6f1067ceaaad48\", \"HuellaCertificado\": \"6ce4f14524b36b09d8eb75c4cf1056956fe7349d13a169a38505b080da80ad5b\"}');
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_no_update` BEFORE UPDATE ON `audit_logs` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La bitacora de auditoria no se puede modificar';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_audit_no_delete` BEFORE DELETE ON `audit_logs` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La bitacora de auditoria no se puede eliminar';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `cuentas`
--

DROP TABLE IF EXISTS `cuentas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cuentas` (
  `id` int NOT NULL AUTO_INCREMENT,
  `codigo` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clase` tinyint NOT NULL,
  `naturaleza` enum('Deudora','Acreedora') COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` tinyint(1) NOT NULL DEFAULT '1',
  `registrado_por` int NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `codigo` (`codigo`),
  KEY `fk_cuentas_registrado_por` (`registrado_por`),
  CONSTRAINT `fk_cuentas_registrado_por` FOREIGN KEY (`registrado_por`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `chk_cuentas_clase` CHECK ((`clase` between 1 and 7))
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cuentas`
--

LOCK TABLES `cuentas` WRITE;
/*!40000 ALTER TABLE `cuentas` DISABLE KEYS */;
INSERT INTO `cuentas` VALUES (1,'1101','Caja',1,'Deudora',1,1,'2026-12-10 22:59:13'),(2,'2101','Cuentas por pagar',2,'Acreedora',1,1,'2026-12-10 22:59:13'),(3,'3101','Capital social',3,'Acreedora',1,1,'2026-12-10 22:59:13'),(4,'4101','Ventas',4,'Acreedora',1,1,'2026-12-10 22:59:13'),(5,'5101','Costo de ventas',5,'Deudora',1,1,'2026-12-10 22:59:13'),(6,'6101','Gastos administrativos',6,'Deudora',1,1,'2026-12-10 22:59:13'),(8,'1102','Bancos',1,'Deudora',1,1,'2026-12-10 22:59:14'),(9,'1103','Cuentas por cobrar',1,'Deudora',1,1,'2026-12-10 22:59:14'),(10,'1104','Inventario de mercancÃ­a',1,'Deudora',1,1,'2026-12-10 22:59:14'),(11,'1201','Equipo de oficina',1,'Deudora',1,1,'2026-12-10 22:59:14'),(12,'2102','PrÃ©stamos por pagar',2,'Acreedora',1,1,'2026-12-10 22:59:14'),(13,'4102','Ingresos por servicios',4,'Acreedora',1,1,'2026-12-10 22:59:14'),(14,'6102','Salarios',6,'Deudora',1,1,'2026-12-10 22:59:14'),(15,'6103','Alquiler',6,'Deudora',1,1,'2026-12-10 22:59:14'),(16,'6104','Servicios pÃºblicos',6,'Deudora',1,1,'2026-12-10 22:59:14'),(17,'6105','PapelerÃ­a y Ãºtiles',6,'Deudora',1,1,'2026-12-10 22:59:14'),(23,'1202','caja2',1,'Deudora',1,2,'2026-12-11 00:13:50'),(24,'1203','caja3',1,'Deudora',1,2,'2026-12-11 00:24:58');
/*!40000 ALTER TABLE `cuentas` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_cuentas_no_delete` BEFORE DELETE ON `cuentas` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar cuentas; solo desactivarlas';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `detalle_transaccion`
--

DROP TABLE IF EXISTS `detalle_transaccion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `detalle_transaccion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_transaccion` int NOT NULL,
  `id_cuenta` int NOT NULL,
  `debe` decimal(14,2) NOT NULL DEFAULT '0.00',
  `haber` decimal(14,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  KEY `fk_detalle_transaccion` (`id_transaccion`),
  KEY `fk_detalle_cuenta` (`id_cuenta`),
  CONSTRAINT `fk_detalle_cuenta` FOREIGN KEY (`id_cuenta`) REFERENCES `cuentas` (`id`),
  CONSTRAINT `fk_detalle_transaccion` FOREIGN KEY (`id_transaccion`) REFERENCES `transacciones` (`id`),
  CONSTRAINT `chk_detalle_valores` CHECK (((`debe` >= 0) and (`haber` >= 0) and ((`debe` <> 0) or (`haber` <> 0)) and ((`debe` <= 0) or (`haber` <= 0))))
) ENGINE=InnoDB AUTO_INCREMENT=256 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detalle_transaccion`
--

LOCK TABLES `detalle_transaccion` WRITE;
/*!40000 ALTER TABLE `detalle_transaccion` DISABLE KEYS */;
INSERT INTO `detalle_transaccion` VALUES (1,1,1,50000.00,0.00),(2,1,3,0.00,50000.00),(3,2,8,30000.00,0.00),(4,2,3,0.00,30000.00),(5,3,11,4500.00,0.00),(6,3,8,0.00,4500.00),(7,4,10,8000.00,0.00),(8,4,2,0.00,8000.00),(9,5,1,3200.00,0.00),(10,5,4,0.00,3200.00),(11,6,5,1900.00,0.00),(12,6,10,0.00,1900.00),(13,7,15,1200.00,0.00),(14,7,8,0.00,1200.00),(15,8,14,3500.00,0.00),(16,8,8,0.00,3500.00),(17,9,16,320.00,0.00),(18,9,1,0.00,320.00),(19,10,8,5000.00,0.00),(20,10,1,0.00,5000.00),(21,11,9,4800.00,0.00),(22,11,4,0.00,4800.00),(23,12,5,2900.00,0.00),(24,12,10,0.00,2900.00),(25,13,2,4000.00,0.00),(26,13,8,0.00,4000.00),(27,14,1,1500.00,0.00),(28,14,13,0.00,1500.00),(29,15,15,1200.00,0.00),(30,15,8,0.00,1200.00),(31,16,14,3500.00,0.00),(32,16,8,0.00,3500.00),(33,17,17,450.00,0.00),(34,17,1,0.00,450.00),(35,18,8,2500.00,0.00),(36,18,9,0.00,2500.00),(37,19,1,5600.00,0.00),(38,19,4,0.00,5600.00),(39,20,5,3400.00,0.00),(40,20,10,0.00,3400.00),(41,21,8,20000.00,0.00),(42,21,12,0.00,20000.00),(43,22,10,9500.00,0.00),(44,22,2,0.00,9500.00),(45,23,15,1200.00,0.00),(46,23,8,0.00,1200.00),(47,24,14,3500.00,0.00),(48,24,8,0.00,3500.00),(49,25,16,345.00,0.00),(50,25,1,0.00,345.00),(51,26,9,6200.00,0.00),(52,26,4,0.00,6200.00),(53,27,5,3700.00,0.00),(54,27,10,0.00,3700.00),(55,28,12,1500.00,0.00),(56,28,8,0.00,1500.00),(57,29,8,2200.00,0.00),(58,29,13,0.00,2200.00),(59,30,15,1200.00,0.00),(60,30,8,0.00,1200.00),(61,31,14,3500.00,0.00),(62,31,8,0.00,3500.00),(63,32,8,3000.00,0.00),(64,32,9,0.00,3000.00),(65,33,1,4100.00,0.00),(66,33,4,0.00,4100.00),(67,34,5,2500.00,0.00),(68,34,10,0.00,2500.00),(69,35,10,5200.00,0.00),(70,35,8,0.00,5200.00),(71,36,15,1200.00,0.00),(72,36,8,0.00,1200.00),(73,37,14,3500.00,0.00),(74,37,8,0.00,3500.00),(75,38,17,98.50,0.00),(76,38,1,0.00,98.50),(77,39,9,7300.00,0.00),(78,39,4,0.00,7300.00),(79,40,5,4400.00,0.00),(80,40,10,0.00,4400.00),(81,41,2,5000.00,0.00),(82,41,8,0.00,5000.00),(83,42,8,6000.00,0.00),(84,42,1,0.00,6000.00),(85,43,15,1200.00,0.00),(86,43,8,0.00,1200.00),(87,44,14,3500.00,0.00),(88,44,8,0.00,3500.00),(89,45,1,3900.00,0.00),(90,45,4,0.00,3900.00),(91,46,5,2300.00,0.00),(92,46,10,0.00,2300.00),(93,47,12,1500.00,0.00),(94,47,8,0.00,1500.00),(95,48,15,1200.00,0.00),(96,48,8,0.00,1200.00),(97,49,14,3500.00,0.00),(98,49,8,0.00,3500.00),(99,50,8,2800.00,0.00),(100,50,13,0.00,2800.00),(101,51,10,6000.00,0.00),(102,51,2,0.00,6000.00),(103,52,15,1200.00,0.00),(104,52,8,0.00,1200.00),(105,53,14,3500.00,0.00),(106,53,8,0.00,3500.00),(107,54,9,5400.00,0.00),(108,54,4,0.00,5400.00),(109,55,5,3200.00,0.00),(110,55,10,0.00,3200.00),(111,56,8,4500.00,0.00),(112,56,9,0.00,4500.00),(113,57,15,1200.00,0.00),(114,57,8,0.00,1200.00),(115,58,14,3500.00,0.00),(116,58,8,0.00,3500.00),(117,59,1,6800.00,0.00),(118,59,4,0.00,6800.00),(119,60,5,4100.00,0.00),(120,60,10,0.00,4100.00),(121,61,10,7000.00,0.00),(122,61,2,0.00,7000.00),(123,62,15,1200.00,0.00),(124,62,8,0.00,1200.00),(125,63,14,3500.00,0.00),(126,63,8,0.00,3500.00),(127,64,12,1500.00,0.00),(128,64,8,0.00,1500.00),(129,65,9,8200.00,0.00),(130,65,4,0.00,8200.00),(131,66,5,4800.00,0.00),(132,66,10,0.00,4800.00),(133,67,2,6000.00,0.00),(134,67,8,0.00,6000.00),(135,68,8,6000.00,0.00),(136,68,9,0.00,6000.00);
/*!40000 ALTER TABLE `detalle_transaccion` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_detalle_no_delete` BEFORE DELETE ON `detalle_transaccion` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar lineas de una transaccion';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `informes`
--

DROP TABLE IF EXISTS `informes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `informes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `tipo` enum('Diario general','Estado de resultados','Balance general') COLLATE utf8mb4_unicode_ci NOT NULL,
  `fecha_desde` date NOT NULL,
  `fecha_hasta` date NOT NULL,
  `generado_por` int NOT NULL,
  `fecha_generacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `contenido_json` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `hash_contenido` char(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('Pendiente','Autorizado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendiente',
  `firma` varbinary(1024) DEFAULT NULL,
  `huella_certificado` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `autorizado_por` int DEFAULT NULL,
  `fecha_autorizacion` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_informes_generado_por` (`generado_por`),
  KEY `fk_informes_autorizado_por` (`autorizado_por`),
  CONSTRAINT `fk_informes_autorizado_por` FOREIGN KEY (`autorizado_por`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `fk_informes_generado_por` FOREIGN KEY (`generado_por`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `chk_informe_fechas` CHECK ((`fecha_hasta` >= `fecha_desde`))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `informes`
--

LOCK TABLES `informes` WRITE;
/*!40000 ALTER TABLE `informes` DISABLE KEYS */;
INSERT INTO `informes` VALUES (1,'Balance general','2026-01-01','2026-12-10',2,'2026-12-10 23:27:27','{\"TipoInforme\":\"Balance general\",\"FechaDesde\":\"2026-01-01\",\"FechaHasta\":\"2026-12-10\",\"Activo\":92381.50,\"Pasivo\":31000.00,\"Patrimonio\":61381.50,\"Utilidad\":-18618.50,\"Cuadrado\":true,\"Movimientos\":[{\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Clase\":1,\"Debe\":75100.00,\"Haber\":5418.50,\"Saldo\":69681.50},{\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Clase\":1,\"Debe\":76000.00,\"Haber\":76200.00,\"Saldo\":-200.00},{\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Clase\":1,\"Debe\":31900.00,\"Haber\":16000.00,\"Saldo\":15900.00},{\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Clase\":1,\"Debe\":35700.00,\"Haber\":33200.00,\"Saldo\":2500.00},{\"CodigoCuenta\":\"1201\",\"NombreCuenta\":\"Equipo de oficina\",\"Clase\":1,\"Debe\":4500.00,\"Haber\":0.00,\"Saldo\":4500.00},{\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Clase\":2,\"Debe\":15000.00,\"Haber\":30500.00,\"Saldo\":15500.00},{\"CodigoCuenta\":\"2102\",\"NombreCuenta\":\"PrÃ©stamos por pagar\",\"Clase\":2,\"Debe\":4500.00,\"Haber\":20000.00,\"Saldo\":15500.00},{\"CodigoCuenta\":\"3101\",\"NombreCuenta\":\"Capital social\",\"Clase\":3,\"Debe\":0.00,\"Haber\":80000.00,\"Saldo\":80000.00},{\"CodigoCuenta\":\"\",\"NombreCuenta\":\"Resultado del ejercicio\",\"Clase\":3,\"Debe\":0,\"Haber\":0,\"Saldo\":-18618.50}]}','b81014660afe85ff6809427c4646890fd97cc79e929b0ef088f31472847e8c1ffb5b6134c946dcb9e08e4228d29de6a86b7385d6a6008b259a25de168f854056','Autorizado',_binary '¬l\ÂÄŒ(\ìK0\Ý-\Õ\é\'´—Z„\rJ\àtN\è|\Ø\rc‡|¤‹¥u‡\êŒz[0†Ï¢üW¯>$aÚ›Ïˆ‘n òO\à\ä^zzŒ \åwŒ$Šƒq\nY÷«»\0oËš\"[6†\é³~!\èÜ¡\ãÐ³ñ³\"#ömÝ½‡ñ’[¦Ð‹z\å&KA\\3g©»9>²JOo\ïÇ½À‘]H£›\á&vz\æ\Ë<\Î\Ìñ!i\è\"¯L1£ŒE\Ï\ïY\Ê\Ìö=\ZzÈ¢‡eþ‘I4µô\ìw\Óbq\ã\áF@_\ì|\Ê\ÖQ\nòVF\ìô\Ï18F„cT®~³\Ú\â8h–½\ëˆ\Â\"\ÅT','6ce4f14524b36b09d8eb75c4cf1056956fe7349d13a169a38505b080da80ad5b',3,'2026-12-10 23:32:01'),(2,'Diario general','2026-01-01','2026-12-11',2,'2026-12-11 00:25:30','{\"TipoInforme\":\"Diario general\",\"FechaDesde\":\"2026-01-01\",\"FechaHasta\":\"2026-12-11\",\"TotalDebe\":323318.50,\"TotalHaber\":323318.50,\"Movimientos\":[{\"Id\":68,\"Fecha\":\"2026-11-27\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":6000.00,\"Haber\":0.00,\"Saldo\":6000.00},{\"Id\":68,\"Fecha\":\"2026-11-27\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":0.00,\"Haber\":6000.00,\"Saldo\":-6000.00},{\"Id\":67,\"Fecha\":\"2026-11-18\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":6000.00,\"Haber\":0.00,\"Saldo\":6000.00},{\"Id\":67,\"Fecha\":\"2026-11-18\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":6000.00,\"Saldo\":-6000.00},{\"Id\":66,\"Fecha\":\"2026-11-10\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":4800.00,\"Haber\":0.00,\"Saldo\":4800.00},{\"Id\":66,\"Fecha\":\"2026-11-10\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":4800.00,\"Saldo\":-4800.00},{\"Id\":65,\"Fecha\":\"2026-11-10\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":8200.00,\"Haber\":0.00,\"Saldo\":8200.00},{\"Id\":65,\"Fecha\":\"2026-11-10\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":8200.00,\"Saldo\":-8200.00},{\"Id\":64,\"Fecha\":\"2026-11-04\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":12,\"CodigoCuenta\":\"2102\",\"NombreCuenta\":\"PrÃ©stamos por pagar\",\"Debe\":1500.00,\"Haber\":0.00,\"Saldo\":1500.00},{\"Id\":64,\"Fecha\":\"2026-11-04\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1500.00,\"Saldo\":-1500.00},{\"Id\":63,\"Fecha\":\"2026-10-25\",\"Descripcion\":\"Pago de salarios de octubre\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":63,\"Fecha\":\"2026-10-25\",\"Descripcion\":\"Pago de salarios de octubre\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":62,\"Fecha\":\"2026-10-20\",\"Descripcion\":\"Pago de alquiler de octubre\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":62,\"Fecha\":\"2026-10-20\",\"Descripcion\":\"Pago de alquiler de octubre\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":61,\"Fecha\":\"2026-10-12\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":7000.00,\"Haber\":0.00,\"Saldo\":7000.00},{\"Id\":61,\"Fecha\":\"2026-10-12\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":0.00,\"Haber\":7000.00,\"Saldo\":-7000.00},{\"Id\":60,\"Fecha\":\"2026-10-05\",\"Descripcion\":\"Costo de ventas de la venta de octubre\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":4100.00,\"Haber\":0.00,\"Saldo\":4100.00},{\"Id\":60,\"Fecha\":\"2026-10-05\",\"Descripcion\":\"Costo de ventas de la venta de octubre\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":4100.00,\"Saldo\":-4100.00},{\"Id\":59,\"Fecha\":\"2026-10-05\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":6800.00,\"Haber\":0.00,\"Saldo\":6800.00},{\"Id\":59,\"Fecha\":\"2026-10-05\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":6800.00,\"Saldo\":-6800.00},{\"Id\":58,\"Fecha\":\"2026-09-25\",\"Descripcion\":\"Pago de salarios de septiembre\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":58,\"Fecha\":\"2026-09-25\",\"Descripcion\":\"Pago de salarios de septiembre\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":57,\"Fecha\":\"2026-09-20\",\"Descripcion\":\"Pago de alquiler de septiembre\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":57,\"Fecha\":\"2026-09-20\",\"Descripcion\":\"Pago de alquiler de septiembre\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":56,\"Fecha\":\"2026-09-15\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":4500.00,\"Haber\":0.00,\"Saldo\":4500.00},{\"Id\":56,\"Fecha\":\"2026-09-15\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":0.00,\"Haber\":4500.00,\"Saldo\":-4500.00},{\"Id\":55,\"Fecha\":\"2026-09-02\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":3200.00,\"Haber\":0.00,\"Saldo\":3200.00},{\"Id\":55,\"Fecha\":\"2026-09-02\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":3200.00,\"Saldo\":-3200.00},{\"Id\":54,\"Fecha\":\"2026-09-02\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":5400.00,\"Haber\":0.00,\"Saldo\":5400.00},{\"Id\":54,\"Fecha\":\"2026-09-02\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":5400.00,\"Saldo\":-5400.00},{\"Id\":53,\"Fecha\":\"2026-08-25\",\"Descripcion\":\"Pago de salarios de agosto\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":53,\"Fecha\":\"2026-08-25\",\"Descripcion\":\"Pago de salarios de agosto\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":52,\"Fecha\":\"2026-08-20\",\"Descripcion\":\"Pago de alquiler de agosto\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":52,\"Fecha\":\"2026-08-20\",\"Descripcion\":\"Pago de alquiler de agosto\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":51,\"Fecha\":\"2026-08-10\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":6000.00,\"Haber\":0.00,\"Saldo\":6000.00},{\"Id\":51,\"Fecha\":\"2026-08-10\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":0.00,\"Haber\":6000.00,\"Saldo\":-6000.00},{\"Id\":50,\"Fecha\":\"2026-08-06\",\"Descripcion\":\"Ingreso por servicios de consultorÃ­a\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":2800.00,\"Haber\":0.00,\"Saldo\":2800.00},{\"Id\":50,\"Fecha\":\"2026-08-06\",\"Descripcion\":\"Ingreso por servicios de consultorÃ­a\",\"IdCuenta\":13,\"CodigoCuenta\":\"4102\",\"NombreCuenta\":\"Ingresos por servicios\",\"Debe\":0.00,\"Haber\":2800.00,\"Saldo\":-2800.00},{\"Id\":49,\"Fecha\":\"2026-07-25\",\"Descripcion\":\"Pago de salarios de julio\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":49,\"Fecha\":\"2026-07-25\",\"Descripcion\":\"Pago de salarios de julio\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":48,\"Fecha\":\"2026-07-20\",\"Descripcion\":\"Pago de alquiler de julio\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":48,\"Fecha\":\"2026-07-20\",\"Descripcion\":\"Pago de alquiler de julio\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":47,\"Fecha\":\"2026-07-10\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":12,\"CodigoCuenta\":\"2102\",\"NombreCuenta\":\"PrÃ©stamos por pagar\",\"Debe\":1500.00,\"Haber\":0.00,\"Saldo\":1500.00},{\"Id\":47,\"Fecha\":\"2026-07-10\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1500.00,\"Saldo\":-1500.00},{\"Id\":46,\"Fecha\":\"2026-07-03\",\"Descripcion\":\"Costo de ventas de la venta de julio\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":2300.00,\"Haber\":0.00,\"Saldo\":2300.00},{\"Id\":46,\"Fecha\":\"2026-07-03\",\"Descripcion\":\"Costo de ventas de la venta de julio\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":2300.00,\"Saldo\":-2300.00},{\"Id\":45,\"Fecha\":\"2026-07-03\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":3900.00,\"Haber\":0.00,\"Saldo\":3900.00},{\"Id\":45,\"Fecha\":\"2026-07-03\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":3900.00,\"Saldo\":-3900.00},{\"Id\":44,\"Fecha\":\"2026-06-25\",\"Descripcion\":\"Pago de salarios de junio\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":44,\"Fecha\":\"2026-06-25\",\"Descripcion\":\"Pago de salarios de junio\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":43,\"Fecha\":\"2026-06-20\",\"Descripcion\":\"Pago de alquiler de junio\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":43,\"Fecha\":\"2026-06-20\",\"Descripcion\":\"Pago de alquiler de junio\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":41,\"Fecha\":\"2026-06-12\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":5000.00,\"Haber\":0.00,\"Saldo\":5000.00},{\"Id\":41,\"Fecha\":\"2026-06-12\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":5000.00,\"Saldo\":-5000.00},{\"Id\":40,\"Fecha\":\"2026-06-05\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":4400.00,\"Haber\":0.00,\"Saldo\":4400.00},{\"Id\":40,\"Fecha\":\"2026-06-05\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":4400.00,\"Saldo\":-4400.00},{\"Id\":39,\"Fecha\":\"2026-06-05\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":7300.00,\"Haber\":0.00,\"Saldo\":7300.00},{\"Id\":39,\"Fecha\":\"2026-06-05\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":7300.00,\"Saldo\":-7300.00},{\"Id\":38,\"Fecha\":\"2026-05-30\",\"Descripcion\":\"Compra de papelerÃ­a y Ãºtiles\",\"IdCuenta\":17,\"CodigoCuenta\":\"6105\",\"NombreCuenta\":\"PapelerÃ­a y Ãºtiles\",\"Debe\":98.50,\"Haber\":0.00,\"Saldo\":98.50},{\"Id\":38,\"Fecha\":\"2026-05-30\",\"Descripcion\":\"Compra de papelerÃ­a y Ãºtiles\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":0.00,\"Haber\":98.50,\"Saldo\":-98.50},{\"Id\":37,\"Fecha\":\"2026-05-25\",\"Descripcion\":\"Pago de salarios de mayo\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":37,\"Fecha\":\"2026-05-25\",\"Descripcion\":\"Pago de salarios de mayo\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":36,\"Fecha\":\"2026-05-20\",\"Descripcion\":\"Pago de alquiler de mayo\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":36,\"Fecha\":\"2026-05-20\",\"Descripcion\":\"Pago de alquiler de mayo\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":35,\"Fecha\":\"2026-05-14\",\"Descripcion\":\"Compra de mercancÃ­a pagada por banco\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":5200.00,\"Haber\":0.00,\"Saldo\":5200.00},{\"Id\":35,\"Fecha\":\"2026-05-14\",\"Descripcion\":\"Compra de mercancÃ­a pagada por banco\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":5200.00,\"Saldo\":-5200.00},{\"Id\":34,\"Fecha\":\"2026-05-09\",\"Descripcion\":\"Costo de ventas de la venta de mayo\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":2500.00,\"Haber\":0.00,\"Saldo\":2500.00},{\"Id\":34,\"Fecha\":\"2026-05-09\",\"Descripcion\":\"Costo de ventas de la venta de mayo\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":2500.00,\"Saldo\":-2500.00},{\"Id\":33,\"Fecha\":\"2026-05-09\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":4100.00,\"Haber\":0.00,\"Saldo\":4100.00},{\"Id\":33,\"Fecha\":\"2026-05-09\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":4100.00,\"Saldo\":-4100.00},{\"Id\":32,\"Fecha\":\"2026-05-02\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":3000.00,\"Haber\":0.00,\"Saldo\":3000.00},{\"Id\":32,\"Fecha\":\"2026-05-02\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":0.00,\"Haber\":3000.00,\"Saldo\":-3000.00},{\"Id\":31,\"Fecha\":\"2026-04-25\",\"Descripcion\":\"Pago de salarios de abril\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":31,\"Fecha\":\"2026-04-25\",\"Descripcion\":\"Pago de salarios de abril\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":30,\"Fecha\":\"2026-04-20\",\"Descripcion\":\"Pago de alquiler de abril\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":30,\"Fecha\":\"2026-04-20\",\"Descripcion\":\"Pago de alquiler de abril\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":29,\"Fecha\":\"2026-04-15\",\"Descripcion\":\"Ingreso por servicios de asesorÃ­a\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":2200.00,\"Haber\":0.00,\"Saldo\":2200.00},{\"Id\":29,\"Fecha\":\"2026-04-15\",\"Descripcion\":\"Ingreso por servicios de asesorÃ­a\",\"IdCuenta\":13,\"CodigoCuenta\":\"4102\",\"NombreCuenta\":\"Ingresos por servicios\",\"Debe\":0.00,\"Haber\":2200.00,\"Saldo\":-2200.00},{\"Id\":28,\"Fecha\":\"2026-04-10\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":12,\"CodigoCuenta\":\"2102\",\"NombreCuenta\":\"PrÃ©stamos por pagar\",\"Debe\":1500.00,\"Haber\":0.00,\"Saldo\":1500.00},{\"Id\":28,\"Fecha\":\"2026-04-10\",\"Descripcion\":\"Pago de cuota del prÃ©stamo bancario\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1500.00,\"Saldo\":-1500.00},{\"Id\":27,\"Fecha\":\"2026-04-04\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":3700.00,\"Haber\":0.00,\"Saldo\":3700.00},{\"Id\":27,\"Fecha\":\"2026-04-04\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":3700.00,\"Saldo\":-3700.00},{\"Id\":26,\"Fecha\":\"2026-04-04\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":6200.00,\"Haber\":0.00,\"Saldo\":6200.00},{\"Id\":26,\"Fecha\":\"2026-04-04\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":6200.00,\"Saldo\":-6200.00},{\"Id\":24,\"Fecha\":\"2026-03-25\",\"Descripcion\":\"Pago de salarios de marzo\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":24,\"Fecha\":\"2026-03-25\",\"Descripcion\":\"Pago de salarios de marzo\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":23,\"Fecha\":\"2026-03-20\",\"Descripcion\":\"Pago de alquiler de marzo\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":23,\"Fecha\":\"2026-03-20\",\"Descripcion\":\"Pago de alquiler de marzo\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":22,\"Fecha\":\"2026-03-18\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":9500.00,\"Haber\":0.00,\"Saldo\":9500.00},{\"Id\":22,\"Fecha\":\"2026-03-18\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":0.00,\"Haber\":9500.00,\"Saldo\":-9500.00},{\"Id\":21,\"Fecha\":\"2026-03-12\",\"Descripcion\":\"PrÃ©stamo bancario recibido\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":20000.00,\"Haber\":0.00,\"Saldo\":20000.00},{\"Id\":21,\"Fecha\":\"2026-03-12\",\"Descripcion\":\"PrÃ©stamo bancario recibido\",\"IdCuenta\":12,\"CodigoCuenta\":\"2102\",\"NombreCuenta\":\"PrÃ©stamos por pagar\",\"Debe\":0.00,\"Haber\":20000.00,\"Saldo\":-20000.00},{\"Id\":20,\"Fecha\":\"2026-03-07\",\"Descripcion\":\"Costo de ventas de la venta de marzo\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":3400.00,\"Haber\":0.00,\"Saldo\":3400.00},{\"Id\":20,\"Fecha\":\"2026-03-07\",\"Descripcion\":\"Costo de ventas de la venta de marzo\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":3400.00,\"Saldo\":-3400.00},{\"Id\":19,\"Fecha\":\"2026-03-07\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":5600.00,\"Haber\":0.00,\"Saldo\":5600.00},{\"Id\":19,\"Fecha\":\"2026-03-07\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":5600.00,\"Saldo\":-5600.00},{\"Id\":18,\"Fecha\":\"2026-03-03\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":2500.00,\"Haber\":0.00,\"Saldo\":2500.00},{\"Id\":18,\"Fecha\":\"2026-03-03\",\"Descripcion\":\"Cobro a cliente por transferencia\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":0.00,\"Haber\":2500.00,\"Saldo\":-2500.00},{\"Id\":16,\"Fecha\":\"2026-02-25\",\"Descripcion\":\"Pago de salarios de febrero\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":16,\"Fecha\":\"2026-02-25\",\"Descripcion\":\"Pago de salarios de febrero\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":15,\"Fecha\":\"2026-02-20\",\"Descripcion\":\"Pago de alquiler de febrero\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":15,\"Fecha\":\"2026-02-20\",\"Descripcion\":\"Pago de alquiler de febrero\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":14,\"Fecha\":\"2026-02-14\",\"Descripcion\":\"Ingreso por servicio de consultorÃ­a\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":1500.00,\"Haber\":0.00,\"Saldo\":1500.00},{\"Id\":14,\"Fecha\":\"2026-02-14\",\"Descripcion\":\"Ingreso por servicio de consultorÃ­a\",\"IdCuenta\":13,\"CodigoCuenta\":\"4102\",\"NombreCuenta\":\"Ingresos por servicios\",\"Debe\":0.00,\"Haber\":1500.00,\"Saldo\":-1500.00},{\"Id\":13,\"Fecha\":\"2026-02-10\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":4000.00,\"Haber\":0.00,\"Saldo\":4000.00},{\"Id\":13,\"Fecha\":\"2026-02-10\",\"Descripcion\":\"Pago a proveedor por transferencia\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":4000.00,\"Saldo\":-4000.00},{\"Id\":12,\"Fecha\":\"2026-02-05\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":2900.00,\"Haber\":0.00,\"Saldo\":2900.00},{\"Id\":12,\"Fecha\":\"2026-02-05\",\"Descripcion\":\"Costo de ventas de la venta a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":2900.00,\"Saldo\":-2900.00},{\"Id\":11,\"Fecha\":\"2026-02-05\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":9,\"CodigoCuenta\":\"1103\",\"NombreCuenta\":\"Cuentas por cobrar\",\"Debe\":4800.00,\"Haber\":0.00,\"Saldo\":4800.00},{\"Id\":11,\"Fecha\":\"2026-02-05\",\"Descripcion\":\"Venta de mercancÃ­a a crÃ©dito\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":4800.00,\"Saldo\":-4800.00},{\"Id\":10,\"Fecha\":\"2026-02-02\",\"Descripcion\":\"DepÃ³sito de efectivo en el banco\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":5000.00,\"Haber\":0.00,\"Saldo\":5000.00},{\"Id\":10,\"Fecha\":\"2026-02-02\",\"Descripcion\":\"DepÃ³sito de efectivo en el banco\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":0.00,\"Haber\":5000.00,\"Saldo\":-5000.00},{\"Id\":9,\"Fecha\":\"2026-01-28\",\"Descripcion\":\"Pago de servicios pÃºblicos de enero\",\"IdCuenta\":16,\"CodigoCuenta\":\"6104\",\"NombreCuenta\":\"Servicios pÃºblicos\",\"Debe\":320.00,\"Haber\":0.00,\"Saldo\":320.00},{\"Id\":9,\"Fecha\":\"2026-01-28\",\"Descripcion\":\"Pago de servicios pÃºblicos de enero\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":0.00,\"Haber\":320.00,\"Saldo\":-320.00},{\"Id\":8,\"Fecha\":\"2026-01-25\",\"Descripcion\":\"Pago de salarios de enero\",\"IdCuenta\":14,\"CodigoCuenta\":\"6102\",\"NombreCuenta\":\"Salarios\",\"Debe\":3500.00,\"Haber\":0.00,\"Saldo\":3500.00},{\"Id\":8,\"Fecha\":\"2026-01-25\",\"Descripcion\":\"Pago de salarios de enero\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":3500.00,\"Saldo\":-3500.00},{\"Id\":7,\"Fecha\":\"2026-01-20\",\"Descripcion\":\"Pago de alquiler de enero\",\"IdCuenta\":15,\"CodigoCuenta\":\"6103\",\"NombreCuenta\":\"Alquiler\",\"Debe\":1200.00,\"Haber\":0.00,\"Saldo\":1200.00},{\"Id\":7,\"Fecha\":\"2026-01-20\",\"Descripcion\":\"Pago de alquiler de enero\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":1200.00,\"Saldo\":-1200.00},{\"Id\":6,\"Fecha\":\"2026-01-15\",\"Descripcion\":\"Costo de ventas de la venta al contado\",\"IdCuenta\":5,\"CodigoCuenta\":\"5101\",\"NombreCuenta\":\"Costo de ventas\",\"Debe\":1900.00,\"Haber\":0.00,\"Saldo\":1900.00},{\"Id\":6,\"Fecha\":\"2026-01-15\",\"Descripcion\":\"Costo de ventas de la venta al contado\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":0.00,\"Haber\":1900.00,\"Saldo\":-1900.00},{\"Id\":5,\"Fecha\":\"2026-01-15\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":3200.00,\"Haber\":0.00,\"Saldo\":3200.00},{\"Id\":5,\"Fecha\":\"2026-01-15\",\"Descripcion\":\"Venta de mercancÃ­a al contado\",\"IdCuenta\":4,\"CodigoCuenta\":\"4101\",\"NombreCuenta\":\"Ventas\",\"Debe\":0.00,\"Haber\":3200.00,\"Saldo\":-3200.00},{\"Id\":4,\"Fecha\":\"2026-01-12\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":10,\"CodigoCuenta\":\"1104\",\"NombreCuenta\":\"Inventario de mercancÃ­a\",\"Debe\":8000.00,\"Haber\":0.00,\"Saldo\":8000.00},{\"Id\":4,\"Fecha\":\"2026-01-12\",\"Descripcion\":\"Compra de mercancÃ­a a crÃ©dito\",\"IdCuenta\":2,\"CodigoCuenta\":\"2101\",\"NombreCuenta\":\"Cuentas por pagar\",\"Debe\":0.00,\"Haber\":8000.00,\"Saldo\":-8000.00},{\"Id\":3,\"Fecha\":\"2026-01-08\",\"Descripcion\":\"Compra de equipo de oficina pagada por banco\",\"IdCuenta\":11,\"CodigoCuenta\":\"1201\",\"NombreCuenta\":\"Equipo de oficina\",\"Debe\":4500.00,\"Haber\":0.00,\"Saldo\":4500.00},{\"Id\":3,\"Fecha\":\"2026-01-08\",\"Descripcion\":\"Compra de equipo de oficina pagada por banco\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":0.00,\"Haber\":4500.00,\"Saldo\":-4500.00},{\"Id\":2,\"Fecha\":\"2026-01-06\",\"Descripcion\":\"Aporte de capital depositado en banco\",\"IdCuenta\":8,\"CodigoCuenta\":\"1102\",\"NombreCuenta\":\"Bancos\",\"Debe\":30000.00,\"Haber\":0.00,\"Saldo\":30000.00},{\"Id\":2,\"Fecha\":\"2026-01-06\",\"Descripcion\":\"Aporte de capital depositado en banco\",\"IdCuenta\":3,\"CodigoCuenta\":\"3101\",\"NombreCuenta\":\"Capital social\",\"Debe\":0.00,\"Haber\":30000.00,\"Saldo\":-30000.00},{\"Id\":1,\"Fecha\":\"2026-01-05\",\"Descripcion\":\"Aporte inicial de capital en efectivo\",\"IdCuenta\":1,\"CodigoCuenta\":\"1101\",\"NombreCuenta\":\"Caja\",\"Debe\":50000.00,\"Haber\":0.00,\"Saldo\":50000.00},{\"Id\":1,\"Fecha\":\"2026-01-05\",\"Descripcion\":\"Aporte inicial de capital en efectivo\",\"IdCuenta\":3,\"CodigoCuenta\":\"3101\",\"NombreCuenta\":\"Capital social\",\"Debe\":0.00,\"Haber\":50000.00,\"Saldo\":-50000.00}]}','4076bf460502363e73928916e7b6a9de12cf8f0a59bd5d52a408a392c7ef38e7485879896518ec432097b2ab0ea597e80440f71d79ea88fecd6f1067ceaaad48','Autorizado',_binary '\Ê5§À\Ñ\Ã? ]\Ð`g%…Ø¤3V5	™\Å\ìlŽ\ÄIG•4©ý¤•O\Ù[?th(pl—ñ\'.‡”œK‚\ßd„”d\Åðo\ê»+Î¤ó•25²g{Ÿ¤»–®ZæŒµ93ƒ¬E©ó\Ï÷RŠW®ô±´›\rü2F.¨•\Õ\Ñ6<x*_\×v¿0Šµ\Ýüõ\Ï^ª\Ã\ê\à¬-»†Lüz˜ñ2[{UÆ¡\Ñÿ@>ñ§H\Â.G@´\Ä›sM\Ò>;Á•A\ß\âOD‚\"Ø£ô|3CJ?¹Ó¡\ÓÅ‡!«/	)\Õ+goŸ€ˆó\Ç\Åùy“ÎªVN-·½øeÿž`½Z÷X67\Å/\ê\ê›','6ce4f14524b36b09d8eb75c4cf1056956fe7349d13a169a38505b080da80ad5b',3,'2026-12-11 00:26:24');
/*!40000 ALTER TABLE `informes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `modulos`
--

DROP TABLE IF EXISTS `modulos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `modulos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `modulos`
--

LOCK TABLES `modulos` WRITE;
/*!40000 ALTER TABLE `modulos` DISABLE KEYS */;
INSERT INTO `modulos` VALUES (7,'AuditorÃ­a'),(6,'AutorizaciÃ³n y firma'),(3,'CatÃ¡logo de cuentas'),(4,'Diario general'),(5,'Informes'),(2,'Roles y permisos'),(1,'Usuarios');
/*!40000 ALTER TABLE `modulos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rol_modulo`
--

DROP TABLE IF EXISTS `rol_modulo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rol_modulo` (
  `id_rol` int NOT NULL,
  `id_modulo` int NOT NULL,
  PRIMARY KEY (`id_rol`,`id_modulo`),
  KEY `fk_rol_modulo_modulo` (`id_modulo`),
  CONSTRAINT `fk_rol_modulo_modulo` FOREIGN KEY (`id_modulo`) REFERENCES `modulos` (`id`),
  CONSTRAINT `fk_rol_modulo_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rol_modulo`
--

LOCK TABLES `rol_modulo` WRITE;
/*!40000 ALTER TABLE `rol_modulo` DISABLE KEYS */;
INSERT INTO `rol_modulo` VALUES (2,3),(3,3),(2,4),(3,4),(2,5),(3,5),(2,6),(2,7);
/*!40000 ALTER TABLE `rol_modulo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descripcion` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `control_total` tinyint(1) NOT NULL DEFAULT '0',
  `estado` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'Administrador','Control total del sistema',1,1),(2,'Gerente Financiero','Revisa y autoriza informes',0,1),(3,'Contador','Registra cuentas y transacciones',0,1);
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transacciones`
--

DROP TABLE IF EXISTS `transacciones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transacciones` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fecha` date NOT NULL,
  `descripcion` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estado` enum('Activa','Anulada') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Activa',
  `registrado_por` int NOT NULL,
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `anulado_por` int DEFAULT NULL,
  `fecha_anulacion` datetime DEFAULT NULL,
  `motivo_anulacion` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transacciones_registrado_por` (`registrado_por`),
  KEY `fk_transacciones_anulado_por` (`anulado_por`),
  CONSTRAINT `fk_transacciones_anulado_por` FOREIGN KEY (`anulado_por`) REFERENCES `usuarios` (`id`),
  CONSTRAINT `fk_transacciones_registrado_por` FOREIGN KEY (`registrado_por`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=128 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transacciones`
--

LOCK TABLES `transacciones` WRITE;
/*!40000 ALTER TABLE `transacciones` DISABLE KEYS */;
INSERT INTO `transacciones` VALUES (1,'2026-01-05','Aporte inicial de capital en efectivo','Activa',1,'2026-01-05 09:00:00',NULL,NULL,NULL),(2,'2026-01-06','Aporte de capital depositado en banco','Activa',1,'2026-01-06 09:00:00',NULL,NULL,NULL),(3,'2026-01-08','Compra de equipo de oficina pagada por banco','Activa',2,'2026-01-08 09:00:00',NULL,NULL,NULL),(4,'2026-01-12','Compra de mercancÃ­a a crÃ©dito','Activa',2,'2026-01-12 09:00:00',NULL,NULL,NULL),(5,'2026-01-15','Venta de mercancÃ­a al contado','Activa',2,'2026-01-15 09:00:00',NULL,NULL,NULL),(6,'2026-01-15','Costo de ventas de la venta al contado','Activa',2,'2026-01-15 09:00:00',NULL,NULL,NULL),(7,'2026-01-20','Pago de alquiler de enero','Activa',2,'2026-01-20 09:00:00',NULL,NULL,NULL),(8,'2026-01-25','Pago de salarios de enero','Activa',2,'2026-01-25 09:00:00',NULL,NULL,NULL),(9,'2026-01-28','Pago de servicios pÃºblicos de enero','Activa',2,'2026-01-28 09:00:00',NULL,NULL,NULL),(10,'2026-02-02','DepÃ³sito de efectivo en el banco','Activa',2,'2026-02-02 09:00:00',NULL,NULL,NULL),(11,'2026-02-05','Venta de mercancÃ­a a crÃ©dito','Activa',2,'2026-02-05 09:00:00',NULL,NULL,NULL),(12,'2026-02-05','Costo de ventas de la venta a crÃ©dito','Activa',2,'2026-02-05 09:00:00',NULL,NULL,NULL),(13,'2026-02-10','Pago a proveedor por transferencia','Activa',2,'2026-02-10 09:00:00',NULL,NULL,NULL),(14,'2026-02-14','Ingreso por servicio de consultorÃ­a','Activa',1,'2026-02-14 09:00:00',NULL,NULL,NULL),(15,'2026-02-20','Pago de alquiler de febrero','Activa',2,'2026-02-20 09:00:00',NULL,NULL,NULL),(16,'2026-02-25','Pago de salarios de febrero','Activa',2,'2026-02-25 09:00:00',NULL,NULL,NULL),(17,'2026-02-27','Compra de papelerÃ­a y Ãºtiles','Anulada',2,'2026-02-27 09:00:00',3,'2026-02-28 10:00:00','Monto registrado por error'),(18,'2026-03-03','Cobro a cliente por transferencia','Activa',2,'2026-03-03 09:00:00',NULL,NULL,NULL),(19,'2026-03-07','Venta de mercancÃ­a al contado','Activa',2,'2026-03-07 09:00:00',NULL,NULL,NULL),(20,'2026-03-07','Costo de ventas de la venta de marzo','Activa',2,'2026-03-07 09:00:00',NULL,NULL,NULL),(21,'2026-03-12','PrÃ©stamo bancario recibido','Activa',1,'2026-03-12 09:00:00',NULL,NULL,NULL),(22,'2026-03-18','Compra de mercancÃ­a a crÃ©dito','Activa',2,'2026-03-18 09:00:00',NULL,NULL,NULL),(23,'2026-03-20','Pago de alquiler de marzo','Activa',2,'2026-03-20 09:00:00',NULL,NULL,NULL),(24,'2026-03-25','Pago de salarios de marzo','Activa',2,'2026-03-25 09:00:00',NULL,NULL,NULL),(25,'2026-03-29','Pago de servicios pÃºblicos (duplicado)','Anulada',2,'2026-03-29 09:00:00',3,'2026-03-30 10:00:00','TransacciÃ³n duplicada'),(26,'2026-04-04','Venta de mercancÃ­a a crÃ©dito','Activa',2,'2026-04-04 09:00:00',NULL,NULL,NULL),(27,'2026-04-04','Costo de ventas de la venta a crÃ©dito','Activa',2,'2026-04-04 09:00:00',NULL,NULL,NULL),(28,'2026-04-10','Pago de cuota del prÃ©stamo bancario','Activa',2,'2026-04-10 09:00:00',NULL,NULL,NULL),(29,'2026-04-15','Ingreso por servicios de asesorÃ­a','Activa',1,'2026-04-15 09:00:00',NULL,NULL,NULL),(30,'2026-04-20','Pago de alquiler de abril','Activa',2,'2026-04-20 09:00:00',NULL,NULL,NULL),(31,'2026-04-25','Pago de salarios de abril','Activa',2,'2026-04-25 09:00:00',NULL,NULL,NULL),(32,'2026-05-02','Cobro a cliente por transferencia','Activa',2,'2026-05-02 09:00:00',NULL,NULL,NULL),(33,'2026-05-09','Venta de mercancÃ­a al contado','Activa',2,'2026-05-09 09:00:00',NULL,NULL,NULL),(34,'2026-05-09','Costo de ventas de la venta de mayo','Activa',2,'2026-05-09 09:00:00',NULL,NULL,NULL),(35,'2026-05-14','Compra de mercancÃ­a pagada por banco','Activa',2,'2026-05-14 09:00:00',NULL,NULL,NULL),(36,'2026-05-20','Pago de alquiler de mayo','Activa',2,'2026-05-20 09:00:00',NULL,NULL,NULL),(37,'2026-05-25','Pago de salarios de mayo','Activa',2,'2026-05-25 09:00:00',NULL,NULL,NULL),(38,'2026-05-30','Compra de papelerÃ­a y Ãºtiles','Activa',2,'2026-05-30 09:00:00',NULL,NULL,NULL),(39,'2026-06-05','Venta de mercancÃ­a a crÃ©dito','Activa',2,'2026-06-05 09:00:00',NULL,NULL,NULL),(40,'2026-06-05','Costo de ventas de la venta a crÃ©dito','Activa',2,'2026-06-05 09:00:00',NULL,NULL,NULL),(41,'2026-06-12','Pago a proveedor por transferencia','Activa',2,'2026-06-12 09:00:00',NULL,NULL,NULL),(42,'2026-06-18','DepÃ³sito de efectivo en el banco (duplicado)','Anulada',2,'2026-06-18 09:00:00',3,'2026-06-19 10:00:00','DepÃ³sito registrado dos veces'),(43,'2026-06-20','Pago de alquiler de junio','Activa',2,'2026-06-20 09:00:00',NULL,NULL,NULL),(44,'2026-06-25','Pago de salarios de junio','Activa',2,'2026-06-25 09:00:00',NULL,NULL,NULL),(45,'2026-07-03','Venta de mercancÃ­a al contado','Activa',2,'2026-07-03 09:00:00',NULL,NULL,NULL),(46,'2026-07-03','Costo de ventas de la venta de julio','Activa',2,'2026-07-03 09:00:00',NULL,NULL,NULL),(47,'2026-07-10','Pago de cuota del prÃ©stamo bancario','Activa',2,'2026-07-10 09:00:00',NULL,NULL,NULL),(48,'2026-07-20','Pago de alquiler de julio','Activa',2,'2026-07-20 09:00:00',NULL,NULL,NULL),(49,'2026-07-25','Pago de salarios de julio','Activa',2,'2026-07-25 09:00:00',NULL,NULL,NULL),(50,'2026-08-06','Ingreso por servicios de consultorÃ­a','Activa',1,'2026-08-06 09:00:00',NULL,NULL,NULL),(51,'2026-08-10','Compra de mercancÃ­a a crÃ©dito','Activa',2,'2026-08-10 09:00:00',NULL,NULL,NULL),(52,'2026-08-20','Pago de alquiler de agosto','Activa',2,'2026-08-20 09:00:00',NULL,NULL,NULL),(53,'2026-08-25','Pago de salarios de agosto','Activa',2,'2026-08-25 09:00:00',NULL,NULL,NULL),(54,'2026-09-02','Venta de mercancÃ­a a crÃ©dito','Activa',2,'2026-09-02 09:00:00',NULL,NULL,NULL),(55,'2026-09-02','Costo de ventas de la venta a crÃ©dito','Activa',2,'2026-09-02 09:00:00',NULL,NULL,NULL),(56,'2026-09-15','Cobro a cliente por transferencia','Activa',2,'2026-09-15 09:00:00',NULL,NULL,NULL),(57,'2026-09-20','Pago de alquiler de septiembre','Activa',2,'2026-09-20 09:00:00',NULL,NULL,NULL),(58,'2026-09-25','Pago de salarios de septiembre','Activa',2,'2026-09-25 09:00:00',NULL,NULL,NULL),(59,'2026-10-05','Venta de mercancÃ­a al contado','Activa',2,'2026-10-05 09:00:00',NULL,NULL,NULL),(60,'2026-10-05','Costo de ventas de la venta de octubre','Activa',2,'2026-10-05 09:00:00',NULL,NULL,NULL),(61,'2026-10-12','Compra de mercancÃ­a a crÃ©dito','Activa',2,'2026-10-12 09:00:00',NULL,NULL,NULL),(62,'2026-10-20','Pago de alquiler de octubre','Activa',2,'2026-10-20 09:00:00',NULL,NULL,NULL),(63,'2026-10-25','Pago de salarios de octubre','Activa',2,'2026-10-25 09:00:00',NULL,NULL,NULL),(64,'2026-11-04','Pago de cuota del prÃ©stamo bancario','Activa',2,'2026-11-04 09:00:00',NULL,NULL,NULL),(65,'2026-11-10','Venta de mercancÃ­a a crÃ©dito','Activa',2,'2026-11-10 09:00:00',NULL,NULL,NULL),(66,'2026-11-10','Costo de ventas de la venta a crÃ©dito','Activa',2,'2026-11-10 09:00:00',NULL,NULL,NULL),(67,'2026-11-18','Pago a proveedor por transferencia','Activa',2,'2026-11-18 09:00:00',NULL,NULL,NULL),(68,'2026-11-27','Cobro a cliente por transferencia','Activa',2,'2026-11-27 09:00:00',NULL,NULL,NULL);
/*!40000 ALTER TABLE `transacciones` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_transacciones_no_delete` BEFORE DELETE ON `transacciones` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar transacciones; solo anularlas';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `usuario_rol`
--

DROP TABLE IF EXISTS `usuario_rol`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario_rol` (
  `id_usuario` int NOT NULL,
  `id_rol` int NOT NULL,
  PRIMARY KEY (`id_usuario`,`id_rol`),
  KEY `fk_usuario_rol_rol` (`id_rol`),
  CONSTRAINT `fk_usuario_rol_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id`),
  CONSTRAINT `fk_usuario_rol_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario_rol`
--

LOCK TABLES `usuario_rol` WRITE;
/*!40000 ALTER TABLE `usuario_rol` DISABLE KEYS */;
INSERT INTO `usuario_rol` VALUES (1,1),(4,1),(3,2),(2,3);
/*!40000 ALTER TABLE `usuario_rol` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id` int NOT NULL AUTO_INCREMENT,
  `usuario` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password` varbinary(64) NOT NULL COMMENT 'Hash SHA-512 de 64 bytes',
  `estado` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `creado_por` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `usuario` (`usuario`),
  UNIQUE KEY `correo` (`correo`),
  KEY `fk_usuarios_creado_por` (`creado_por`),
  CONSTRAINT `fk_usuarios_creado_por` FOREIGN KEY (`creado_por`) REFERENCES `usuarios` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

LOCK TABLES `usuarios` WRITE;
/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
INSERT INTO `usuarios` VALUES (1,'admin','Administrador','admin@sistemafinanciero.com',_binary '-\'ù\Ñ}\ê]q%5ªÌ¿§8\ÌB¡V™\É\Ô\ì,Œ_?lr©X¤rŽ·\ïÞ»Sb\"\Ð-A\ï',1,'2026-12-10 22:59:13',NULL),(2,'contador','Contador de prueba','contador@sistemafinanciero.com',_binary 'w»$Šz]ð\\Ó®\âV°\Û7”2Ž	aÇ¼më¨0›G—\ê\Ó\È(Z\îB!­‘{•T',1,'2026-12-10 22:59:13',NULL),(3,'gerente','Gerente Financiero','gerente@sistemafinanciero.com',_binary '7´¢2ñü‚~\ÚW\ÉñÙ°Å´>ª\ì†\åmR&]‘6–.¦\î[–9ÎŠñ0T\Ã\Åq',1,'2026-12-10 22:59:13',NULL),(4,'ibe','ibe','ibe@lab.com',_binary '³’Ž„!­\Ò\ã=\Ð|ó©T\ÉB‘¢8\Èq2­¤\na\ÓYvœúˆù´\Ô9Š¯]u_T',1,'2026-12-10 23:59:40',1);
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_usuarios_no_delete` BEFORE DELETE ON `usuarios` FOR EACH ROW BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar usuarios; solo desactivarlos';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Dumping events for database 'sistema_financiero'
--

--
-- Dumping routines for database 'sistema_financiero'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_login_correo` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_login_correo`(IN p_correo VARCHAR(100))
BEGIN
    SELECT id, usuario, nombre, correo, password, estado
    FROM usuarios
    WHERE LOWER(correo) = LOWER(TRIM(p_correo))
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_login_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_login_usuario`(IN p_usuario VARCHAR(50))
BEGIN
    SELECT id, usuario, nombre, password, estado
    FROM usuarios
    WHERE usuario = p_usuario
    LIMIT 1;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_permisos_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_permisos_usuario`(IN p_id_usuario INT)
BEGIN
    SELECT DISTINCT m.id, m.nombre
    FROM modulos m
    WHERE EXISTS (
        SELECT 1
        FROM usuario_rol ur
        INNER JOIN roles r
            ON r.id = ur.id_rol
           AND r.estado = 1
        WHERE ur.id_usuario = p_id_usuario
          AND (
                r.control_total = 1
                OR EXISTS (
                    SELECT 1
                    FROM rol_modulo rm
                    WHERE rm.id_rol = r.id
                      AND rm.id_modulo = m.id
                )
          )
    )
    ORDER BY m.id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registrar_auditoria` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_auditoria`(
    IN p_tabla VARCHAR(50),
    IN p_registro INT,
    IN p_accion VARCHAR(20),
    IN p_usuario INT,
    IN p_ip VARCHAR(45),
    IN p_anterior JSON,
    IN p_nuevo JSON
)
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action,
        user_id,
        ip_address,
        valores_anteriores,
        valores_nuevos
    )
    VALUES (
        p_tabla,
        p_registro,
        p_accion,
        p_usuario,
        p_ip,
        p_anterior,
        p_nuevo
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-11  0:52:15
