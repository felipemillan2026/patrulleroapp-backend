-- =====================================================================
--  PatrulleroApp - Script de carga de datos de prueba
--  Sistema de Gestion de Patrullaje Municipal
--
--  Autor:        Felipe Millan Flores
--  Carrera:      Analista Programador - IPLACEX
--  Asignatura:   Proyecto de Titulo
--
--  IMPORTANTE: este script asume que script_creacion.sql ya fue ejecutado.
--  Los datos son ficticios y solo se utilizan con fines academicos.
-- =====================================================================

USE patrulleroapp;

-- ---------------------------------------------------------------------
-- Limpiar datos previos en orden inverso de dependencias
-- ---------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE turno_patrullero;
TRUNCATE TABLE solicitud_tipo_caso;
TRUNCATE TABLE reportes;
TRUNCATE TABLE imagenes;
TRUNCATE TABLE solicitudes;
TRUNCATE TABLE tipos_caso;
TRUNCATE TABLE turnos;
TRUNCATE TABLE usuarios;
TRUNCATE TABLE departamentos;
TRUNCATE TABLE roles;
SET FOREIGN_KEY_CHECKS = 1;


-- =====================================================================
-- 1. ROLES
-- =====================================================================
INSERT INTO roles (id_rol, nombre) VALUES
  (1, 'supervisor'),
  (2, 'centralista'),
  (3, 'patrullero');


-- =====================================================================
-- 2. DEPARTAMENTOS MUNICIPALES
-- =====================================================================
INSERT INTO departamentos (id_departamento, nombre, codigo, correo_destino, activo) VALUES
  (1, 'Seguridad Publica',     'SP', 'seguridad@municipio.cl',   1),
  (2, 'Transito',               'TR', 'transito@municipio.cl',    1),
  (3, 'Aseo y Ornato',          'AO', 'aseo@municipio.cl',        1),
  (4, 'Operaciones',            'OP', 'operaciones@municipio.cl', 1),
  (5, 'Inspeccion Municipal',   'IM', 'inspeccion@municipio.cl',  1);


