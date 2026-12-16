# Servicios de munio-srv

## 1. Descripción

Esta carpeta contiene los servicios desplegados en `munio-srv`, servidor basado en Debian 13 con dirección IP `10.10.10.10`.

Durante el Sprint 3 se preparan los servicios web y de recepción de registros mediante Docker Compose.

## 2. Estructura

| Ruta | Contenido |
|---|---|
| `docker-compose.yml` | Define y coordina los contenedores de los servicios. |
| `nginx/` | Configuración de Nginx y página provisional del panel. |
| `colector/` | Configuración de rsyslog para recibir y almacenar registros de OPNsense. |

Cada servicio dispone de su propio README cuando necesita instrucciones específicas.

## 3. Responsables

- **Alex:** sistema y base de datos.
- **Alejandro:** servicios, Nginx y colector de registros.

La configuración del sistema y la base de datos se mantiene en las ubicaciones correspondientes del repositorio y no debe duplicarse aquí.

## 4. Gestión de secretos

Los valores sensibles y credenciales se guardan en un archivo `.env` local, que nunca debe subirse al repositorio.

El archivo `.env.example` contiene únicamente los nombres de las variables necesarias, sin valores secretos.

Los certificados y claves privadas tampoco deben incorporarse al repositorio.

## 5. Alcance por sprints

- **Sprint 3:** servicios web con Nginx y TLS, y recepción y almacenamiento de registros mediante el colector.
- **Sprint 4:** PostgreSQL y copias de seguridad, según la planificación del proyecto.

Consulta el README de cada servicio y la documentación de `docs/` para conocer su configuración y las pruebas realizadas.
