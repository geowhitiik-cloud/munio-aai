# Diseño de la API de MUNIO AAI

## 1. Objetivo

La API permite al panel web consultar el estado del sistema y gestionar las acciones autorizadas de respuesta automática.

La API se ejecutará en `munio-srv` y estará protegida mediante autenticación y control de permisos por rol.

## 2. Seguridad y acceso

- Acceso únicamente desde la zona de gestión y mediante VPN.
- Comunicación cifrada mediante HTTPS con Nginx y TLS.
- Autenticación mediante usuario y contraseña.
- Contraseñas almacenadas mediante hash Argon2.
- Sesiones con una duración de 30 minutos.
- Dos roles: `admin` y `consulta`.
- Las operaciones de modificación requieren el rol `admin`.
- Las acciones administrativas quedan registradas en la tabla `auditoria`.

## 3. Endpoints

| Método | Endpoint | Permiso | Auditoría |
|---|---|---|---|
| POST | `/login` | Todos | Sí, incluidos los intentos fallidos |
| POST | `/logout` | Usuario autenticado | Sí |
| GET | `/estado` | Admin y consulta | No |
| GET | `/incidentes` | Admin y consulta | No |
| GET | `/incidentes/{id}` | Admin y consulta | No |
| GET | `/bloqueos` | Admin y consulta | No |
| POST | `/bloqueos/{id}/desbloquear` | Solo admin | Sí |
| PUT | `/ajustes/solo-alertar` | Solo admin | Sí |
| GET | `/copias` | Admin y consulta | No |
| POST | `/copias` | Solo admin | Sí |
| GET | `/auditoria` | Solo admin | No |

## 4. Descripción de las operaciones

### Autenticación

- `POST /login`: verifica las credenciales y permite iniciar sesión.
- `POST /logout`: cierra la sesión activa.

Se registran tanto los accesos correctos como los intentos fallidos.

### Consultas

- `GET /estado`: devuelve el estado de los servicios supervisados.
- `GET /incidentes`: permite consultar y filtrar los incidentes registrados.
- `GET /incidentes/{id}`: devuelve el detalle de un incidente.
- `GET /bloqueos`: consulta los bloqueos activos y el historial.
- `GET /copias`: consulta las copias disponibles y su estado de verificación.
- `GET /auditoria`: permite consultar el registro de actividad administrativa. Solo disponible para administradores.

### Operaciones administrativas

- `POST /bloqueos/{id}/desbloquear`: solicita retirar un bloqueo. Requiere un motivo obligatorio.
- `PUT /ajustes/solo-alertar`: activa o desactiva el modo de solo alerta.
- `POST /copias`: solicita la ejecución de una copia de seguridad.

Estas operaciones requieren el rol `admin` y generan un registro de auditoría.

## 5. Auditoría

La tabla `auditoria` almacena las acciones relevantes realizadas desde el panel.

Se registran, como mínimo:

- Inicios de sesión correctos y fallidos.
- Cierres de sesión.
- Desbloqueos manuales y su motivo.
- Activación y desactivación del modo solo-alertar.
- Solicitudes manuales de copias de seguridad.

Cada registro incluye:

- Usuario que realiza la acción.
- Acción ejecutada.
- Objetivo de la acción.
- Fecha y hora.
- Dirección IP de origen.

## 6. Ingesta de alertas

La recepción de alertas de Suricata y del firewall no se realiza mediante un endpoint público de esta API.

La ingesta se procesa internamente en `munio-srv` a partir de los eventos recibidos por syslog. Estos eventos se normalizan y almacenan como incidentes en PostgreSQL.

## 7. Límites de la API

La API del panel no permite:

- Configurar reglas del firewall.
- Modificar zonas o direccionamiento de red.
- Gestionar la configuración de WireGuard.
- Ejecutar decisiones de bloqueo mediante inteligencia artificial.
- Restaurar copias de seguridad desde el panel.

La detección y decisión de respuesta automática corresponden al motor determinista del sistema. La API de OPNsense se utiliza internamente para gestionar el alias de bloqueos, no como una interfaz de administración general desde el panel.

## 8. Aspectos pendientes de implementación

Los contratos concretos de petición y respuesta, los códigos HTTP y el formato definitivo de los mensajes de error se especificarán durante la implementación, respetando los esquemas y decisiones técnicas aprobados por el equipo.