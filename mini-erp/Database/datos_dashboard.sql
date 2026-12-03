-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1:3306
-- Tiempo de generación: 03-12-2026 a las 04:55:50
-- Versión del servidor: 11.8.9-MariaDB-log
-- Versión de PHP: 7.2.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `u567671800_global_conexit`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `admin_bajas`
--

CREATE TABLE `admin_bajas` (
  `entidad` varchar(40) NOT NULL,
  `id_registro` varchar(30) NOT NULL,
  `estado_anterior` varchar(30) NOT NULL,
  `fecha_baja` datetime NOT NULL DEFAULT current_timestamp(),
  `id_usuario_admin` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `admin_bajas`
--

INSERT INTO `admin_bajas` (`entidad`, `id_registro`, `estado_anterior`, `fecha_baja`, `id_usuario_admin`) VALUES
('roles', '5', 'ACTIVO', '2026-11-29 13:38:41', 1),
('roles', '6', 'ACTIVO', '2026-11-29 13:55:30', 1),
('usuarios', '6', 'ACTIVO', '2026-11-29 23:56:51', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ajuste_factura`
--

CREATE TABLE `ajuste_factura` (
  `id_ajuste` int(10) UNSIGNED NOT NULL,
  `id_factura` int(10) UNSIGNED NOT NULL,
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `tipo` enum('CARGO','DESCUENTO','AUMENTO','DISMINUCION') NOT NULL,
  `motivo` varchar(255) NOT NULL,
  `valor` decimal(12,2) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `autorizado` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auditoria`
--

CREATE TABLE `auditoria` (
  `id_auditoria` bigint(20) UNSIGNED NOT NULL,
  `id_usuario` int(10) UNSIGNED DEFAULT NULL,
  `entidad` varchar(100) NOT NULL,
  `id_entidad` varchar(50) NOT NULL,
  `accion` varchar(50) NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `motivo` varchar(255) DEFAULT NULL,
  `detalle` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`detalle`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `auditoria`
--

INSERT INTO `auditoria` (`id_auditoria`, `id_usuario`, `entidad`, `id_entidad`, `accion`, `fecha`, `motivo`, `detalle`) VALUES
(1, NULL, 'solicitud_servicio', '1', 'CREAR', '2026-11-27 20:43:01', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-11-27T20:43:01-05:00\"}'),
(2, NULL, 'solicitud_servicio', '2', 'CREAR', '2026-11-27 20:47:49', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-11-27T20:47:49-05:00\"}'),
(3, 1, 'solicitud_servicio', '2', 'EDITAR', '2026-11-27 20:50:40', NULL, '{\"estado\":\"ATENDIDA\"}'),
(4, 1, 'solicitud_servicio', '2', 'EDITAR', '2026-11-27 20:51:11', NULL, '{\"estado\":\"ATENDIDA\"}'),
(5, 1, 'solicitud_servicio', '1', 'EDITAR', '2026-11-27 20:52:13', NULL, '{\"estado\":\"ATENDIDA\"}'),
(6, 1, 'solicitud_servicio', '1', 'EDITAR', '2026-11-27 20:52:44', NULL, '{\"estado\":\"ATENDIDA\"}'),
(7, 1, 'solicitud_servicio', '1', 'EDITAR', '2026-11-27 20:53:00', NULL, '{\"estado\":\"ATENDIDA\"}'),
(8, 1, 'usuario', '2', 'CREAR', '2026-11-27 20:54:59', NULL, '{\"correo\":\"nor@gmail.com\",\"id_rol\":\"4\"}'),
(9, 1, 'cliente', '1', 'CREAR', '2026-11-27 20:54:59', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"1026157592\",\"nombres\":\"NORBEY VALENCIA\",\"telefono\":\"3100000000\",\"correo\":\"nor@gmail.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"2\",\"numero_cliente\":\"CLI-000001\"}'),
(10, 1, 'usuario', '3', 'CREAR', '2026-11-27 21:01:47', NULL, '{\"id_rol\":\"3\",\"correo\":\"nortec@globalconexit.com\",\"estado\":\"ACTIVO\"}'),
(11, 1, 'usuario', '4', 'CREAR', '2026-11-27 21:03:43', NULL, '{\"id_rol\":\"2\",\"correo\":\"norase@globalconexit.com\",\"estado\":\"ACTIVO\"}'),
(12, 4, 'ticket', '1', 'EDITAR', '2026-11-27 21:05:37', NULL, '{\"estado\":\"PENDIENTE\",\"estado_anterior\":\"ABIERTO\",\"estado_nuevo\":\"PENDIENTE\",\"observacion_gestion\":\"se llama y no contesta\"}'),
(13, 4, 'solicitud_servicio', '1', 'EDITAR', '2026-11-27 21:07:41', NULL, '{\"estado\":\"ATENDIDA\"}'),
(14, 1, 'contrato', '1', 'CREAR', '2026-11-27 21:09:51', NULL, '{\"id_cliente\":\"1\",\"id_direccion\":\"1\",\"id_plan\":\"2\",\"fecha_inicio\":\"2026-11-27\",\"fecha_fin\":\"2026-12-05\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}'),
(19, 1, 'usuario', '5', 'CREAR', '2026-11-27 21:42:52', NULL, '{\"correo\":\"NO@NO.COM\",\"id_rol\":\"4\"}'),
(20, 1, 'cliente', '2', 'CREAR', '2026-11-27 21:42:52', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"123456789\",\"nombres\":\"PRUEBA DOS\",\"telefono\":\"1000000000\",\"correo\":\"NO@NO.COM\",\"estado\":\"ACTIVO\",\"id_usuario\":\"5\",\"numero_cliente\":\"CLI-000002\"}'),
(21, 1, 'contrato', '2', 'CREAR', '2026-11-27 21:43:34', NULL, '{\"id_cliente\":\"2\",\"id_direccion\":\"2\",\"id_plan\":\"2\",\"fecha_inicio\":\"2026-11-27\",\"fecha_fin\":\"2027-01-15\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}'),
(24, 1, 'solicitud_servicio', '1', 'EDITAR', '2026-11-27 22:13:24', NULL, '{\"estado\":\"ATENDIDA\"}'),
(25, 1, 'ciclo_facturacion', '3', 'CREAR', '2026-11-27 22:32:29', NULL, '{\"nombre\":\"Inicio de mes\",\"dia_inicio\":1,\"dias_vencimiento\":10,\"prorratear_primer_mes\":true,\"operacion\":\"crear\",\"id_ciclo\":null}'),
(26, 1, 'periodo_facturacion', '5', 'GENERAR_AUTOMATICO', '2026-11-27 22:33:37', NULL, '{\"id_ciclo\":3,\"anio\":2026,\"mes\":11,\"fecha_inicio\":\"2026-11-01\",\"fecha_fin\":\"2026-11-30\"}'),
(27, 1, 'factura', '3', 'CREAR', '2026-11-27 22:33:37', NULL, '{\"id_contrato\":\"1\",\"numero\":\"101100\",\"fecha_emision\":\"2026-11-27\",\"fecha_vencimiento\":\"2026-12-07\",\"total\":10533.33,\"saldo\":10533.33,\"estado\":\"PENDIENTE\",\"id_periodo\":\"5\"}'),
(28, 1, 'factura', '3', 'DESACTIVAR', '2026-11-27 22:43:43', NULL, NULL),
(29, 1, 'factura', '5', 'GENERAR_ADMIN', '2026-11-27 23:11:02', 'Generación desde Admin', '{\"id_contrato\":\"2\",\"id_ciclo\":3,\"id_periodo\":\"5\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2026-11-27\",\"fecha_servicio_fin\":\"2026-11-30\",\"es_prorrateada\":1,\"dias_facturados\":4,\"total\":10533}'),
(30, 1, 'factura', '5', 'DESACTIVAR', '2026-11-27 23:11:39', NULL, NULL),
(31, 1, 'ciclo_facturacion', '4', 'CREAR', '2026-11-27 23:12:26', NULL, '{\"nombre\":\"Mitad de mes\",\"dia_inicio\":15,\"dias_vencimiento\":10,\"prorratear_primer_mes\":true,\"operacion\":\"crear\",\"id_ciclo\":null}'),
(32, 1, 'factura', '3', 'ELIMINAR_PERMANENTEMENTE', '2026-11-27 23:19:51', NULL, '{\"entidad\":\"facturas\",\"estado_anterior\":\"PENDIENTE\"}'),
(33, 1, 'factura', '5', 'ELIMINAR_PERMANENTEMENTE', '2026-11-27 23:19:56', NULL, '{\"entidad\":\"facturas\",\"estado_anterior\":\"PENDIENTE\"}'),
(34, 1, 'factura', '6', 'GENERAR_ADMIN', '2026-11-27 23:20:31', 'Generación desde Admin', '{\"id_contrato\":\"1\",\"id_ciclo\":3,\"id_periodo\":\"5\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2026-11-27\",\"fecha_servicio_fin\":\"2026-11-30\",\"es_prorrateada\":1,\"dias_facturados\":4,\"total\":10533}'),
(35, 1, 'periodo_facturacion', '6', 'GENERAR_AUTOMATICO', '2026-11-27 23:22:13', NULL, '{\"id_ciclo\":3,\"anio\":2026,\"mes\":12,\"fecha_inicio\":\"2026-12-01\",\"fecha_fin\":\"2026-12-31\"}'),
(36, 1, 'factura', '7', 'GENERAR_ADMIN', '2026-11-27 23:22:13', 'Generación desde Admin', '{\"id_contrato\":\"1\",\"id_ciclo\":3,\"id_periodo\":\"6\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2026-12-01\",\"fecha_servicio_fin\":\"2026-12-31\",\"es_prorrateada\":0,\"dias_facturados\":31,\"total\":79000}'),
(37, 1, 'periodo_facturacion', '7', 'GENERAR_AUTOMATICO', '2026-11-27 23:23:51', NULL, '{\"id_ciclo\":4,\"anio\":2026,\"mes\":11,\"fecha_inicio\":\"2026-11-15\",\"fecha_fin\":\"2026-12-14\"}'),
(38, 1, 'factura', '8', 'GENERAR_ADMIN', '2026-11-27 23:23:51', 'Generación desde Admin', '{\"id_contrato\":\"2\",\"id_ciclo\":4,\"id_periodo\":\"7\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2026-11-27\",\"fecha_servicio_fin\":\"2026-12-14\",\"es_prorrateada\":1,\"dias_facturados\":18,\"total\":47400}'),
(39, 1, 'periodo_facturacion', '8', 'GENERAR_AUTOMATICO', '2026-11-27 23:24:36', NULL, '{\"id_ciclo\":4,\"anio\":2026,\"mes\":12,\"fecha_inicio\":\"2026-12-15\",\"fecha_fin\":\"2027-01-14\"}'),
(40, 1, 'factura', '9', 'GENERAR_ADMIN', '2026-11-27 23:24:36', 'Generación desde Admin', '{\"id_contrato\":\"2\",\"id_ciclo\":4,\"id_periodo\":\"8\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2026-12-15\",\"fecha_servicio_fin\":\"2027-01-14\",\"es_prorrateada\":0,\"dias_facturados\":31,\"total\":79000}'),
(41, 1, 'periodo_facturacion', '9', 'GENERAR_AUTOMATICO', '2026-11-27 23:24:54', NULL, '{\"id_ciclo\":4,\"anio\":2027,\"mes\":1,\"fecha_inicio\":\"2027-01-15\",\"fecha_fin\":\"2027-02-14\"}'),
(42, 1, 'factura', '10', 'GENERAR_ADMIN', '2026-11-27 23:24:54', 'Generación desde Admin', '{\"id_contrato\":\"2\",\"id_ciclo\":4,\"id_periodo\":\"9\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2027-01-15\",\"fecha_servicio_fin\":\"2027-02-14\",\"es_prorrateada\":0,\"dias_facturados\":31,\"total\":79000}'),
(43, 1, 'plan', '2', 'EDITAR', '2026-11-29 13:17:18', NULL, '{\"nombre\":\"Plan 200 Mbps\",\"velocidad\":\"200 Mbps\",\"precio\":\"79000.00\",\"descripcion\":\"Navegación fluida para múltiples dispositivos.\",\"vigencia_inicio\":\"2026-11-29\",\"vigencia_fin\":\"2027-03-05\",\"estado\":\"ACTIVO\"}'),
(44, 4, 'ticket', '2', 'EDITAR', '2026-11-29 13:32:46', NULL, '{\"estado\":\"PENDIENTE\",\"estado_anterior\":\"ABIERTO\",\"estado_nuevo\":\"PENDIENTE\",\"observacion_gestion\":\"Cliente no contesta\"}'),
(45, 1, 'rol', '6', 'CREAR', '2026-11-29 13:38:18', NULL, '{\"nombre\":\"RECAUDO\",\"descripcion\":\"Administrador de recaudo\",\"estado\":\"ACTIVO\"}'),
(46, 1, 'rol', '5', 'DESACTIVAR', '2026-11-29 13:38:41', NULL, NULL),
(47, 1, 'usuario', '6', 'CREAR', '2026-11-29 13:39:56', NULL, '{\"id_rol\":\"6\",\"correo\":\"norbeyrecaudo@globalconexit.com\",\"estado\":\"ACTIVO\"}'),
(48, 1, 'usuario', '6', 'EDITAR', '2026-11-29 13:41:08', NULL, '{\"id_rol\":\"6\",\"correo\":\"norbeyrecaudo@globalconexit.com\",\"estado\":\"ACTIVO\"}'),
(49, 1, 'rol', '6', 'DESACTIVAR', '2026-11-29 13:55:30', NULL, NULL),
(50, 1, 'usuario', '6', 'DESACTIVAR', '2026-11-29 23:56:51', NULL, NULL),
(51, 4, 'orden_servicio', '1', 'CREAR', '2026-11-30 00:12:15', NULL, '{\"id_contrato\":\"2\",\"id_direccion\":\"2\",\"tipo\":\"INSTALACION\",\"descripcion\":\"NULL\",\"prioridad\":\"MEDIA\"}'),
(52, 3, 'ticket', '2', 'EDITAR', '2026-11-30 00:17:07', NULL, '{\"estado\":\"CERRADO\",\"estado_anterior\":\"PENDIENTE\",\"estado_nuevo\":\"CERRADO\",\"observacion_gestion\":\"cerrado\"}'),
(53, 4, 'cliente', '1', 'EDITAR', '2026-11-30 00:36:47', NULL, '{\"nombres\":\"NORBEY VALENCIA\",\"telefono\":\"3100000000\",\"correo\":\"nor@gmail.com\"}'),
(54, 1, 'factura', '11', 'GENERAR_ADMIN', '2026-11-30 00:38:44', 'Generación desde Admin', '{\"id_contrato\":\"1\",\"id_ciclo\":4,\"id_periodo\":\"9\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2027-01-15\",\"fecha_servicio_fin\":\"2027-02-14\",\"es_prorrateada\":0,\"dias_facturados\":31,\"total\":79000}'),
(55, 1, 'periodo_facturacion', '10', 'GENERAR_AUTOMATICO', '2026-11-30 00:39:49', NULL, '{\"id_ciclo\":4,\"anio\":2027,\"mes\":2,\"fecha_inicio\":\"2027-02-15\",\"fecha_fin\":\"2027-03-14\"}'),
(56, 1, 'factura', '12', 'GENERAR_ADMIN', '2026-11-30 00:39:49', 'Generación desde Admin', '{\"id_contrato\":\"2\",\"id_ciclo\":4,\"id_periodo\":\"10\",\"fecha_activacion\":\"2026-11-27\",\"fecha_servicio_inicio\":\"2027-02-15\",\"fecha_servicio_fin\":\"2027-03-14\",\"es_prorrateada\":0,\"dias_facturados\":28,\"total\":79000}'),
(57, NULL, 'solicitud_servicio', '3', 'CREAR', '2026-12-03 03:11:12', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-12-02T22:11:12-05:00\"}'),
(58, 1, 'usuario', '7', 'CREAR', '2026-12-03 03:12:26', NULL, '{\"id_rol\":\"1\",\"correo\":\"sebasosorio061@gmail.com\",\"estado\":\"ACTIVO\"}'),
(59, NULL, 'solicitud_servicio', '4', 'CREAR', '2026-12-03 03:44:55', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-12-02T22:44:55-05:00\"}'),
(60, NULL, 'solicitud_servicio', '5', 'CREAR', '2026-12-03 03:45:21', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-12-02T22:45:21-05:00\"}'),
(61, NULL, 'solicitud_servicio', '6', 'CREAR', '2026-12-03 03:51:03', NULL, '{\"tipo_solicitud\":\"CONTRATACION\",\"autorizacion_comercial\":true,\"autorizacion_comercial_fecha\":\"2026-12-02T22:51:03-05:00\"}'),
(62, 1, 'usuario', '8', 'CREAR', '2026-12-03 04:24:20', NULL, '{\"correo\":\"andres.ramirez@example.com\",\"id_rol\":4}'),
(63, 1, 'cliente', '3', 'CREAR', '2026-12-03 04:24:20', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"1035847291\",\"nombres\":\"Andrés Felipe Ramírez Torres\",\"telefono\":\"3105827461\",\"correo\":\"andres.ramirez@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"8\",\"numero_cliente\":\"CLI-000003\"}'),
(64, 1, 'usuario', '9', 'CREAR', '2026-12-03 04:25:25', NULL, '{\"correo\":\"laura.gomez@example.com\",\"id_rol\":4}'),
(65, 1, 'cliente', '4', 'CREAR', '2026-12-03 04:25:25', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"1029471836\",\"nombres\":\"Laura Camila Gómez Restrepo\",\"telefono\":\"3157294830\",\"correo\":\"laura.gomez@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"9\",\"numero_cliente\":\"CLI-000004\"}'),
(66, 1, 'usuario', '10', 'CREAR', '2026-12-03 04:27:21', NULL, '{\"correo\":\"daniel.martinez@example.com\",\"id_rol\":4}'),
(67, 1, 'cliente', '5', 'CREAR', '2026-12-03 04:27:21', NULL, '{\"tipo_documento\":\"CE\",\"numero_documento\":\"1005837294\",\"nombres\":\"Daniel Esteban Martínez López\",\"telefono\":\"1005837294\",\"correo\":\"daniel.martinez@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"10\",\"numero_cliente\":\"CLI-000005\"}'),
(68, 1, 'usuario', '11', 'CREAR', '2026-12-03 04:29:45', NULL, '{\"correo\":\"mariana.castro@example.com\",\"id_rol\":4}'),
(69, 1, 'cliente', '6', 'CREAR', '2026-12-03 04:29:45', NULL, '{\"tipo_documento\":\"PASAPORTE\",\"numero_documento\":\"1047293851\",\"nombres\":\"Mariana Alejandra Castro Ruiz\",\"telefono\":\"3008471926\",\"correo\":\"mariana.castro@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"11\",\"numero_cliente\":\"CLI-000006\"}'),
(70, 1, 'usuario', '12', 'CREAR', '2026-12-03 04:32:42', NULL, '{\"correo\":\"juan.herrera@example.com\",\"id_rol\":4}'),
(71, 1, 'cliente', '7', 'CREAR', '2026-12-03 04:32:42', NULL, '{\"tipo_documento\":\"NIT\",\"numero_documento\":\"1019283746\",\"nombres\":\"Juan Sebastián Herrera Díaz\",\"telefono\":\"3125839471\",\"correo\":\"juan.herrera@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"12\",\"numero_cliente\":\"CLI-000007\"}'),
(72, 1, 'usuario', '13', 'CREAR', '2026-12-03 04:33:43', NULL, '{\"correo\":\"valentina.torres@example.com\",\"id_rol\":4}'),
(73, 1, 'cliente', '8', 'CREAR', '2026-12-03 04:33:43', NULL, '{\"tipo_documento\":\"TI\",\"numero_documento\":\"1037482915\",\"nombres\":\"Valentina Sofía Torres Medina\",\"telefono\":\"3164928375\",\"correo\":\"valentina.torres@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"13\",\"numero_cliente\":\"CLI-000008\"}'),
(74, 1, 'usuario', '14', 'CREAR', '2026-12-03 04:34:43', NULL, '{\"correo\":\"nicolas.vargas@example.com\",\"id_rol\":4}'),
(75, 1, 'cliente', '9', 'CREAR', '2026-12-03 04:34:43', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"1028374659\",\"nombres\":\"Nicolás Alejandro Vargas Peña\",\"telefono\":\"3017294856\",\"correo\":\"nicolas.vargas@example.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"14\",\"numero_cliente\":\"CLI-000009\"}'),
(76, 1, 'usuario', '15', 'CREAR', '2026-12-03 04:40:19', NULL, '{\"correo\":\"stivenvalenciav07@gmail.com\",\"id_rol\":4}'),
(77, 1, 'cliente', '10', 'CREAR', '2026-12-03 04:40:19', NULL, '{\"tipo_documento\":\"CC\",\"numero_documento\":\"1002948573\",\"nombres\":\"Juan Stiven Paloma Valencia\",\"telefono\":\"3114634800\",\"correo\":\"stivenvalenciav07@gmail.com\",\"estado\":\"ACTIVO\",\"id_usuario\":\"15\",\"numero_cliente\":\"CLI-000010\"}'),
(78, 1, 'usuario', '16', 'CREAR', '2026-12-03 04:43:03', NULL, '{\"id_rol\":\"1\",\"correo\":\"davidarias8240@gmail.com\",\"estado\":\"ACTIVO\"}'),
(79, 1, 'notificacion', '6', 'CREAR', '2026-12-03 04:43:17', NULL, '{\"id_usuario\":\"15\",\"asunto\":\"Cambio contraseña\",\"mensaje\":\"Se le cambio la contraseña de manera manual por necesidad a este usuario\",\"canal\":\"CORREO\",\"estado_entrega\":\"ENVIADA\",\"fecha_lectura\":\"2026-12-02 23:43\"}'),
(80, 1, 'notificacion', '7', 'CREAR', '2026-12-03 04:44:32', NULL, '{\"id_usuario\":\"7\",\"asunto\":\"Ticket Dengado\",\"mensaje\":\"Solicitud Completamente falsa\",\"canal\":\"WHATSAPP\",\"estado_entrega\":\"PENDIENTE\",\"fecha_lectura\":\"2026-12-18 23:44\"}'),
(81, 1, 'usuario', '17', 'CREAR', '2026-12-03 04:44:46', NULL, '{\"id_rol\":\"3\",\"correo\":\"mrtecnico@globalconexit.com\",\"estado\":\"ACTIVO\"}'),
(82, 1, 'notificacion', '8', 'CREAR', '2026-12-03 04:45:28', NULL, '{\"id_usuario\":\"12\",\"asunto\":\"Ticket Solucionado\",\"mensaje\":\"Ticket respondido de manera satisfactoria despues de que el usuario ayudara con los datos pedidos\",\"canal\":\"WHATSAPP\",\"estado_entrega\":\"ENTREGADA\",\"fecha_lectura\":\"2026-12-23 23:45\"}'),
(83, 1, 'notificacion', '9', 'CREAR', '2026-12-03 04:47:58', NULL, '{\"id_usuario\":\"12\",\"asunto\":\"Ticker Cerrado\",\"mensaje\":\"La persona fue agresiva durante todo el proceso y no nos permitio acabar\",\"canal\":\"APP\",\"estado_entrega\":\"PENDIENTE\",\"fecha_lectura\":\"2026-12-25 23:47\"}'),
(84, 1, 'notificacion', '10', 'CREAR', '2026-12-03 04:48:49', NULL, '{\"id_usuario\":\"13\",\"asunto\":\"Ticket Pendiente\",\"mensaje\":\"Llamada a tecnicos debido a fallos constantes en el servicio\",\"canal\":\"SMS\",\"estado_entrega\":\"PENDIENTE\",\"fecha_lectura\":\"2026-12-17 23:48\"}'),
(85, 1, 'contrato', '3', 'CREAR', '2026-12-03 04:52:03', NULL, '{\"id_cliente\":\"3\",\"id_direccion\":\"3\",\"id_plan\":\"3\",\"fecha_inicio\":\"2026-12-02\",\"fecha_fin\":\"2027-12-02\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}'),
(86, 1, 'contrato', '4', 'CREAR', '2026-12-03 04:52:48', NULL, '{\"id_cliente\":\"4\",\"id_direccion\":\"4\",\"id_plan\":\"1\",\"fecha_inicio\":\"2026-12-02\",\"fecha_fin\":\"2027-12-02\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}'),
(87, 1, 'contrato', '5', 'CREAR', '2026-12-03 04:54:19', NULL, '{\"id_cliente\":\"5\",\"id_direccion\":\"5\",\"id_plan\":\"3\",\"fecha_inicio\":\"2026-12-02\",\"fecha_fin\":\"2027-12-02\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}'),
(88, 1, 'contrato', '6', 'CREAR', '2026-12-03 04:55:41', NULL, '{\"id_cliente\":\"6\",\"id_direccion\":\"6\",\"id_plan\":\"2\",\"fecha_inicio\":\"2026-12-02\",\"fecha_fin\":\"2027-12-02\",\"estado\":\"ACTIVO\",\"motivo_estado\":\"NULL\"}');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ciclo_facturacion`
--

CREATE TABLE `ciclo_facturacion` (
  `id_ciclo` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `dia_inicio` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `dias_vencimiento` smallint(5) UNSIGNED NOT NULL DEFAULT 10,
  `prorratear_primer_mes` tinyint(1) NOT NULL DEFAULT 1,
  `estado` enum('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `ciclo_facturacion`
--

INSERT INTO `ciclo_facturacion` (`id_ciclo`, `nombre`, `dia_inicio`, `dias_vencimiento`, `prorratear_primer_mes`, `estado`, `fecha_creacion`, `fecha_actualizacion`) VALUES
(3, 'Inicio de mes', 1, 10, 1, 'ACTIVO', '2026-11-27 22:32:29', '2026-11-27 22:32:29'),
(4, 'Mitad de mes', 15, 10, 1, 'ACTIVO', '2026-11-27 23:12:26', '2026-11-27 23:12:26');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cliente`
--

CREATE TABLE `cliente` (
  `id_cliente` int(10) UNSIGNED NOT NULL,
  `id_usuario` int(10) UNSIGNED DEFAULT NULL,
  `numero_cliente` varchar(30) NOT NULL,
  `tipo_documento` enum('CC','CE','NIT','TI','PASAPORTE','OTRO') NOT NULL,
  `numero_documento` varchar(30) NOT NULL,
  `nombres` varchar(120) NOT NULL,
  `telefono` varchar(30) DEFAULT NULL,
  `correo` varchar(150) DEFAULT NULL,
  `estado` enum('ACTIVO','INACTIVO','SUSPENDIDO') NOT NULL DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `cliente`
--

INSERT INTO `cliente` (`id_cliente`, `id_usuario`, `numero_cliente`, `tipo_documento`, `numero_documento`, `nombres`, `telefono`, `correo`, `estado`) VALUES
(1, 2, 'CLI-000001', 'CC', '1026157592', 'NORBEY VALENCIA', '3100000000', 'nor@gmail.com', 'ACTIVO'),
(2, 5, 'CLI-000002', 'CC', '123456789', 'PRUEBA DOS', '1000000000', 'NO@NO.COM', 'ACTIVO'),
(3, 8, 'CLI-000003', 'CC', '1035847291', 'Andrés Felipe Ramírez Torres', '3105827461', 'andres.ramirez@example.com', 'ACTIVO'),
(4, 9, 'CLI-000004', 'CC', '1029471836', 'Laura Camila Gómez Restrepo', '3157294830', 'laura.gomez@example.com', 'ACTIVO'),
(5, 10, 'CLI-000005', 'CE', '1005837294', 'Daniel Esteban Martínez López', '1005837294', 'daniel.martinez@example.com', 'ACTIVO'),
(6, 11, 'CLI-000006', 'PASAPORTE', '1047293851', 'Mariana Alejandra Castro Ruiz', '3008471926', 'mariana.castro@example.com', 'ACTIVO'),
(7, 12, 'CLI-000007', 'NIT', '1019283746', 'Juan Sebastián Herrera Díaz', '3125839471', 'juan.herrera@example.com', 'ACTIVO'),
(8, 13, 'CLI-000008', 'TI', '1037482915', 'Valentina Sofía Torres Medina', '3164928375', 'valentina.torres@example.com', 'ACTIVO'),
(9, 14, 'CLI-000009', 'CC', '1028374659', 'Nicolás Alejandro Vargas Peña', '3017294856', 'nicolas.vargas@example.com', 'ACTIVO'),
(10, 15, 'CLI-000010', 'CC', '1002948573', 'Juan Stiven Paloma Valencia', '3114634800', 'stivenvalenciav07@gmail.com', 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `contrato`
--

CREATE TABLE `contrato` (
  `id_contrato` int(10) UNSIGNED NOT NULL,
  `id_cliente` int(10) UNSIGNED NOT NULL,
  `id_direccion` int(10) UNSIGNED NOT NULL,
  `id_plan` int(10) UNSIGNED NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date DEFAULT NULL,
  `estado` enum('ACTIVO','SUSPENDIDO','CANCELADO','FINALIZADO') NOT NULL DEFAULT 'ACTIVO',
  `motivo_estado` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `contrato`
--

INSERT INTO `contrato` (`id_contrato`, `id_cliente`, `id_direccion`, `id_plan`, `fecha_inicio`, `fecha_fin`, `estado`, `motivo_estado`) VALUES
(1, 1, 1, 2, '2026-11-27', '2026-12-05', 'ACTIVO', 'NULL'),
(2, 2, 2, 2, '2026-11-27', '2027-01-15', 'ACTIVO', 'NULL'),
(3, 3, 3, 3, '2026-12-02', '2027-12-02', 'ACTIVO', 'NULL'),
(4, 4, 4, 1, '2026-12-02', '2027-12-02', 'ACTIVO', 'NULL'),
(5, 5, 5, 3, '2026-12-02', '2027-12-02', 'ACTIVO', 'NULL'),
(6, 6, 6, 2, '2026-12-02', '2027-12-02', 'ACTIVO', 'NULL');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `direccion`
--

CREATE TABLE `direccion` (
  `id_direccion` int(10) UNSIGNED NOT NULL,
  `id_cliente` int(10) UNSIGNED NOT NULL,
  `direccion` varchar(255) NOT NULL,
  `ciudad` varchar(100) NOT NULL,
  `departamento` varchar(100) NOT NULL,
  `referencia` varchar(255) DEFAULT NULL,
  `estado` enum('ACTIVA','INACTIVA') NOT NULL DEFAULT 'ACTIVA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `direccion`
--

INSERT INTO `direccion` (`id_direccion`, `id_cliente`, `direccion`, `ciudad`, `departamento`, `referencia`, `estado`) VALUES
(1, 1, 'cl 26 # 50-25', 'argelia', 'antioqua', 'casa', 'ACTIVA'),
(2, 2, 'CL 26', 'ASSS', 'AASS', 'QWWW', 'ACTIVA'),
(3, 3, 'Calle 12 # 15-34', 'Medellin', 'Antioquia', 'Apartamento', 'ACTIVA'),
(4, 4, 'Carrera 45 # 23-18', 'Bogotá', 'Cundinamarca', '2DO PISO', 'ACTIVA'),
(5, 5, 'Calle 30 # 18-52', 'Cali', 'Valle del Cauca', 'Casa', 'ACTIVA'),
(6, 6, 'Carrera 8 # 12-45', 'Pereira', 'Risaralda', 'CONJUNTO', 'ACTIVA'),
(7, 7, 'Calle 20 # 10-65', 'Manizales', 'Caldas', 'Porton Amarillo', 'ACTIVA'),
(8, 8, 'Carrera 25 # 14-30', 'Bucaramanga', 'Santander', 'Casa Azul', 'ACTIVA'),
(9, 9, 'Calle 16 # 22-41', 'Armenia', 'Quindío', 'Casa', 'ACTIVA'),
(10, 10, 'CALLE CALIENTE #2-52', 'Sonson', 'Antioquia', 'LA CALZADA', 'ACTIVA');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `factura`
--

CREATE TABLE `factura` (
  `id_factura` int(10) UNSIGNED NOT NULL,
  `id_contrato` int(10) UNSIGNED NOT NULL,
  `id_periodo` int(10) UNSIGNED NOT NULL,
  `fecha_servicio_inicio` date NOT NULL,
  `fecha_servicio_fin` date NOT NULL,
  `es_prorrateada` tinyint(1) NOT NULL DEFAULT 0,
  `dias_facturados` smallint(5) UNSIGNED NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `numero` varchar(50) NOT NULL,
  `fecha_emision` date NOT NULL,
  `fecha_vencimiento` date NOT NULL,
  `total` decimal(12,2) NOT NULL,
  `saldo` decimal(12,2) NOT NULL,
  `estado` enum('PENDIENTE','PAGADA','VENCIDA','ANULADA') NOT NULL DEFAULT 'PENDIENTE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `factura`
--

INSERT INTO `factura` (`id_factura`, `id_contrato`, `id_periodo`, `fecha_servicio_inicio`, `fecha_servicio_fin`, `es_prorrateada`, `dias_facturados`, `descripcion`, `numero`, `fecha_emision`, `fecha_vencimiento`, `total`, `saldo`, `estado`) VALUES
(6, 1, 5, '2026-11-27', '2026-11-30', 1, 4, 'Plan 900 Mbps - Prorrateo del 27/11/2026 al 30/11/2026 (4 días)', 'AUTO-1-20261101', '2026-11-27', '2026-12-07', 10533.00, 10533.00, 'PENDIENTE'),
(7, 1, 6, '2026-12-01', '2026-12-31', 0, 31, 'Plan 900 Mbps - Servicio del 01/12/2026 al 31/12/2026 (31 días)', 'AUTO-1-20261201', '2026-11-27', '2026-12-07', 79000.00, 79000.00, 'PENDIENTE'),
(8, 2, 7, '2026-11-27', '2026-12-14', 1, 18, 'Plan 900 Mbps - Prorrateo del 27/11/2026 al 14/12/2026 (18 días)', 'AUTO-2-20261115', '2026-11-27', '2026-12-07', 47400.00, 47400.00, 'PENDIENTE'),
(9, 2, 8, '2026-12-15', '2027-01-14', 0, 31, 'Plan 900 Mbps - Servicio del 15/12/2026 al 14/01/2027 (31 días)', 'AUTO-2-20261215', '2026-11-27', '2027-01-07', 79000.00, 79000.00, 'PENDIENTE'),
(10, 2, 9, '2027-01-15', '2027-02-14', 0, 31, 'Plan 900 Mbps - Servicio del 15/01/2027 al 14/02/2027 (31 días)', 'AUTO-2-20270115', '2026-11-27', '2027-02-07', 79000.00, 79000.00, 'PENDIENTE'),
(11, 1, 9, '2027-01-15', '2027-02-14', 0, 31, 'Plan 200 Mbps - Servicio del 15/01/2027 al 14/02/2027 (31 días)', 'AUTO-1-20270115', '2026-11-30', '2027-02-10', 79000.00, 79000.00, 'PENDIENTE'),
(12, 2, 10, '2027-02-15', '2027-03-14', 0, 28, 'Plan 200 Mbps - Servicio del 15/02/2027 al 14/03/2027 (28 días)', 'AUTO-2-20270215', '2026-11-30', '2027-03-10', 79000.00, 79000.00, 'PENDIENTE');

--
-- Disparadores `factura`
--
DELIMITER $$
CREATE TRIGGER `factura_bi_sin_solapamiento` BEFORE INSERT ON `factura` FOR EACH ROW BEGIN
    DECLARE v_guard TINYINT UNSIGNED;
    DECLARE v_solapadas INT DEFAULT 0;
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;

    IF NEW.estado <> 'ANULADA' THEN
        SELECT id INTO v_guard
        FROM periodo_solapamiento_guard
        WHERE id = 1
        FOR UPDATE;

        SELECT fecha_inicio, fecha_fin INTO v_inicio, v_fin
        FROM periodo_facturacion
        WHERE id_periodo = NEW.id_periodo;

        SELECT COUNT(*) INTO v_solapadas
        FROM factura f
        INNER JOIN periodo_facturacion p ON p.id_periodo = f.id_periodo
        WHERE f.id_contrato = NEW.id_contrato
          AND f.estado <> 'ANULADA'
          AND p.fecha_inicio <= v_fin
          AND p.fecha_fin >= v_inicio;
        IF v_solapadas > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'El contrato ya tiene una factura para días solapados';
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `factura_bi_validar_fechas_servicio` BEFORE INSERT ON `factura` FOR EACH ROW BEGIN
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;

    SELECT fecha_inicio, fecha_fin INTO v_inicio, v_fin
    FROM periodo_facturacion
    WHERE id_periodo = NEW.id_periodo;

    IF v_inicio IS NULL OR v_fin IS NULL
        OR NEW.fecha_servicio_inicio < v_inicio
        OR NEW.fecha_servicio_fin > v_fin
        OR NEW.fecha_servicio_fin < NEW.fecha_servicio_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas de servicio de la factura deben estar dentro del per??odo';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `factura_bu_sin_solapamiento` BEFORE UPDATE ON `factura` FOR EACH ROW BEGIN
    DECLARE v_guard TINYINT UNSIGNED;
    DECLARE v_solapadas INT DEFAULT 0;
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;

    IF NEW.estado <> 'ANULADA' THEN
        SELECT id INTO v_guard
        FROM periodo_solapamiento_guard
        WHERE id = 1
        FOR UPDATE;

        SELECT fecha_inicio, fecha_fin INTO v_inicio, v_fin
        FROM periodo_facturacion
        WHERE id_periodo = NEW.id_periodo;

        SELECT COUNT(*) INTO v_solapadas
        FROM factura f
        INNER JOIN periodo_facturacion p ON p.id_periodo = f.id_periodo
        WHERE f.id_contrato = NEW.id_contrato
          AND f.id_factura <> NEW.id_factura
          AND f.estado <> 'ANULADA'
          AND p.fecha_inicio <= v_fin
          AND p.fecha_fin >= v_inicio;
        IF v_solapadas > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'El contrato ya tiene una factura para días solapados';
        END IF;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `factura_bu_validar_fechas_servicio` BEFORE UPDATE ON `factura` FOR EACH ROW BEGIN
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;

    SELECT fecha_inicio, fecha_fin INTO v_inicio, v_fin
    FROM periodo_facturacion
    WHERE id_periodo = NEW.id_periodo;

    IF v_inicio IS NULL OR v_fin IS NULL
        OR NEW.fecha_servicio_inicio < v_inicio
        OR NEW.fecha_servicio_fin > v_fin
        OR NEW.fecha_servicio_fin < NEW.fecha_servicio_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas de servicio de la factura deben estar dentro del per??odo';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `intento_pago_wompi`
--

CREATE TABLE `intento_pago_wompi` (
  `id_intento` bigint(20) UNSIGNED NOT NULL,
  `id_factura` int(10) UNSIGNED NOT NULL,
  `referencia` varchar(100) NOT NULL,
  `wompi_transaction_id` varchar(100) DEFAULT NULL,
  `amount_in_cents` bigint(20) UNSIGNED NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'COP',
  `estado` enum('PENDING','APPROVED','DECLINED','ERROR','VOIDED','APPROVED_REVIEW') NOT NULL DEFAULT 'PENDING',
  `id_pago` int(10) UNSIGNED DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_actualizacion` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `interaccion`
--

CREATE TABLE `interaccion` (
  `id_interaccion` int(10) UNSIGNED NOT NULL,
  `id_cliente` int(10) UNSIGNED NOT NULL,
  `id_ticket` int(10) UNSIGNED DEFAULT NULL,
  `id_orden` int(10) UNSIGNED DEFAULT NULL,
  `id_usuario` int(10) UNSIGNED DEFAULT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `canal` enum('TELEFONO','CORREO','WHATSAPP','CHAT','PRESENCIAL','OTRO') NOT NULL,
  `razon` varchar(200) NOT NULL,
  `descripcion` text NOT NULL,
  `accion_pendiente` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `interaccion`
--

INSERT INTO `interaccion` (`id_interaccion`, `id_cliente`, `id_ticket`, `id_orden`, `id_usuario`, `fecha`, `canal`, `razon`, `descripcion`, `accion_pendiente`) VALUES
(1, 1, 1, NULL, 4, '2026-11-27 21:05:37', 'OTRO', 'CAMBIO_ESTADO_TICKET', 'se llama y no contesta', 'ESTADO|ABIERTO|PENDIENTE'),
(2, 2, 2, NULL, 4, '2026-11-29 13:32:46', 'OTRO', 'CAMBIO_ESTADO_TICKET', 'Cliente no contesta', 'ESTADO|ABIERTO|PENDIENTE'),
(3, 2, 2, NULL, 3, '2026-11-30 00:17:07', 'OTRO', 'CAMBIO_ESTADO_TICKET', 'cerrado', 'ESTADO|PENDIENTE|CERRADO'),
(4, 3, NULL, NULL, 1, '2026-12-03 04:24:20', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: CC. numero documento: 1035847291. nombres: Andrés Felipe Ramírez Torres. telefono: 3105827461. correo: andres.ramirez@example.com. estado: ACTIVO. id usuario: 8. numero cliente: CLI-000003.', NULL),
(5, 4, NULL, NULL, 1, '2026-12-03 04:25:25', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: CC. numero documento: 1029471836. nombres: Laura Camila Gómez Restrepo. telefono: 3157294830. correo: laura.gomez@example.com. estado: ACTIVO. id usuario: 9. numero cliente: CLI-000004.', NULL),
(6, 5, NULL, NULL, 1, '2026-12-03 04:27:21', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: CE. numero documento: 1005837294. nombres: Daniel Esteban Martínez López. telefono: 1005837294. correo: daniel.martinez@example.com. estado: ACTIVO. id usuario: 10. numero cliente: CLI-000005.', NULL),
(7, 6, NULL, NULL, 1, '2026-12-03 04:29:45', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: PASAPORTE. numero documento: 1047293851. nombres: Mariana Alejandra Castro Ruiz. telefono: 3008471926. correo: mariana.castro@example.com. estado: ACTIVO. id usuario: 11. numero cliente: CLI-000006.', NULL),
(8, 7, NULL, NULL, 1, '2026-12-03 04:32:42', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: NIT. numero documento: 1019283746. nombres: Juan Sebastián Herrera Díaz. telefono: 3125839471. correo: juan.herrera@example.com. estado: ACTIVO. id usuario: 12. numero cliente: CLI-000007.', NULL),
(9, 8, NULL, NULL, 1, '2026-12-03 04:33:43', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: TI. numero documento: 1037482915. nombres: Valentina Sofía Torres Medina. telefono: 3164928375. correo: valentina.torres@example.com. estado: ACTIVO. id usuario: 13. numero cliente: CLI-000008.', NULL),
(10, 9, NULL, NULL, 1, '2026-12-03 04:34:43', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: CC. numero documento: 1028374659. nombres: Nicolás Alejandro Vargas Peña. telefono: 3017294856. correo: nicolas.vargas@example.com. estado: ACTIVO. id usuario: 14. numero cliente: CLI-000009.', NULL),
(11, 10, NULL, NULL, 1, '2026-12-03 04:40:19', 'OTRO', 'CAMBIO_CLIENTE_CREAR', 'Se creó cliente. tipo documento: CC. numero documento: 1002948573. nombres: Juan Stiven Paloma Valencia. telefono: 3114634800. correo: stivenvalenciav07@gmail.com. estado: ACTIVO. id usuario: 15. numero cliente: CLI-000010.', NULL),
(12, 10, NULL, NULL, 1, '2026-12-03 04:43:17', 'OTRO', 'CAMBIO_NOTIFICACION_CREAR', 'Se creó notificación. id usuario: 15. asunto: Cambio contraseña. mensaje: Se le cambio la contraseña de manera manual por necesidad a este usuario. canal: CORREO. estado entrega: ENVIADA. fecha lectura: 2026-12-02 23:43.', NULL),
(13, 7, NULL, NULL, 1, '2026-12-03 04:45:28', 'OTRO', 'CAMBIO_NOTIFICACION_CREAR', 'Se creó notificación. id usuario: 12. asunto: Ticket Solucionado. mensaje: Ticket respondido de manera satisfactoria despues de que el usuario ayudara con los datos pedidos. canal: WHATSAPP. estado entrega: ENTREGADA. fecha lectura: 2026-12-23 23:45.', NULL),
(14, 7, NULL, NULL, 1, '2026-12-03 04:47:58', 'OTRO', 'CAMBIO_NOTIFICACION_CREAR', 'Se creó notificación. id usuario: 12. asunto: Ticker Cerrado. mensaje: La persona fue agresiva durante todo el proceso y no nos permitio acabar. canal: APP. estado entrega: PENDIENTE. fecha lectura: 2026-12-25 23:47.', NULL),
(15, 8, NULL, NULL, 1, '2026-12-03 04:48:49', 'OTRO', 'CAMBIO_NOTIFICACION_CREAR', 'Se creó notificación. id usuario: 13. asunto: Ticket Pendiente. mensaje: Llamada a tecnicos debido a fallos constantes en el servicio. canal: SMS. estado entrega: PENDIENTE. fecha lectura: 2026-12-17 23:48.', NULL),
(16, 3, NULL, NULL, 1, '2026-12-03 04:52:03', 'OTRO', 'CAMBIO_CONTRATO_CREAR', 'Se creó contrato. id cliente: 3. id direccion: 3. id plan: 3. fecha inicio: 2026-12-02. fecha fin: 2027-12-02. estado: ACTIVO. motivo estado: NULL.', NULL),
(17, 4, NULL, NULL, 1, '2026-12-03 04:52:48', 'OTRO', 'CAMBIO_CONTRATO_CREAR', 'Se creó contrato. id cliente: 4. id direccion: 4. id plan: 1. fecha inicio: 2026-12-02. fecha fin: 2027-12-02. estado: ACTIVO. motivo estado: NULL.', NULL),
(18, 5, NULL, NULL, 1, '2026-12-03 04:54:19', 'OTRO', 'CAMBIO_CONTRATO_CREAR', 'Se creó contrato. id cliente: 5. id direccion: 5. id plan: 3. fecha inicio: 2026-12-02. fecha fin: 2027-12-02. estado: ACTIVO. motivo estado: NULL.', NULL),
(19, 6, NULL, NULL, 1, '2026-12-03 04:55:41', 'OTRO', 'CAMBIO_CONTRATO_CREAR', 'Se creó contrato. id cliente: 6. id direccion: 6. id plan: 2. fecha inicio: 2026-12-02. fecha fin: 2027-12-02. estado: ACTIVO. motivo estado: NULL.', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificacion`
--

CREATE TABLE `notificacion` (
  `id_notificacion` int(10) UNSIGNED NOT NULL,
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `asunto` varchar(200) NOT NULL,
  `mensaje` text NOT NULL,
  `canal` enum('CORREO','SMS','WHATSAPP','APP','OTRO') NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `estado_entrega` enum('PENDIENTE','ENVIADA','ENTREGADA','FALLIDA') NOT NULL DEFAULT 'PENDIENTE',
  `fecha_lectura` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `notificacion`
--

INSERT INTO `notificacion` (`id_notificacion`, `id_usuario`, `asunto`, `mensaje`, `canal`, `fecha`, `estado_entrega`, `fecha_lectura`) VALUES
(1, 2, 'Ticket #1 recibido', 'Tu ticket fue recibido correctamente.', 'APP', '2026-11-27 20:56:08', 'PENDIENTE', NULL),
(2, 2, 'Actualización del ticket #1', 'Necesitamos información adicional para continuar.', 'APP', '2026-11-27 21:05:37', 'PENDIENTE', NULL),
(3, 5, 'Ticket #2 recibido', 'Tu ticket fue recibido correctamente.', 'APP', '2026-11-29 13:14:39', 'PENDIENTE', NULL),
(4, 5, 'Actualización del ticket #2', 'Necesitamos información adicional para continuar.', 'APP', '2026-11-29 13:32:46', 'PENDIENTE', NULL),
(5, 5, 'Actualización del ticket #2', 'La gestión de tu ticket fue cerrada.', 'APP', '2026-11-30 00:17:07', 'PENDIENTE', NULL),
(6, 15, 'Cambio contraseña', 'Se le cambio la contraseña de manera manual por necesidad a este usuario', 'CORREO', '2026-12-03 04:43:17', 'ENVIADA', '2026-12-02 23:43:00'),
(7, 7, 'Ticket Dengado', 'Solicitud Completamente falsa', 'WHATSAPP', '2026-12-03 04:44:32', 'PENDIENTE', '2026-12-18 23:44:00'),
(8, 12, 'Ticket Solucionado', 'Ticket respondido de manera satisfactoria despues de que el usuario ayudara con los datos pedidos', 'WHATSAPP', '2026-12-03 04:45:28', 'ENTREGADA', '2026-12-23 23:45:00'),
(9, 12, 'Ticker Cerrado', 'La persona fue agresiva durante todo el proceso y no nos permitio acabar', 'APP', '2026-12-03 04:47:58', 'PENDIENTE', '2026-12-25 23:47:00'),
(10, 13, 'Ticket Pendiente', 'Llamada a tecnicos debido a fallos constantes en el servicio', 'SMS', '2026-12-03 04:48:49', 'PENDIENTE', '2026-12-17 23:48:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `orden_servicio`
--

CREATE TABLE `orden_servicio` (
  `id_orden` int(10) UNSIGNED NOT NULL,
  `id_contrato` int(10) UNSIGNED NOT NULL,
  `id_direccion` int(10) UNSIGNED NOT NULL,
  `id_usuario_tecnico` int(10) UNSIGNED DEFAULT NULL,
  `tipo` enum('INSTALACION','REPARACION','TRASLADO','SUSPENSION','RETIRO') NOT NULL,
  `descripcion` text DEFAULT NULL,
  `prioridad` enum('BAJA','MEDIA','ALTA','URGENTE') NOT NULL DEFAULT 'MEDIA',
  `estado` enum('PENDIENTE','PROGRAMADA','EN_PROCESO','REPROGRAMADA','CERRADA','CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_programada` datetime DEFAULT NULL,
  `franja_atencion` varchar(100) DEFAULT NULL,
  `resultado` text DEFAULT NULL,
  `fecha_cierre` datetime DEFAULT NULL,
  `motivo_reprogramacion` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `orden_servicio`
--

INSERT INTO `orden_servicio` (`id_orden`, `id_contrato`, `id_direccion`, `id_usuario_tecnico`, `tipo`, `descripcion`, `prioridad`, `estado`, `fecha_creacion`, `fecha_programada`, `franja_atencion`, `resultado`, `fecha_cierre`, `motivo_reprogramacion`) VALUES
(1, 2, 2, NULL, 'INSTALACION', 'NULL', 'MEDIA', 'PENDIENTE', '2026-11-30 00:12:15', NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pago`
--

CREATE TABLE `pago` (
  `id_pago` int(10) UNSIGNED NOT NULL,
  `id_factura` int(10) UNSIGNED NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `valor` decimal(12,2) NOT NULL,
  `medio` enum('EFECTIVO','TRANSFERENCIA','PSE','TARJETA','CONSIGNACION','OTRO') NOT NULL,
  `referencia` varchar(100) DEFAULT NULL,
  `estado` enum('REGISTRADO','ANULADO','REVERSADO') NOT NULL DEFAULT 'REGISTRADO',
  `motivo_anulacion` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `periodo_facturacion`
--

CREATE TABLE `periodo_facturacion` (
  `id_periodo` int(10) UNSIGNED NOT NULL,
  `id_ciclo` int(10) UNSIGNED DEFAULT NULL,
  `anio` smallint(5) UNSIGNED DEFAULT NULL,
  `mes` tinyint(3) UNSIGNED DEFAULT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_fin` date NOT NULL,
  `fecha_vencimiento` date NOT NULL,
  `estado` enum('ABIERTO','CERRADO') NOT NULL DEFAULT 'ABIERTO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `periodo_facturacion`
--

INSERT INTO `periodo_facturacion` (`id_periodo`, `id_ciclo`, `anio`, `mes`, `fecha_inicio`, `fecha_fin`, `fecha_vencimiento`, `estado`) VALUES
(5, 3, 2026, 11, '2026-11-01', '2026-11-30', '2026-12-07', 'ABIERTO'),
(6, 3, 2026, 12, '2026-12-01', '2026-12-31', '2026-12-07', 'ABIERTO'),
(7, 4, 2026, 11, '2026-11-15', '2026-12-14', '2026-12-07', 'ABIERTO'),
(8, 4, 2026, 12, '2026-12-15', '2027-01-14', '2027-01-07', 'ABIERTO'),
(9, 4, 2027, 1, '2027-01-15', '2027-02-14', '2027-02-07', 'ABIERTO'),
(10, 4, 2027, 2, '2027-02-15', '2027-03-14', '2027-03-10', 'ABIERTO');

--
-- Disparadores `periodo_facturacion`
--
DELIMITER $$
CREATE TRIGGER `periodo_facturacion_bi` BEFORE INSERT ON `periodo_facturacion` FOR EACH ROW BEGIN
    DECLARE v_dia_inicio TINYINT UNSIGNED;
    DECLARE v_estado VARCHAR(10);
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;
    DECLARE v_guard TINYINT UNSIGNED;
    DECLARE v_solapados INT DEFAULT 0;

    IF NEW.id_ciclo IS NULL OR NEW.anio IS NULL OR NEW.mes IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Los períodos nuevos requieren ciclo, año y mes';
    END IF;

    SELECT id INTO v_guard
    FROM periodo_solapamiento_guard
    WHERE id = 1
    FOR UPDATE;

    SELECT dia_inicio, estado INTO v_dia_inicio, v_estado
    FROM ciclo_facturacion
    WHERE id_ciclo = NEW.id_ciclo;

    IF v_estado <> 'ACTIVO' OR NEW.anio < 1000 OR NEW.anio > 9999
        OR NEW.mes < 1 OR NEW.mes > 12 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El ciclo, año o mes del período no es válido';
    END IF;

    SET v_inicio = STR_TO_DATE(
        CONCAT(NEW.anio, '-', LPAD(NEW.mes, 2, '0'), '-', LPAD(v_dia_inicio, 2, '0')),
        '%Y-%m-%d'
    );
    SET v_fin = IF(
        v_dia_inicio = 1,
        LAST_DAY(v_inicio),
        DATE_SUB(DATE_ADD(v_inicio, INTERVAL 1 MONTH), INTERVAL 1 DAY)
    );

    IF v_inicio IS NULL OR v_fin IS NULL
        OR NEW.fecha_inicio <> v_inicio OR NEW.fecha_fin <> v_fin THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas del periodo no corresponden a su ciclo';
    END IF;

    SELECT COUNT(*) INTO v_solapados
    FROM periodo_facturacion p
    WHERE p.id_ciclo = NEW.id_ciclo
      AND p.fecha_inicio <= NEW.fecha_fin
      AND p.fecha_fin >= NEW.fecha_inicio;
    IF v_solapados > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El periodo se solapa con otro del mismo ciclo';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `periodo_facturacion_bu` BEFORE UPDATE ON `periodo_facturacion` FOR EACH ROW BEGIN
    DECLARE v_dia_inicio TINYINT UNSIGNED;
    DECLARE v_estado VARCHAR(10);
    DECLARE v_inicio DATE;
    DECLARE v_fin DATE;
    DECLARE v_guard TINYINT UNSIGNED;
    DECLARE v_solapados INT DEFAULT 0;

    IF NEW.id_ciclo IS NULL OR NEW.anio IS NULL OR NEW.mes IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Los períodos nuevos requieren ciclo, año y mes';
    END IF;

    SELECT id INTO v_guard
    FROM periodo_solapamiento_guard
    WHERE id = 1
    FOR UPDATE;

    SELECT dia_inicio, estado INTO v_dia_inicio, v_estado
    FROM ciclo_facturacion
    WHERE id_ciclo = NEW.id_ciclo;

    IF v_estado <> 'ACTIVO' OR NEW.anio < 1000 OR NEW.anio > 9999
        OR NEW.mes < 1 OR NEW.mes > 12 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El ciclo, año o mes del período no es válido';
    END IF;

    SET v_inicio = STR_TO_DATE(
        CONCAT(NEW.anio, '-', LPAD(NEW.mes, 2, '0'), '-', LPAD(v_dia_inicio, 2, '0')),
        '%Y-%m-%d'
    );
    SET v_fin = IF(
        v_dia_inicio = 1,
        LAST_DAY(v_inicio),
        DATE_SUB(DATE_ADD(v_inicio, INTERVAL 1 MONTH), INTERVAL 1 DAY)
    );

    IF v_inicio IS NULL OR v_fin IS NULL
        OR NEW.fecha_inicio <> v_inicio OR NEW.fecha_fin <> v_fin THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas del periodo no corresponden a su ciclo';
    END IF;

    SELECT COUNT(*) INTO v_solapados
    FROM periodo_facturacion p
    WHERE p.id_ciclo = NEW.id_ciclo
      AND p.id_periodo <> NEW.id_periodo
      AND p.fecha_inicio <= NEW.fecha_fin
      AND p.fecha_fin >= NEW.fecha_inicio;
    IF v_solapados > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El periodo se solapa con otro del mismo ciclo';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `periodo_solapamiento_guard`
--

CREATE TABLE `periodo_solapamiento_guard` (
  `id` tinyint(3) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `periodo_solapamiento_guard`
--

INSERT INTO `periodo_solapamiento_guard` (`id`) VALUES
(1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `plan`
--

CREATE TABLE `plan` (
  `id_plan` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `velocidad` varchar(50) NOT NULL,
  `precio` decimal(12,2) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `vigencia_inicio` date NOT NULL,
  `vigencia_fin` date DEFAULT NULL,
  `estado` enum('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `plan`
--

INSERT INTO `plan` (`id_plan`, `nombre`, `velocidad`, `precio`, `descripcion`, `vigencia_inicio`, `vigencia_fin`, `estado`) VALUES
(1, 'Plan 100 Mbps', '100 Mbps', 55000.00, 'Perfecto para navegación básica y redes sociales.', '2026-10-13', NULL, 'ACTIVO'),
(2, 'Plan 200 Mbps', '200 Mbps', 79000.00, 'Navegación fluida para múltiples dispositivos.', '2026-11-29', '2027-03-05', 'ACTIVO'),
(3, 'Plan 500 Mbps', '500 Mbps', 129000.00, 'La velocidad definitiva para el hogar.', '2026-10-13', NULL, 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `recuperacion_contrasena`
--

CREATE TABLE `recuperacion_contrasena` (
  `id_recuperacion` bigint(20) UNSIGNED NOT NULL,
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `token_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `creado_en` datetime NOT NULL,
  `expira_en` datetime NOT NULL,
  `usado_en` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `recuperacion_contrasena`
--

INSERT INTO `recuperacion_contrasena` (`id_recuperacion`, `id_usuario`, `token_hash`, `creado_en`, `expira_en`, `usado_en`) VALUES
(1, 7, 'aebc3569deb62bd7064ca52dc24a92665468856a6e59e25131335cc44502823c', '2026-12-03 03:45:16', '2026-12-03 04:15:16', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `recuperacion_contrasena_limite`
--

CREATE TABLE `recuperacion_contrasena_limite` (
  `ip_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `ventana_inicio` datetime NOT NULL,
  `intentos` smallint(5) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `recuperacion_contrasena_limite`
--

INSERT INTO `recuperacion_contrasena_limite` (`ip_hash`, `ventana_inicio`, `intentos`) VALUES
('9ea5a2a182d739bced2d2b4cb03e40d38d8c4d5233ee746519b27c2a4a2bbc2a', '2026-12-03 03:46:42', 1),
('debdf75480adf0202ac498d4481066da21a2d8b9c5276f7498b75fb68c271b5f', '2026-12-03 03:18:37', 3);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rol`
--

CREATE TABLE `rol` (
  `id_rol` int(10) UNSIGNED NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `estado` enum('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `rol`
--

INSERT INTO `rol` (`id_rol`, `nombre`, `descripcion`, `estado`) VALUES
(1, 'ADMINISTRADOR', 'Administrador general del sistema', 'ACTIVO'),
(2, 'ASESOR_COMERCIAL', 'Asesor o usuario del área comercial', 'ACTIVO'),
(3, 'TECNICO', 'Técnico encargado de órdenes de servicio', 'ACTIVO'),
(4, 'CLIENTE', 'Cliente de Global Conexit', 'ACTIVO'),
(5, 'VISITANTE', 'Visitante del portal público', 'ACTIVO'),
(6, 'RECAUDO', 'Administrador de recaudo', 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `solicitud_servicio`
--

CREATE TABLE `solicitud_servicio` (
  `id_solicitud` int(10) UNSIGNED NOT NULL,
  `id_cliente` int(10) UNSIGNED DEFAULT NULL,
  `nombre_contacto` varchar(120) NOT NULL,
  `correo` varchar(150) NOT NULL,
  `telefono` varchar(30) DEFAULT NULL,
  `tipo_solicitud` enum('INFORMACION','CONTRATACION','CAMBIO_PLAN','CONTACTO','OTRA') NOT NULL,
  `mensaje` text NOT NULL,
  `fecha` datetime NOT NULL DEFAULT current_timestamp(),
  `estado` enum('PENDIENTE','ATENDIDA','CERRADA','CANCELADA') NOT NULL DEFAULT 'PENDIENTE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `solicitud_servicio`
--

INSERT INTO `solicitud_servicio` (`id_solicitud`, `id_cliente`, `nombre_contacto`, `correo`, `telefono`, `tipo_solicitud`, `mensaje`, `fecha`, `estado`) VALUES
(1, NULL, 'Norbey Valencia Franco', 'norbey142011@hotmail.com', '3135362608', 'CONTRATACION', 'Solicitud para el plan Plan 900 Mbps. Documento: CC 1200011000. Dirección de instalación: Cr 2 # 4-35. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-11-27T20:43:01-05:00).', '2026-11-27 20:43:01', 'ATENDIDA'),
(2, NULL, 'Norbey Valencia Franco', 'norbey142011@hotmail.com', '3135362608', 'CONTRATACION', 'Solicitud para el plan Plan 900 Mbps. Documento: CC 1001000000. Dirección de instalación: Cr 2 # 4-35. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-11-27T20:47:49-05:00).', '2026-11-27 20:47:49', 'ATENDIDA'),
(3, NULL, 'Sebastian Osorio Villa', 'sebasosorio061@gmail.com', '3136618132', 'CONTRATACION', 'Solicitud para el plan Plan 200 Mbps. Documento: CC 1040038419. Dirección de instalación: CRA 3 #5-65. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-12-02T22:11:12-05:00).', '2026-12-03 03:11:12', 'PENDIENTE'),
(4, NULL, 'Sebastian Osorio Villa', 'sebasosorio061@gmail.com', '3136618132', 'CONTRATACION', 'Solicitud para el plan Plan 200 Mbps. Documento: CC 1040038419. Dirección de instalación: CRA 3 #5-65. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-12-02T22:44:55-05:00).', '2026-12-03 03:44:55', 'PENDIENTE'),
(5, NULL, 'DAVID ARIAS RENDÓN', 'davidarias8240@gmail.com', '3107024339', 'CONTRATACION', 'Solicitud para el plan Plan 200 Mbps. Documento: CC 1040873017. Dirección de instalación: calle 13#8-101. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-12-02T22:45:21-05:00).', '2026-12-03 03:45:21', 'PENDIENTE'),
(6, NULL, 'Sebastian Atehortua Villa', 'sebastianatehortuavilla@gmail.com', '3136618132', 'CONTRATACION', 'Solicitud para el plan Plan 200 Mbps. Documento: CC 123456789. Dirección de instalación: CRA 3 #5-65. El titular autorizó el tratamiento de sus datos personales conforme a la Ley 1581 de 2012. Autorización para fines comerciales: Sí (registrada el 2026-12-02T22:51:03-05:00).', '2026-12-03 03:51:03', 'PENDIENTE');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `ticket`
--

CREATE TABLE `ticket` (
  `id_ticket` int(10) UNSIGNED NOT NULL,
  `id_cliente` int(10) UNSIGNED NOT NULL,
  `id_usuario_responsable` int(10) UNSIGNED DEFAULT NULL,
  `asunto` varchar(200) NOT NULL,
  `descripcion` text NOT NULL,
  `prioridad` enum('BAJA','MEDIA','ALTA','URGENTE') NOT NULL DEFAULT 'MEDIA',
  `estado` enum('ABIERTO','EN_PROCESO','PENDIENTE','CERRADO') NOT NULL DEFAULT 'ABIERTO',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `fecha_cierre` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `ticket`
--

INSERT INTO `ticket` (`id_ticket`, `id_cliente`, `id_usuario_responsable`, `asunto`, `descripcion`, `prioridad`, `estado`, `fecha_creacion`, `fecha_cierre`) VALUES
(1, 1, NULL, 'Sin servicio', 'fallas', 'MEDIA', 'PENDIENTE', '2026-11-27 20:56:08', NULL),
(2, 2, NULL, 'Sin servicio', 'fallas', 'MEDIA', 'CERRADO', '2026-11-29 13:14:39', '2026-11-30 00:17:07');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `id_usuario` int(10) UNSIGNED NOT NULL,
  `id_rol` int(10) UNSIGNED NOT NULL,
  `correo` varchar(150) NOT NULL,
  `contrasena_hash` varchar(255) NOT NULL,
  `estado` enum('ACTIVO','INACTIVO','BLOQUEADO') NOT NULL DEFAULT 'ACTIVO',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `ultimo_acceso` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`id_usuario`, `id_rol`, `correo`, `contrasena_hash`, `estado`, `fecha_creacion`, `ultimo_acceso`) VALUES
(1, 1, 'sebasosorio@conexit.com', '$2y$10$ca3gCJYBXLjp/64C7CGgYOeosaBYl13sfG1Dod3BsY9btthGDuT76', 'ACTIVO', '2026-11-27 17:46:50', '2026-12-03 04:41:23'),
(2, 4, 'nor@gmail.com', '$2y$10$9ktEOiJ0ZIy2hQdiCe3Su.dfpw6qZJZRbBlVl6PlopGkW/P1Rl6.O', 'ACTIVO', '2026-11-27 20:54:59', '2026-11-27 21:06:02'),
(3, 3, 'nortec@globalconexit.com', '$2y$10$iZVZgbE0Hva4nZy/iEIfn.BINwjr3BpOmpfnj0e9CioXKyX7.iccG', 'ACTIVO', '2026-11-27 21:01:47', '2026-12-01 21:44:02'),
(4, 2, 'norase@globalconexit.com', '$2y$10$6gI7rFGJ9OdFMmIGjEToiOc5XQIzBM3mAv3A12nalgg2WdNJrzTD.', 'ACTIVO', '2026-11-27 21:03:43', '2026-12-01 21:43:01'),
(5, 4, 'NO@NO.COM', '$2y$10$XTifUnLC2vg0dFrQnIzKlO/FX34RE3SrXbyBRlaKVvOeKkdq8HFxq', 'ACTIVO', '2026-11-27 21:42:52', '2026-11-30 00:40:20'),
(6, 6, 'norbeyrecaudo@globalconexit.com', '$2y$10$uWmJ3oT80OXeVe4FbKHsv.k3e/KxN1WJcvc1OL2iEDDJ5seLkIJ7G', 'ACTIVO', '2026-11-29 13:39:56', NULL),
(7, 1, 'sebasosorio061@gmail.com', '$2y$10$qVw.0TD0uYDMHkj3h4Ed/e/88oW1PusmxEora/t.y.EtQ7EFqRP1y', 'ACTIVO', '2026-12-03 03:12:26', NULL),
(8, 4, 'andres.ramirez@example.com', '$2y$10$NQHIDC1rwcvljkqURH8ofuyTNHYD.A5Xz73uWu6fm1nUbke7d5LJS', 'ACTIVO', '2026-12-03 04:24:20', NULL),
(9, 4, 'laura.gomez@example.com', '$2y$10$YsZS3tmU/zrhY2nPfdyAMOFiiLaAJqp8CI0oDV6IxHqqKH0TN0NjK', 'ACTIVO', '2026-12-03 04:25:25', NULL),
(10, 4, 'daniel.martinez@example.com', '$2y$10$GWUg/.BeDYfcZSsTeanxUOLDzezdQjHxzTri/NMLhki1lBwKPw9GG', 'ACTIVO', '2026-12-03 04:27:21', NULL),
(11, 4, 'mariana.castro@example.com', '$2y$10$sDjU91A129.h1/tSm74szOhY.tQT4d5iVaqeoY5deyzrKUn6Y0rv2', 'ACTIVO', '2026-12-03 04:29:45', NULL),
(12, 4, 'juan.herrera@example.com', '$2y$10$uqPK8xRkbvTxrMJ96kPLUeNGp6kcce1NPZAFfBtqAXAZ953imFi7a', 'ACTIVO', '2026-12-03 04:32:42', NULL),
(13, 4, 'valentina.torres@example.com', '$2y$10$fAvoH1Ju6OkxubhmMnlVkOTsmYtJ7t.c6HzWt07d7OqD1Hz1d6.MC', 'ACTIVO', '2026-12-03 04:33:43', NULL),
(14, 4, 'nicolas.vargas@example.com', '$2y$10$y..GkNHqy/m9I/2RkwDPfejJncUuXOiwIW8ZdbCeVHqqIjc5CuNlO', 'ACTIVO', '2026-12-03 04:34:43', NULL),
(15, 4, 'stivenvalenciav07@gmail.com', '$2y$10$j8JE1PgrrybvgSsKqvha8eoulAzQXyTVkNIdO.723RgGiV8ggYm8q', 'ACTIVO', '2026-12-03 04:40:19', NULL),
(16, 1, 'davidarias8240@gmail.com', '$2y$10$.EUiO/fICJEw4S21hDyGOeHu5AgGZgGtY7FYNObsH2wTCD7wr4Zbq', 'ACTIVO', '2026-12-03 04:43:03', NULL),
(17, 3, 'mrtecnico@globalconexit.com', '$2y$10$1qfKidXLlHdOWjahRalBTu1YpMdEghToNw0pog/p9uC77DMqHkAqO', 'ACTIVO', '2026-12-03 04:44:46', NULL);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_contratos_activos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_contratos_activos` (
`id_contrato` int(10) unsigned
,`numero_cliente` varchar(30)
,`cliente` varchar(120)
,`plan` varchar(100)
,`velocidad` varchar(50)
,`precio` decimal(12,2)
,`direccion` varchar(255)
,`ciudad` varchar(100)
,`departamento` varchar(100)
,`fecha_inicio` date
,`estado` enum('ACTIVO','SUSPENDIDO','CANCELADO','FINALIZADO')
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `vw_facturas_clientes`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `vw_facturas_clientes` (
`id_factura` int(10) unsigned
,`numero_factura` varchar(50)
,`numero_cliente` varchar(30)
,`cliente` varchar(120)
,`numero_documento` varchar(30)
,`id_contrato` int(10) unsigned
,`plan` varchar(100)
,`fecha_emision` date
,`fecha_vencimiento` date
,`total` decimal(12,2)
,`saldo` decimal(12,2)
,`estado` enum('PENDIENTE','PAGADA','VENCIDA','ANULADA')
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `admin_bajas`
--
ALTER TABLE `admin_bajas`
  ADD PRIMARY KEY (`entidad`,`id_registro`),
  ADD KEY `fk_admin_bajas_usuario` (`id_usuario_admin`);

--
-- Indices de la tabla `ajuste_factura`
--
ALTER TABLE `ajuste_factura`
  ADD PRIMARY KEY (`id_ajuste`),
  ADD KEY `fk_ajuste_factura` (`id_factura`),
  ADD KEY `fk_ajuste_usuario` (`id_usuario`);

--
-- Indices de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD PRIMARY KEY (`id_auditoria`),
  ADD KEY `fk_auditoria_usuario` (`id_usuario`),
  ADD KEY `idx_auditoria_entidad` (`entidad`,`id_entidad`);

--
-- Indices de la tabla `ciclo_facturacion`
--
ALTER TABLE `ciclo_facturacion`
  ADD PRIMARY KEY (`id_ciclo`);

--
-- Indices de la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD PRIMARY KEY (`id_cliente`),
  ADD UNIQUE KEY `numero_cliente` (`numero_cliente`),
  ADD UNIQUE KEY `numero_documento` (`numero_documento`),
  ADD UNIQUE KEY `id_usuario` (`id_usuario`),
  ADD KEY `idx_cliente_nombre` (`nombres`),
  ADD KEY `idx_cliente_telefono` (`telefono`);

--
-- Indices de la tabla `contrato`
--
ALTER TABLE `contrato`
  ADD PRIMARY KEY (`id_contrato`),
  ADD KEY `fk_contrato_direccion` (`id_direccion`),
  ADD KEY `idx_contrato_cliente` (`id_cliente`),
  ADD KEY `idx_contrato_plan` (`id_plan`),
  ADD KEY `idx_contrato_estado` (`estado`);

--
-- Indices de la tabla `direccion`
--
ALTER TABLE `direccion`
  ADD PRIMARY KEY (`id_direccion`),
  ADD KEY `idx_direccion_cliente` (`id_cliente`);

--
-- Indices de la tabla `factura`
--
ALTER TABLE `factura`
  ADD PRIMARY KEY (`id_factura`),
  ADD UNIQUE KEY `numero` (`numero`),
  ADD UNIQUE KEY `uq_factura_contrato_periodo` (`id_contrato`,`id_periodo`),
  ADD KEY `fk_factura_periodo` (`id_periodo`),
  ADD KEY `idx_factura_estado` (`estado`),
  ADD KEY `idx_factura_vencimiento` (`fecha_vencimiento`),
  ADD KEY `idx_factura_contrato` (`id_contrato`);

--
-- Indices de la tabla `intento_pago_wompi`
--
ALTER TABLE `intento_pago_wompi`
  ADD PRIMARY KEY (`id_intento`),
  ADD UNIQUE KEY `uq_intento_pago_wompi_referencia` (`referencia`),
  ADD UNIQUE KEY `uq_intento_pago_wompi_transaction` (`wompi_transaction_id`),
  ADD UNIQUE KEY `uq_intento_pago_wompi_pago` (`id_pago`),
  ADD KEY `idx_intento_pago_wompi_factura_estado` (`id_factura`,`estado`);

--
-- Indices de la tabla `interaccion`
--
ALTER TABLE `interaccion`
  ADD PRIMARY KEY (`id_interaccion`),
  ADD KEY `fk_interaccion_ticket` (`id_ticket`),
  ADD KEY `fk_interaccion_usuario` (`id_usuario`),
  ADD KEY `fk_historial_interaccion_cliente` (`id_cliente`),
  ADD KEY `fk_historial_interaccion_orden` (`id_orden`);

--
-- Indices de la tabla `notificacion`
--
ALTER TABLE `notificacion`
  ADD PRIMARY KEY (`id_notificacion`),
  ADD KEY `fk_notificacion_usuario` (`id_usuario`);

--
-- Indices de la tabla `orden_servicio`
--
ALTER TABLE `orden_servicio`
  ADD PRIMARY KEY (`id_orden`),
  ADD KEY `fk_orden_contrato` (`id_contrato`),
  ADD KEY `fk_orden_direccion` (`id_direccion`),
  ADD KEY `fk_orden_tecnico` (`id_usuario_tecnico`),
  ADD KEY `idx_orden_estado` (`estado`),
  ADD KEY `idx_orden_fecha_programada` (`fecha_programada`);

--
-- Indices de la tabla `pago`
--
ALTER TABLE `pago`
  ADD PRIMARY KEY (`id_pago`),
  ADD KEY `fk_pago_factura` (`id_factura`),
  ADD KEY `idx_pago_fecha` (`fecha`);

--
-- Indices de la tabla `periodo_facturacion`
--
ALTER TABLE `periodo_facturacion`
  ADD PRIMARY KEY (`id_periodo`),
  ADD UNIQUE KEY `uq_periodo_ciclo_anio_mes` (`id_ciclo`,`anio`,`mes`),
  ADD KEY `idx_periodo_ciclo_fechas` (`id_ciclo`,`fecha_inicio`,`fecha_fin`);

--
-- Indices de la tabla `periodo_solapamiento_guard`
--
ALTER TABLE `periodo_solapamiento_guard`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `plan`
--
ALTER TABLE `plan`
  ADD PRIMARY KEY (`id_plan`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `recuperacion_contrasena`
--
ALTER TABLE `recuperacion_contrasena`
  ADD PRIMARY KEY (`id_recuperacion`),
  ADD UNIQUE KEY `uq_recuperacion_contrasena_usuario` (`id_usuario`),
  ADD UNIQUE KEY `uq_recuperacion_contrasena_token` (`token_hash`),
  ADD KEY `idx_recuperacion_contrasena_expira` (`expira_en`);

--
-- Indices de la tabla `recuperacion_contrasena_limite`
--
ALTER TABLE `recuperacion_contrasena_limite`
  ADD PRIMARY KEY (`ip_hash`),
  ADD KEY `idx_recuperacion_contrasena_limite_ventana` (`ventana_inicio`);

--
-- Indices de la tabla `rol`
--
ALTER TABLE `rol`
  ADD PRIMARY KEY (`id_rol`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `solicitud_servicio`
--
ALTER TABLE `solicitud_servicio`
  ADD PRIMARY KEY (`id_solicitud`),
  ADD KEY `fk_solicitud_cliente` (`id_cliente`),
  ADD KEY `idx_solicitud_estado` (`estado`);

--
-- Indices de la tabla `ticket`
--
ALTER TABLE `ticket`
  ADD PRIMARY KEY (`id_ticket`),
  ADD KEY `fk_ticket_cliente` (`id_cliente`),
  ADD KEY `fk_ticket_usuario` (`id_usuario_responsable`),
  ADD KEY `idx_ticket_estado` (`estado`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `correo` (`correo`),
  ADD KEY `fk_usuario_rol` (`id_rol`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `ajuste_factura`
--
ALTER TABLE `ajuste_factura`
  MODIFY `id_ajuste` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `auditoria`
--
ALTER TABLE `auditoria`
  MODIFY `id_auditoria` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=89;

--
-- AUTO_INCREMENT de la tabla `ciclo_facturacion`
--
ALTER TABLE `ciclo_facturacion`
  MODIFY `id_ciclo` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `cliente`
--
ALTER TABLE `cliente`
  MODIFY `id_cliente` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `contrato`
--
ALTER TABLE `contrato`
  MODIFY `id_contrato` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `direccion`
--
ALTER TABLE `direccion`
  MODIFY `id_direccion` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `factura`
--
ALTER TABLE `factura`
  MODIFY `id_factura` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `intento_pago_wompi`
--
ALTER TABLE `intento_pago_wompi`
  MODIFY `id_intento` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `interaccion`
--
ALTER TABLE `interaccion`
  MODIFY `id_interaccion` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT de la tabla `notificacion`
--
ALTER TABLE `notificacion`
  MODIFY `id_notificacion` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `orden_servicio`
--
ALTER TABLE `orden_servicio`
  MODIFY `id_orden` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `pago`
--
ALTER TABLE `pago`
  MODIFY `id_pago` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `periodo_facturacion`
--
ALTER TABLE `periodo_facturacion`
  MODIFY `id_periodo` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `plan`
--
ALTER TABLE `plan`
  MODIFY `id_plan` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `recuperacion_contrasena`
--
ALTER TABLE `recuperacion_contrasena`
  MODIFY `id_recuperacion` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `rol`
--
ALTER TABLE `rol`
  MODIFY `id_rol` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `solicitud_servicio`
--
ALTER TABLE `solicitud_servicio`
  MODIFY `id_solicitud` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `ticket`
--
ALTER TABLE `ticket`
  MODIFY `id_ticket` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `id_usuario` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_contratos_activos`
--
DROP TABLE IF EXISTS `vw_contratos_activos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`u567671800_global_conexit`@`localhost` SQL SECURITY DEFINER VIEW `vw_contratos_activos`  AS SELECT `co`.`id_contrato` AS `id_contrato`, `c`.`numero_cliente` AS `numero_cliente`, `c`.`nombres` AS `cliente`, `p`.`nombre` AS `plan`, `p`.`velocidad` AS `velocidad`, `p`.`precio` AS `precio`, `d`.`direccion` AS `direccion`, `d`.`ciudad` AS `ciudad`, `d`.`departamento` AS `departamento`, `co`.`fecha_inicio` AS `fecha_inicio`, `co`.`estado` AS `estado` FROM (((`contrato` `co` join `cliente` `c` on(`co`.`id_cliente` = `c`.`id_cliente`)) join `plan` `p` on(`co`.`id_plan` = `p`.`id_plan`)) join `direccion` `d` on(`co`.`id_direccion` = `d`.`id_direccion`)) WHERE `co`.`estado` = 'ACTIVO' ;

-- --------------------------------------------------------

--
-- Estructura para la vista `vw_facturas_clientes`
--
DROP TABLE IF EXISTS `vw_facturas_clientes`;

CREATE ALGORITHM=UNDEFINED DEFINER=`u567671800_global_conexit`@`localhost` SQL SECURITY DEFINER VIEW `vw_facturas_clientes`  AS SELECT `f`.`id_factura` AS `id_factura`, `f`.`numero` AS `numero_factura`, `c`.`numero_cliente` AS `numero_cliente`, `c`.`nombres` AS `cliente`, `c`.`numero_documento` AS `numero_documento`, `co`.`id_contrato` AS `id_contrato`, `p`.`nombre` AS `plan`, `f`.`fecha_emision` AS `fecha_emision`, `f`.`fecha_vencimiento` AS `fecha_vencimiento`, `f`.`total` AS `total`, `f`.`saldo` AS `saldo`, `f`.`estado` AS `estado` FROM (((`factura` `f` join `contrato` `co` on(`f`.`id_contrato` = `co`.`id_contrato`)) join `cliente` `c` on(`co`.`id_cliente` = `c`.`id_cliente`)) join `plan` `p` on(`co`.`id_plan` = `p`.`id_plan`)) ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `admin_bajas`
--
ALTER TABLE `admin_bajas`
  ADD CONSTRAINT `fk_admin_bajas_usuario` FOREIGN KEY (`id_usuario_admin`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `ajuste_factura`
--
ALTER TABLE `ajuste_factura`
  ADD CONSTRAINT `fk_ajuste_factura` FOREIGN KEY (`id_factura`) REFERENCES `factura` (`id_factura`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ajuste_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `auditoria`
--
ALTER TABLE `auditoria`
  ADD CONSTRAINT `fk_auditoria_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `cliente`
--
ALTER TABLE `cliente`
  ADD CONSTRAINT `fk_cliente_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `contrato`
--
ALTER TABLE `contrato`
  ADD CONSTRAINT `fk_contrato_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_contrato_direccion` FOREIGN KEY (`id_direccion`) REFERENCES `direccion` (`id_direccion`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_contrato_plan` FOREIGN KEY (`id_plan`) REFERENCES `plan` (`id_plan`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `direccion`
--
ALTER TABLE `direccion`
  ADD CONSTRAINT `fk_direccion_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `factura`
--
ALTER TABLE `factura`
  ADD CONSTRAINT `fk_factura_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_factura_periodo` FOREIGN KEY (`id_periodo`) REFERENCES `periodo_facturacion` (`id_periodo`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `intento_pago_wompi`
--
ALTER TABLE `intento_pago_wompi`
  ADD CONSTRAINT `fk_intento_pago_wompi_factura` FOREIGN KEY (`id_factura`) REFERENCES `factura` (`id_factura`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_intento_pago_wompi_pago` FOREIGN KEY (`id_pago`) REFERENCES `pago` (`id_pago`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `interaccion`
--
ALTER TABLE `interaccion`
  ADD CONSTRAINT `fk_historial_interaccion_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_historial_interaccion_orden` FOREIGN KEY (`id_orden`) REFERENCES `orden_servicio` (`id_orden`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_historial_interaccion_ticket` FOREIGN KEY (`id_ticket`) REFERENCES `ticket` (`id_ticket`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_historial_interaccion_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `notificacion`
--
ALTER TABLE `notificacion`
  ADD CONSTRAINT `fk_notificacion_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `orden_servicio`
--
ALTER TABLE `orden_servicio`
  ADD CONSTRAINT `fk_orden_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_orden_direccion` FOREIGN KEY (`id_direccion`) REFERENCES `direccion` (`id_direccion`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_orden_tecnico` FOREIGN KEY (`id_usuario_tecnico`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `pago`
--
ALTER TABLE `pago`
  ADD CONSTRAINT `fk_pago_factura` FOREIGN KEY (`id_factura`) REFERENCES `factura` (`id_factura`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `periodo_facturacion`
--
ALTER TABLE `periodo_facturacion`
  ADD CONSTRAINT `fk_periodo_ciclo` FOREIGN KEY (`id_ciclo`) REFERENCES `ciclo_facturacion` (`id_ciclo`) ON UPDATE CASCADE;

--
-- Filtros para la tabla `recuperacion_contrasena`
--
ALTER TABLE `recuperacion_contrasena`
  ADD CONSTRAINT `fk_recuperacion_contrasena_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`id_usuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `solicitud_servicio`
--
ALTER TABLE `solicitud_servicio`
  ADD CONSTRAINT `fk_solicitud_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `ticket`
--
ALTER TABLE `ticket`
  ADD CONSTRAINT `fk_ticket_cliente` FOREIGN KEY (`id_cliente`) REFERENCES `cliente` (`id_cliente`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_ticket_usuario` FOREIGN KEY (`id_usuario_responsable`) REFERENCES `usuario` (`id_usuario`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Filtros para la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD CONSTRAINT `fk_usuario_rol` FOREIGN KEY (`id_rol`) REFERENCES `rol` (`id_rol`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
