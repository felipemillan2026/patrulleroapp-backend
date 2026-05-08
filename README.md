# PatrulleroApp — Backend

API REST para la gestión digitalizada de procedimientos operativos de patrulleros municipales. Reemplaza la comunicación informal por radio, teléfono y WhatsApp con un sistema estructurado y trazable.

Este repositorio contiene únicamente la capa de servicios (backend). La interfaz de usuario reside en el repositorio independiente [`patrulleroapp-frontend`](#repositorio-frontend).

---

## Tabla de contenidos

1. [Descripción del proyecto](#descripción-del-proyecto)
2. [Stack tecnológico](#stack-tecnológico)
3. [Arquitectura](#arquitectura)
4. [Modelo de datos](#modelo-de-datos)
5. [Requisitos previos](#requisitos-previos)
6. [Instalación paso a paso](#instalación-paso-a-paso)
7. [Variables de entorno](#variables-de-entorno)
8. [Ejecución en desarrollo](#ejecución-en-desarrollo)
9. [Endpoints de la API](#endpoints-de-la-api)
10. [Roles y permisos](#roles-y-permisos)
11. [Despliegue en producción](#despliegue-en-producción)
12. [Estructura del proyecto](#estructura-del-proyecto)
13. [Repositorio frontend](#repositorio-frontend)

---

## Descripción del proyecto

PatrulleroApp es un sistema web para la administración de procedimientos operativos en terreno realizados por patrulleros municipales. Permite registrar, consultar, asignar y dar seguimiento a las solicitudes generadas durante un turno de trabajo, integrando geolocalización, evidencia fotográfica y notificación automática a los departamentos responsables.

El backend expone una API REST stateless que es consumida por el frontend React. Toda la autenticación se realiza mediante tokens JWT firmados con HMAC-SHA256.

## Stack tecnológico

| Componente             | Tecnología                                    |
| ---------------------- | --------------------------------------------- |
| Lenguaje               | Java 21                                       |
| Framework              | Spring Boot 3.5.13                            |
| Seguridad              | Spring Security + JWT (jjwt 0.12.6) + BCrypt  |
| Persistencia           | Spring Data JPA + Hibernate                   |
| Base de datos          | MySQL 9.4 (Railway)                           |
| Generación de PDF      | iTextPDF 5.5.13.4                             |
| Notificaciones email   | Resend API (HTTP)                             |
| Build                  | Maven 3.9.x (incluido vía `mvnw`)             |
| Contenedor             | Docker (Eclipse Temurin 21 Alpine)            |

## Arquitectura

El backend sigue una arquitectura por capas con separación de responsabilidades:

```
┌──────────────────────────────────────────────────────────┐
│  Controller   →  Endpoints REST + validación de roles    │
├──────────────────────────────────────────────────────────┤
│  Service      →  Lógica de negocio + reglas operativas   │
├──────────────────────────────────────────────────────────┤
│  Repository   →  Acceso a datos vía Spring Data JPA      │
├──────────────────────────────────────────────────────────┤
│  Model        →  Entidades JPA mapeadas a tablas         │
├──────────────────────────────────────────────────────────┤
│  Security     →  Filtro JWT por request + CORS           │
└──────────────────────────────────────────────────────────┘
```

Cada solicitud HTTP pasa por el `JwtFilter` antes de llegar al controller. El filtro extrae el token del header `Authorization`, valida la firma, y carga el rol del usuario en el `SecurityContext` para que las anotaciones de Spring Security puedan validar los permisos.

## Modelo de datos

Modelo relacional en tercera forma normal (3NF), compuesto por 10 tablas:

| Tabla                    | Descripción                                              |
| ------------------------ | -------------------------------------------------------- |
| `roles`                  | Roles del sistema: supervisor, centralista, patrullero   |
| `usuarios`               | Cuentas de acceso vinculadas a un rol                    |
| `departamentos`          | Departamentos municipales con su correo de notificación  |
| `tipos_caso`             | Categorías de casos por departamento                     |
| `turnos`                 | Turnos abiertos por un supervisor (mañana/tarde/noche)   |
| `turno_patrullero`       | Tabla puente N:M entre turnos y patrulleros              |
| `solicitudes`            | Procedimientos registrados por un patrullero             |
| `solicitud_tipo_caso`    | Tabla puente N:M entre solicitudes y tipos de caso       |
| `imagenes`               | URLs de Cloudinary asociadas a una solicitud             |
| `reportes`               | Registro de reportes PDF generados por turno             |

## Requisitos previos

Antes de comenzar, asegúrate de tener instalado:

- **Java JDK 21** o superior — [descarga](https://adoptium.net/)
- **Git** — para clonar el repositorio
- **MySQL 9.4** — local, o acceso a una instancia en Railway
- **Maven** — no es necesario instalarlo; el proyecto incluye `mvnw` (Maven Wrapper)
- **Visual Studio Code** (recomendado) con las extensiones *Extension Pack for Java* y *Spring Boot Extension Pack*

Verifica las versiones:

```bash
java -version
git --version
mysql --version
```

## Instalación paso a paso

### 1. Clonar el repositorio

```bash
git clone https://github.com/USUARIO/patrulleroapp-backend.git
cd patrulleroapp-backend
```

### 2. Crear la base de datos

Conéctate a tu servidor MySQL y crea la base de datos:

```sql
CREATE DATABASE patrulleroapp_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

Luego ejecuta el script `schema.sql` que se entrega junto con el proyecto para crear las 10 tablas y cargar los datos iniciales (roles, departamentos y tipos de caso).

### 3. Configurar las variables de la aplicación

Copia el archivo de ejemplo y rellénalo con tus credenciales:

```bash
cp src/main/resources/application.properties.example src/main/resources/application.properties
```

Edita `src/main/resources/application.properties` con los valores correspondientes (ver siguiente sección).

### 4. Instalar dependencias y compilar

```bash
./mvnw clean install
```

En Windows usa `mvnw.cmd` en lugar de `./mvnw`.

### 5. Verificar la conexión

Si todo está correcto, deberías ver en la consola que Hibernate detecta las tablas y el servidor arranca en el puerto 8080.

## Variables de entorno

El archivo `application.properties` debe contener:

```properties
# ── Base de datos ─────────────────────────────────────────────────────
spring.datasource.url=jdbc:mysql://localhost:3306/patrulleroapp_db?useSSL=false&serverTimezone=America/Santiago
spring.datasource.username=TU_USUARIO_MYSQL
spring.datasource.password=TU_PASSWORD_MYSQL
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver

# ── JPA / Hibernate ───────────────────────────────────────────────────
spring.jpa.hibernate.ddl-auto=none
spring.jpa.show-sql=true
spring.jpa.open-in-view=false
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQLDialect

# ── Servidor ──────────────────────────────────────────────────────────
server.port=8080

# ── Notificaciones por email (Resend) ─────────────────────────────────
# Obtén tu API key en https://resend.com (plan gratuito disponible)
resend.api.key=re_xxxxxxxxxxxxxxxxxxxxxxxx

# ── CORS ──────────────────────────────────────────────────────────────
allowed.origins=http://localhost:5173

# ── Aplicación ────────────────────────────────────────────────────────
spring.application.name=patrulleroapp-backend
```

Para producción, usa el perfil `prod` que lee las mismas variables desde el entorno del sistema (ver sección de despliegue).

## Ejecución en desarrollo

Una vez configurado todo, levanta el servidor:

```bash
./mvnw spring-boot:run
```

El backend queda disponible en `http://localhost:8080`. Puedes verificar que está vivo con:

```bash
curl http://localhost:8080/api/auth/hash?password=test123
```

## Endpoints de la API

Todos los endpoints (excepto `/api/auth/**`) requieren el header:

```
Authorization: Bearer <token-jwt>
```

### Autenticación

| Método | Ruta                              | Descripción                        | Rol         |
| ------ | --------------------------------- | ---------------------------------- | ----------- |
| POST   | `/api/auth/login`                 | Autenticación, devuelve token JWT  | Público     |
| GET    | `/api/auth/hash?password=xxx`     | Generar hash BCrypt (utilidad dev) | Público     |

### Turnos

| Método | Ruta                              | Descripción                        | Rol         |
| ------ | --------------------------------- | ---------------------------------- | ----------- |
| POST   | `/api/turnos/abrir`               | Abrir un nuevo turno               | Supervisor  |
| PUT    | `/api/turnos/cerrar`              | Cerrar el turno activo             | Supervisor  |
| GET    | `/api/turnos/activo`              | Consultar turno activo             | Autenticado |
| GET    | `/api/turnos/historial`           | Listado de turnos cerrados         | Supervisor  |
| GET    | `/api/turnos/ultimo-cerrado`      | Último turno cerrado               | Supervisor  |
| GET    | `/api/turnos/patrulleros`         | Patrulleros activos del sistema    | Supervisor  |
| GET    | `/api/turnos/patrulleros-activos` | Patrulleros del turno activo       | Centralista |
| GET    | `/api/turnos/{id}/reporte`        | Descargar reporte PDF del turno    | Supervisor  |

### Solicitudes

| Método | Ruta                                  | Descripción                                | Rol          |
| ------ | ------------------------------------- | ------------------------------------------ | ------------ |
| POST   | `/api/solicitudes`                    | Crear nueva solicitud                      | Patrullero   |
| PUT    | `/api/solicitudes/{id}`               | Editar solicitud propia                    | Patrullero   |
| PUT    | `/api/solicitudes/{id}/centralista`   | Editar solicitud (descripción, notas, etc) | Centralista  |
| PUT    | `/api/solicitudes/{id}/estado`        | Cambiar estado de la solicitud             | Centralista  |
| GET    | `/api/solicitudes/mis-solicitudes`    | Solicitudes del patrullero autenticado     | Patrullero   |
| GET    | `/api/solicitudes/turno-activo`       | Todas las solicitudes del turno actual     | Centralista  |
| GET    | `/api/solicitudes/turno/{idTurno}`    | Solicitudes históricas de un turno         | Supervisor   |

### Departamentos y catálogos

| Método | Ruta                                       | Descripción                          | Rol         |
| ------ | ------------------------------------------ | ------------------------------------ | ----------- |
| GET    | `/api/departamentos`                       | Listar departamentos activos         | Autenticado |
| GET    | `/api/departamentos/{id}/tipos-caso`       | Tipos de caso del departamento       | Autenticado |

### Usuarios

| Método | Ruta                                  | Descripción                          | Rol         |
| ------ | ------------------------------------- | ------------------------------------ | ----------- |
| GET    | `/api/usuarios`                       | Listar todos los usuarios            | Supervisor  |
| POST   | `/api/usuarios`                       | Crear nuevo usuario                  | Supervisor  |
| PUT    | `/api/usuarios/{id}`                  | Actualizar usuario                   | Supervisor  |
| PUT    | `/api/usuarios/{id}/toggle-activo`    | Activar/desactivar usuario           | Supervisor  |
| GET    | `/api/usuarios/mi-perfil`             | Datos del usuario autenticado        | Autenticado |
| PUT    | `/api/usuarios/mi-perfil`             | Actualizar perfil propio             | Autenticado |

## Roles y permisos

| Rol             | Funcionalidades principales                                                  |
| --------------- | ---------------------------------------------------------------------------- |
| **Supervisor**  | Abre y cierra turnos, gestiona usuarios (CRUD), descarga reportes PDF, consulta historial completo de turnos y solicitudes |
| **Centralista** | Monitorea solicitudes en tiempo real, cambia su estado (pendiente / en proceso / cerrada), edita notas y reasigna patrulleros |
| **Patrullero**  | Registra procedimientos en terreno con geolocalización GPS y hasta 10 imágenes, consulta y edita sus propias solicitudes |

## Despliegue en producción

El backend está desplegado en **Railway** usando el `Dockerfile` incluido en la raíz del proyecto. El despliegue se activa automáticamente con cada `push` a la rama `main`.

### Variables de entorno requeridas en Railway

Configura estas variables desde el panel de Railway antes del primer despliegue:

| Variable                              | Ejemplo                                              | Descripción                              |
| ------------------------------------- | ---------------------------------------------------- | ---------------------------------------- |
| `SPRING_PROFILES_ACTIVE`              | `prod`                                               | Activa el perfil de producción           |
| `SPRING_DATASOURCE_URL`               | `jdbc:mysql://host:3306/railway?useSSL=true`         | URL de la BD MySQL en Railway            |
| `SPRING_DATASOURCE_USERNAME`          | `root`                                               | Usuario MySQL                            |
| `SPRING_DATASOURCE_PASSWORD`          | `xxxxxxxxxxxx`                                       | Password MySQL                           |
| `SPRING_DATASOURCE_DRIVER_CLASS_NAME` | `com.mysql.cj.jdbc.Driver`                           | Driver JDBC                              |
| `RESEND_API_KEY`                      | `re_xxxxxxxxxxxxxxxxxxxxxxxx`                        | API key de Resend para envío de correos  |
| `ALLOWED_ORIGINS`                     | `https://patrulleroapp.vercel.app`                   | Origen permitido para CORS               |
| `PORT`                                | `8080`                                               | Puerto (Railway lo inyecta automáticamente) |

### Build con Docker (opcional, prueba local)

```bash
docker build -t patrulleroapp-backend .
docker run -p 8080:8080 \
  -e SPRING_DATASOURCE_URL=... \
  -e SPRING_DATASOURCE_USERNAME=... \
  -e SPRING_DATASOURCE_PASSWORD=... \
  -e RESEND_API_KEY=... \
  patrulleroapp-backend
```

## Estructura del proyecto

```
patrulleroapp-backend/
├── src/main/java/cl/patrulleroapp/backend/
│   ├── BackendApplication.java          # Punto de entrada Spring Boot
│   ├── controller/                      # Endpoints REST
│   │   ├── AuthController.java
│   │   ├── TurnoController.java
│   │   ├── SolicitudController.java
│   │   ├── DepartamentoController.java
│   │   └── UsuarioController.java
│   ├── service/                         # Lógica de negocio
│   │   ├── AuthService.java
│   │   ├── TurnoService.java
│   │   ├── SolicitudService.java
│   │   ├── UsuarioService.java
│   │   ├── ReporteService.java          # Generación de PDF con iText
│   │   ├── EmailService.java            # Notificaciones vía Resend
│   │   └── CustomUserDetailsService.java
│   ├── repository/                      # Spring Data JPA
│   ├── model/                           # Entidades JPA
│   ├── dto/                             # Objetos de transferencia
│   └── security/                        # JWT + Spring Security
│       ├── SecurityConfig.java
│       ├── JwtFilter.java
│       └── JwtUtil.java
├── src/main/resources/
│   ├── application.properties.example   # Plantilla de configuración
│   └── application-prod.properties      # Perfil de producción
├── Dockerfile                           # Build para Railway
├── pom.xml                              # Dependencias Maven
├── mvnw / mvnw.cmd                      # Maven Wrapper
└── README.md
```

## Repositorio frontend

La interfaz de usuario está en un repositorio separado:

**[patrulleroapp-frontend](https://github.com/USUARIO/patrulleroapp-frontend)** — Aplicación React 19 + Vite que consume esta API.

---

## Autor

**Felipe Millán Flores** — Proyecto de Título · Analista Programador · IPLACEX

## Licencia

Proyecto académico desarrollado para fines de titulación. Uso restringido al ámbito municipal.