-- =====================================================================
-- 3. USUARIOS (1 supervisor, 1 centralista, 4 patrulleros)
--    Los password_hash corresponden a hashes BCrypt de demostracion.
--    Las credenciales reales de prueba estan documentadas en README.txt.
-- =====================================================================
INSERT INTO usuarios (id_usuario, nombre, apellido, email, password_hash, foto_perfil, activo, id_rol) VALUES
  (1, 'Felipe',  'Millan',     'felipemillan2865@gmail.com',  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', NULL, 1, 1),
  (2, 'Carla',   'Cox',        'coxino1982@gmail.com',        '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWZ', NULL, 1, 2),
  (3, 'Felipe',  'Patrullero', 'rohirrimfelipe666@gmail.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWa', NULL, 1, 3),
  (4, 'Bruce',   'Dickinson',  'bruce.dickinson@municipio.cl','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWb', NULL, 1, 3),
  (5, 'James',   'Hetfield',   'james.hetfield@municipio.cl', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWc', NULL, 1, 3),
  (6, 'Rob',     'Halford',    'rob.halford@municipio.cl',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWd', NULL, 1, 3);


-- =====================================================================
-- 4. TIPOS DE CASO (organizados por departamento)
-- =====================================================================
INSERT INTO tipos_caso (id_tipo_caso, descripcion, codigo, id_departamento) VALUES
  -- Seguridad Publica
  ( 1, 'Rina en via publica',         'SP-01', 1),
  ( 2, 'Persona sospechosa',          'SP-02', 1),
  ( 3, 'Robo en proceso',             'SP-03', 1),
  ( 4, 'Disparos reportados',         'SP-04', 1),
  -- Transito
  ( 5, 'Accidente de transito',       'TR-01', 2),
  ( 6, 'Vehiculo abandonado',         'TR-02', 2),
  ( 7, 'Semaforo danado',             'TR-03', 2),
  ( 8, 'Estacionamiento prohibido',   'TR-04', 2),
  -- Aseo y Ornato
  ( 9, 'Microbasural',                'AO-01', 3),
  (10, 'Arbol caido',                 'AO-02', 3),
  (11, 'Poda urgente',                'AO-03', 3),
  (12, 'Vehiculo en mal estado',      'AO-04', 3),
  -- Operaciones
  (13, 'Iluminacion publica fallando','OP-01', 4),
  (14, 'Bache en calzada',            'OP-02', 4),
  (15, 'Senaletica danada',           'OP-03', 4),
  (16, 'Anegamiento',                 'OP-04', 4),
  -- Inspeccion Municipal
  (17, 'Construccion ilegal',         'IM-01', 5),
  (18, 'Comercio sin permiso',        'IM-02', 5),
  (19, 'Ruidos molestos',             'IM-03', 5),
  (20, 'Animal agresivo',             'IM-04', 5);


-- =====================================================================
-- 5. TURNOS (3 turnos: 2 cerrados con reporte, 1 abierto)
-- =====================================================================
INSERT INTO turnos (id_turno, tipo, fecha_inicio, fecha_cierre, estado, id_supervisor) VALUES
  (1, 'Dia',   '2026-05-07 08:00:00', '2026-05-07 20:00:00', 'cerrado', 1),
  (2, 'Noche', '2026-05-07 20:00:00', '2026-05-08 08:00:00', 'cerrado', 1),
  (3, 'Dia',   '2026-05-08 08:00:00', NULL,                  'abierto', 1);


-- =====================================================================
-- 6. ASIGNACIONES TURNO-PATRULLERO  (pivote N:M)
-- =====================================================================
INSERT INTO turno_patrullero (id_turno, id_patrullero, estado_asignacion) VALUES
  (1, 3, 'completada'),
  (1, 4, 'completada'),
  (2, 5, 'completada'),
  (2, 6, 'completada'),
  (3, 3, 'activa'),
  (3, 4, 'activa'),
  (3, 5, 'activa');


-- =====================================================================
-- 7. SOLICITUDES (procedimientos en terreno)
--    Coordenadas GPS reales de la Region Metropolitana de Santiago.
-- =====================================================================
INSERT INTO solicitudes (id_solicitud, descripcion, fecha_hora, estado, latitud, longitud, direccion, id_patrullero, id_turno, id_departamento, notas) VALUES
  (1, 'Se acude a accidente de transito con caida de arbol sobre calzada',
      '2026-05-07 10:15:00', 'enviada',  -33.4489000, -70.6693000, 'Av. Libertador Bernardo OHiggins 1234, Santiago',
      3, 1, 2, NULL),

  (2, 'Microbasural detectado en calle interior, requiere retiro urgente',
      '2026-05-07 11:42:00', 'enviada',  -33.4372000, -70.6506000, 'Pasaje Los Aromos 456, Providencia',
      4, 1, 3, NULL),

  (3, 'Rina entre tres personas en plaza publica, intervencion solicitada',
      '2026-05-07 14:30:00', 'enviada',  -33.4520000, -70.6850000, 'Plaza de la Constitucion s/n, Santiago',
      3, 1, 1, 'Carabineros notificados en paralelo'),

  (4, 'Iluminacion publica fallando en cuadra completa',
      '2026-05-07 22:10:00', 'enviada',  -33.4280000, -70.6112000, 'Av. Apoquindo 4500, Las Condes',
      5, 2, 4, NULL),

  (5, 'Persona sospechosa merodeando viviendas, descripcion adjunta',
      '2026-05-07 23:45:00', 'enviada',  -33.4695000, -70.6420000, 'Calle San Diego 789, Santiago',
      6, 2, 1, NULL),

  (6, 'Vehiculo abandonado bloqueando estacionamiento por mas de 72 horas',
      '2026-05-08 09:20:00', 'enviada',  -33.4180000, -70.6050000, 'Av. Vitacura 6800, Vitacura',
      3, 3, 2, NULL),

  (7, 'Construccion ilegal sin permiso municipal, vecinos reclaman',
      '2026-05-08 10:55:00', 'enviada',  -33.5020000, -70.5940000, 'Calle Los Espinos 234, La Florida',
      4, 3, 5, 'Inspector solicitado en sitio'),

  (8, 'Bache profundo en calzada principal, riesgo para vehiculos',
      '2026-05-08 12:18:00', 'enviada',  -33.4421000, -70.6505000, 'Av. Providencia 2100, Providencia',
      5, 3, 4, NULL);


-- =====================================================================
-- 8. SOLICITUD_TIPO_CASO  (pivote N:M)
--    Asociacion entre cada solicitud y los tipos de caso involucrados.
-- =====================================================================
INSERT INTO solicitud_tipo_caso (id_solicitud, id_tipo_caso) VALUES
  (1, 5),  (1, 10),     -- Accidente + arbol caido
  (2, 9),                -- Microbasural
  (3, 1),                -- Rina
  (4, 13),               -- Iluminacion publica
  (5, 2),                -- Persona sospechosa
  (6, 6),                -- Vehiculo abandonado
  (7, 17),               -- Construccion ilegal
  (8, 14);               -- Bache


-- =====================================================================
-- 9. IMAGENES (evidencia fotografica)
--    URLs simuladas de Cloudinary. En produccion son URLs reales.
-- =====================================================================
INSERT INTO imagenes (id_imagen, url_cloudinary, fecha_subida, id_solicitud) VALUES
  ( 1, 'https://res.cloudinary.com/demo/image/upload/v1715000001/patrulleroapp/sol1_a.jpg', '2026-05-07 10:16:00', 1),
  ( 2, 'https://res.cloudinary.com/demo/image/upload/v1715000002/patrulleroapp/sol1_b.jpg', '2026-05-07 10:17:00', 1),
  ( 3, 'https://res.cloudinary.com/demo/image/upload/v1715000003/patrulleroapp/sol2_a.jpg', '2026-05-07 11:43:00', 2),
  ( 4, 'https://res.cloudinary.com/demo/image/upload/v1715000004/patrulleroapp/sol3_a.jpg', '2026-05-07 14:31:00', 3),
  ( 5, 'https://res.cloudinary.com/demo/image/upload/v1715000005/patrulleroapp/sol3_b.jpg', '2026-05-07 14:32:00', 3),
  ( 6, 'https://res.cloudinary.com/demo/image/upload/v1715000006/patrulleroapp/sol4_a.jpg', '2026-05-07 22:11:00', 4),
  ( 7, 'https://res.cloudinary.com/demo/image/upload/v1715000007/patrulleroapp/sol5_a.jpg', '2026-05-07 23:46:00', 5),
  ( 8, 'https://res.cloudinary.com/demo/image/upload/v1715000008/patrulleroapp/sol6_a.jpg', '2026-05-08 09:21:00', 6),
  ( 9, 'https://res.cloudinary.com/demo/image/upload/v1715000009/patrulleroapp/sol6_b.jpg', '2026-05-08 09:22:00', 6),
  (10, 'https://res.cloudinary.com/demo/image/upload/v1715000010/patrulleroapp/sol7_a.jpg', '2026-05-08 10:56:00', 7),
  (11, 'https://res.cloudinary.com/demo/image/upload/v1715000011/patrulleroapp/sol8_a.jpg', '2026-05-08 12:19:00', 8);


-- =====================================================================
-- 10. REPORTES (PDF consolidados al cierre de turno)
-- =====================================================================
INSERT INTO reportes (id_reporte, fecha_generacion, url_archivo, id_turno, id_supervisor) VALUES
  (1, '2026-05-07 20:05:00', 'https://patrulleroapp-frontend.vercel.app/reportes/turno_1.pdf', 1, 1),
  (2, '2026-05-08 08:05:00', 'https://patrulleroapp-frontend.vercel.app/reportes/turno_2.pdf', 2, 1);


-- ---------------------------------------------------------------------
-- Verificacion final
-- ---------------------------------------------------------------------
SELECT 'roles'                AS tabla, COUNT(*) AS registros FROM roles
UNION ALL SELECT 'departamentos',       COUNT(*) FROM departamentos
UNION ALL SELECT 'usuarios',            COUNT(*) FROM usuarios
UNION ALL SELECT 'turnos',              COUNT(*) FROM turnos
UNION ALL SELECT 'tipos_caso',          COUNT(*) FROM tipos_caso
UNION ALL SELECT 'solicitudes',         COUNT(*) FROM solicitudes
UNION ALL SELECT 'imagenes',            COUNT(*) FROM imagenes
UNION ALL SELECT 'reportes',            COUNT(*) FROM reportes
UNION ALL SELECT 'solicitud_tipo_caso', COUNT(*) FROM solicitud_tipo_caso
UNION ALL SELECT 'turno_patrullero',    COUNT(*) FROM turno_patrullero;
