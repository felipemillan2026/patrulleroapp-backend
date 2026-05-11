-- =====================================================================
--  PatrulleroApp - Script de creacion de base de datos relacional
--  Sistema de Gestion de Patrullaje Municipal
--
--  Autor:        Felipe Millan Flores
--  Carrera:      Analista Programador - IPLACEX
--  Asignatura:   Proyecto de Titulo
--  Motor:        MySQL 9.4 (Railway)
--  Charset:      utf8mb4 / utf8mb4_0900_ai_ci
--  Forma normal: Tercera Forma Normal (3FN)
--  Tablas:       10 (8 entidades + 2 pivote N:M)
-- =====================================================================

-- ---------------------------------------------------------------------
--  Crear y posicionarse en la base de datos
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS patrulleroapp;
CREATE DATABASE patrulleroapp
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE patrulleroapp;


-- =====================================================================
--  1. TABLA roles
--     Catalogo de perfiles del sistema. Dominio cerrado controlado por
--     llave primaria y FK desde usuarios. Justificacion 3FN: garantiza
--     integridad referencial sobre el conjunto cerrado de perfiles.
-- =====================================================================
CREATE TABLE roles (
    id_rol  INT NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(50) NOT NULL,
    PRIMARY KEY (id_rol)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  2. TABLA departamentos
--     Unidades municipales que reciben las solicitudes via correo.
-- =====================================================================
CREATE TABLE departamentos (
    id_departamento  INT NOT NULL AUTO_INCREMENT,
    nombre           VARCHAR(150) NOT NULL,
    codigo           VARCHAR(50)  DEFAULT NULL,
    correo_destino   VARCHAR(150) DEFAULT NULL,
    activo           TINYINT(1)   DEFAULT '1',
    PRIMARY KEY (id_departamento)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  3. TABLA usuarios
--     Funcionarios municipales (supervisores, centralistas y patrulleros).
--     Email unico, password almacenado como hash BCrypt.
-- =====================================================================
CREATE TABLE usuarios (
    id_usuario     INT NOT NULL AUTO_INCREMENT,
    nombre         VARCHAR(100) NOT NULL,
    apellido       VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    foto_perfil    VARCHAR(500) DEFAULT NULL,
    activo         TINYINT(1)   DEFAULT '1',
    id_rol         INT NOT NULL,
    PRIMARY KEY (id_usuario),
    UNIQUE KEY email (email),
    KEY id_rol (id_rol),
    CONSTRAINT usuarios_ibfk_1
        FOREIGN KEY (id_rol) REFERENCES roles (id_rol)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  4. TABLA turnos
--     Periodos operativos de patrullaje (Dia/Noche). Un turno es abierto
--     y cerrado por un supervisor y agrupa todas las solicitudes
--     registradas durante su vigencia.
-- =====================================================================
CREATE TABLE turnos (
    id_turno       INT NOT NULL AUTO_INCREMENT,
    tipo           VARCHAR(50) NOT NULL,
    fecha_inicio   DATETIME NOT NULL,
    fecha_cierre   DATETIME DEFAULT NULL,
    estado         VARCHAR(50) NOT NULL,
    id_supervisor  INT NOT NULL,
    PRIMARY KEY (id_turno),
    KEY id_supervisor (id_supervisor),
    CONSTRAINT turnos_ibfk_1
        FOREIGN KEY (id_supervisor) REFERENCES usuarios (id_usuario)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  5. TABLA tipos_caso
--     Catalogo de tipos de procedimiento agrupados por departamento.
-- =====================================================================
CREATE TABLE tipos_caso (
    id_tipo_caso     INT NOT NULL AUTO_INCREMENT,
    descripcion      VARCHAR(200) NOT NULL,
    codigo           VARCHAR(50)  DEFAULT NULL,
    id_departamento  INT NOT NULL,
    PRIMARY KEY (id_tipo_caso),
    KEY id_departamento (id_departamento),
    CONSTRAINT tipos_caso_ibfk_1
        FOREIGN KEY (id_departamento) REFERENCES departamentos (id_departamento)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  6. TABLA solicitudes
--     Entidad central. Cada solicitud representa un procedimiento
--     registrado en terreno por un patrullero, con coordenadas GPS
--     (latitud/longitud) y direccion textual.
-- =====================================================================
CREATE TABLE solicitudes (
    id_solicitud     INT NOT NULL AUTO_INCREMENT,
    descripcion      TEXT NOT NULL,
    fecha_hora       DATETIME NOT NULL,
    estado           VARCHAR(50) NOT NULL,
    latitud          DECIMAL(10,7) DEFAULT NULL,
    longitud         DECIMAL(10,7) DEFAULT NULL,
    direccion        VARCHAR(300)  DEFAULT NULL,
    id_patrullero    INT NOT NULL,
    id_turno         INT NOT NULL,
    id_departamento  INT NOT NULL,
    notas            TEXT,
    PRIMARY KEY (id_solicitud),
    KEY id_patrullero (id_patrullero),
    KEY id_turno (id_turno),
    KEY id_departamento (id_departamento),
    CONSTRAINT solicitudes_ibfk_1
        FOREIGN KEY (id_patrullero) REFERENCES usuarios (id_usuario),
    CONSTRAINT solicitudes_ibfk_2
        FOREIGN KEY (id_turno) REFERENCES turnos (id_turno),
    CONSTRAINT solicitudes_ibfk_3
        FOREIGN KEY (id_departamento) REFERENCES departamentos (id_departamento)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  7. TABLA imagenes
--     Evidencia fotografica de cada solicitud. Las URLs apuntan al
--     servicio externo Cloudinary (separacion datos/multimedia).
-- =====================================================================
CREATE TABLE imagenes (
    id_imagen       INT NOT NULL AUTO_INCREMENT,
    url_cloudinary  VARCHAR(500) NOT NULL,
    fecha_subida    DATETIME NOT NULL,
    id_solicitud    INT NOT NULL,
    PRIMARY KEY (id_imagen),
    KEY id_solicitud (id_solicitud),
    CONSTRAINT imagenes_ibfk_1
        FOREIGN KEY (id_solicitud) REFERENCES solicitudes (id_solicitud)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  8. TABLA reportes
--     Reportes PDF generados al cerrar cada turno (consolidado de
--     solicitudes). Permite trazabilidad y descarga posterior.
-- =====================================================================
CREATE TABLE reportes (
    id_reporte        INT NOT NULL AUTO_INCREMENT,
    fecha_generacion  DATETIME NOT NULL,
    url_archivo       VARCHAR(500) DEFAULT NULL,
    id_turno          INT NOT NULL,
    id_supervisor     INT NOT NULL,
    PRIMARY KEY (id_reporte),
    KEY id_turno (id_turno),
    KEY id_supervisor (id_supervisor),
    CONSTRAINT reportes_ibfk_1
        FOREIGN KEY (id_turno) REFERENCES turnos (id_turno),
    CONSTRAINT reportes_ibfk_2
        FOREIGN KEY (id_supervisor) REFERENCES usuarios (id_usuario)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  9. TABLA solicitud_tipo_caso  (pivote N:M)
--     Una solicitud puede involucrar varios tipos de caso simultaneos
--     (por ej. accidente de transito + persona herida).
-- =====================================================================
CREATE TABLE solicitud_tipo_caso (
    id_solicitud  INT NOT NULL,
    id_tipo_caso  INT NOT NULL,
    PRIMARY KEY (id_solicitud, id_tipo_caso),
    KEY id_tipo_caso (id_tipo_caso),
    CONSTRAINT solicitud_tipo_caso_ibfk_1
        FOREIGN KEY (id_solicitud) REFERENCES solicitudes (id_solicitud),
    CONSTRAINT solicitud_tipo_caso_ibfk_2
        FOREIGN KEY (id_tipo_caso) REFERENCES tipos_caso (id_tipo_caso)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
-- 10. TABLA turno_patrullero  (pivote N:M)
--     Asignacion de patrulleros a turnos. Permite que varios patrulleros
--     trabajen en un mismo turno y registren solicitudes en paralelo.
-- =====================================================================
CREATE TABLE turno_patrullero (
    id_turno            INT NOT NULL,
    id_patrullero       INT NOT NULL,
    estado_asignacion   VARCHAR(50) DEFAULT NULL,
    PRIMARY KEY (id_turno, id_patrullero),
    KEY id_patrullero (id_patrullero),
    CONSTRAINT turno_patrullero_ibfk_1
        FOREIGN KEY (id_turno) REFERENCES turnos (id_turno),
    CONSTRAINT turno_patrullero_ibfk_2
        FOREIGN KEY (id_patrullero) REFERENCES usuarios (id_usuario)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_0900_ai_ci;


-- =====================================================================
--  Verificacion final - listar tablas creadas
-- =====================================================================
SHOW TABLES;
