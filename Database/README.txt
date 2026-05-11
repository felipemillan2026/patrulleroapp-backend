=======================================================================
  PatrulleroApp - Base de Datos Relacional (MySQL)
  Sistema de Gestion de Patrullaje Municipal
=======================================================================

Autor:        Felipe Millan Flores
Carrera:      Analista Programador
Institucion:  IPLACEX
Asignatura:   Proyecto de Titulo
Fecha:        Mayo 2026
Profesora:    Aida Villamar Gallardo


-----------------------------------------------------------------------
 1. CONTENIDO DEL PAQUETE
-----------------------------------------------------------------------

  PatrulleroApp_BD/
    |-- script_creacion.sql   Script de creacion de la base de datos
    |-- script_datos.sql      Script de carga de datos de prueba
    |-- MER.png               Modelo entidad-relacion (imagen)
    |-- MER.pdf               Modelo entidad-relacion (PDF)
    |-- MER.dot               Codigo fuente Graphviz del MER
    `-- README.txt            Este archivo


-----------------------------------------------------------------------
 2. STACK TECNOLOGICO Y AMBIENTE
-----------------------------------------------------------------------

  Motor de base de datos:  MySQL 9.4
  Hosting de la BD:        Railway (plan gratuito)
  Charset:                 utf8mb4
  Collation:               utf8mb4_0900_ai_ci
  Forma normal:            Tercera Forma Normal (3FN)
  Total de tablas:         10  (8 entidades + 2 pivote N:M)


-----------------------------------------------------------------------
 3. ESTRUCTURA DE LA BASE DE DATOS
-----------------------------------------------------------------------

  Tablas de catalogo:
    - roles              Perfiles del sistema (3 registros)
    - departamentos      Unidades municipales (5 registros)
    - tipos_caso         Tipos de procedimiento (20 registros)

  Tablas de entidades operativas:
    - usuarios           Funcionarios del sistema (6 registros)
    - turnos             Periodos operativos (3 registros)
    - solicitudes        Procedimientos en terreno (8 registros)
    - imagenes           Evidencia fotografica (11 registros)
    - reportes           PDFs consolidados de turno (2 registros)

  Tablas pivote (relaciones N:M):
    - solicitud_tipo_caso   Solicitudes <-> Tipos de caso
    - turno_patrullero      Turnos <-> Patrulleros


-----------------------------------------------------------------------
 4. RELACIONES PRINCIPALES (Foreign Keys)
-----------------------------------------------------------------------

  usuarios.id_rol               -> roles.id_rol
  turnos.id_supervisor          -> usuarios.id_usuario
  tipos_caso.id_departamento    -> departamentos.id_departamento

  solicitudes.id_patrullero     -> usuarios.id_usuario
  solicitudes.id_turno          -> turnos.id_turno
  solicitudes.id_departamento   -> departamentos.id_departamento

  imagenes.id_solicitud         -> solicitudes.id_solicitud

  reportes.id_turno             -> turnos.id_turno
  reportes.id_supervisor        -> usuarios.id_usuario

  solicitud_tipo_caso (PK compuesta):
    id_solicitud                -> solicitudes.id_solicitud
    id_tipo_caso                -> tipos_caso.id_tipo_caso

  turno_patrullero (PK compuesta):
    id_turno                    -> turnos.id_turno
    id_patrullero               -> usuarios.id_usuario


-----------------------------------------------------------------------
 5. JUSTIFICACION DEL DISENO EN 3FN
-----------------------------------------------------------------------

  El modelo cumple las tres formas normales:

  1FN: todos los atributos son atomicos y los registros son unicos
       (garantizado por las llaves primarias).

  2FN: todos los atributos no clave dependen completamente de la
       llave primaria, no de partes de ella.

  3FN: no existen dependencias transitivas; cada atributo depende
       directamente de la PK y no de otros atributos no clave.

  Adicionalmente:
    - El catalogo "roles" se mantiene como tabla independiente para
      garantizar integridad referencial sobre dominio cerrado, en linea
      con el principio de Codd (1970), permitir extensibilidad futura
      del catalogo, y acoplar el modelo con Spring Security/JWT que
      espera un identificador relacional para el claim de rol.
    - Las dos tablas pivote resuelven relaciones N:M entre solicitudes
      y tipos de caso, y entre turnos y patrulleros.


-----------------------------------------------------------------------
 6. INSTRUCCIONES DE EJECUCION
-----------------------------------------------------------------------

  REQUISITO: tener MySQL 8.0 o superior instalado localmente, o acceso
  a un servidor MySQL remoto.

  6.1. Ejecucion local con MySQL Workbench:

       a) Abrir MySQL Workbench y conectarse al servidor local.
       b) Abrir el archivo script_creacion.sql.
       c) Ejecutar el script completo (rayo amarillo o Ctrl+Shift+Enter).
          Esto crea la base de datos "patrulleroapp" y sus 10 tablas.
       d) Abrir el archivo script_datos.sql.
       e) Ejecutar el script completo.
          Esto carga los datos de prueba en todas las tablas.
       f) Verificar la creacion ejecutando:
              USE patrulleroapp;
              SHOW TABLES;
              SELECT COUNT(*) FROM solicitudes;

  6.2. Ejecucion via terminal (Linux/Mac):

       mysql -u root -p < script_creacion.sql
       mysql -u root -p < script_datos.sql

  6.3. Ejecucion via terminal (Windows):

       mysql -u root -p
       mysql> source C:/ruta/al/script_creacion.sql
       mysql> source C:/ruta/al/script_datos.sql


-----------------------------------------------------------------------
 7. ACCESO A LA BASE DE DATOS EN PRODUCCION (RAILWAY)
-----------------------------------------------------------------------

  La base de datos esta desplegada y operativa en Railway. La aplicacion
  PatrulleroApp accede a ella a traves del backend Java Spring Boot:

  URL del backend:
    https://patrulleroapp-backend-production.up.railway.app

  URL del frontend (donde se consume la BD via API REST):
    https://patrulleroapp-frontend.vercel.app

  Para verificar el funcionamiento de la BD a traves de la aplicacion,
  utilizar las siguientes credenciales de prueba:

    PERFIL SUPERVISOR
      Email:       felipemillan2865@gmail.com
      Password:    Supervisor2026!

    PERFIL CENTRALISTA
      Email:       coxino1982@gmail.com
      Password:    Centralista2026!

    PERFIL PATRULLERO
      Email:       rohirrimfelipe666@gmail.com
      Password:    Patrullero2026!

  Por motivos de seguridad, la URL del cluster MySQL en Railway no se
  expone publicamente. La conexion se realiza unicamente a traves del
  backend desplegado, mediante variables de entorno protegidas
  (DATABASE_URL, MYSQLUSER, MYSQLPASSWORD).


-----------------------------------------------------------------------
 8. CONSULTAS DE EJEMPLO PARA VERIFICACION
-----------------------------------------------------------------------

  -- Listar todas las solicitudes con su patrullero y departamento
  SELECT
      s.id_solicitud,
      CONCAT(u.nombre, ' ', u.apellido) AS patrullero,
      d.nombre AS departamento,
      s.fecha_hora,
      s.estado
  FROM solicitudes s
  JOIN usuarios u ON s.id_patrullero = u.id_usuario
  JOIN departamentos d ON s.id_departamento = d.id_departamento
  ORDER BY s.fecha_hora DESC;

  -- Cantidad de solicitudes por turno
  SELECT
      t.id_turno,
      t.tipo,
      t.estado AS estado_turno,
      COUNT(s.id_solicitud) AS total_solicitudes
  FROM turnos t
  LEFT JOIN solicitudes s ON t.id_turno = s.id_turno
  GROUP BY t.id_turno, t.tipo, t.estado;

  -- Solicitudes con sus tipos de caso (relacion N:M)
  SELECT
      s.id_solicitud,
      s.descripcion,
      GROUP_CONCAT(tc.descripcion SEPARATOR ', ') AS tipos_caso
  FROM solicitudes s
  JOIN solicitud_tipo_caso stc ON s.id_solicitud = stc.id_solicitud
  JOIN tipos_caso tc ON stc.id_tipo_caso = tc.id_tipo_caso
  GROUP BY s.id_solicitud, s.descripcion;


-----------------------------------------------------------------------
 9. CONTACTO
-----------------------------------------------------------------------

  En caso de dudas sobre la estructura o ejecucion de los scripts:

    Estudiante:     Felipe Millan Flores
    Repositorio:    https://github.com/felipemillan2026/patrulleroapp-backend

  Documento generado para la asignatura Proyecto de Titulo - IPLACEX,
  carrera Analista Programador, ano academico 2026.

=======================================================================
