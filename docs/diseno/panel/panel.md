# Diseño del panel web — MUNIO AAI

## 1. Objetivo

El panel web permite consultar el estado del gateway MUNIO AAI, revisar incidentes y bloqueos, gestionar determinadas acciones de seguridad y consultar las copias de seguridad y la auditoría.

El panel no sustituye a OPNsense ni permite configurar directamente la red, las reglas del firewall o las VPN.

## 2. Acceso y permisos

El acceso requiere autenticación mediante usuario y contraseña.

- Contraseñas almacenadas mediante hash Argon2.
- Sesión con caducidad tras 30 minutos de inactividad.
- Secretos y claves almacenados en variables de entorno (`.env`).
- Dos roles:
  - **admin:** puede consultar y ejecutar las acciones administrativas autorizadas.
  - **consulta:** únicamente puede consultar la información permitida.

## 3. Funcionalidades

### 3.1. Acceso seguro

Pantalla de inicio de sesión con usuario y contraseña.

Se registrarán los intentos de inicio de sesión, incluidos los fallidos, en la auditoría.

### 3.2. Estado de servicios

Muestra el estado de los siguientes componentes:

- OPNsense.
- Suricata.
- Servicio DNS.
- Túneles WireGuard.
- PostgreSQL.
- Contenedores de la máquina `munio-srv`.

También muestra el uso de CPU, memoria RAM y disco de `munio-srv`.

Los estados se representan mediante indicadores visuales:
- Verde: servicio operativo.
- Rojo: servicio con fallo.

La comprobación se realiza cada minuto y se conserva el estado en la base de datos.

### 3.3. Consulta de incidentes

Muestra un listado de incidentes detectados con filtros por:

- Zona.
- Tipo de incidente.
- Fecha.

Al seleccionar un incidente se muestra su detalle, incluyendo la información original de la alerta cuando esté disponible.

Los usuarios admin y consulta pueden acceder a esta sección.

### 3.4. Gestión de bloqueos

Muestra los bloqueos activos y el historial de bloqueos.

Permite:
- Consultar la IP bloqueada, zona, tipo y duración.
- Consultar el incidente que originó el bloqueo.
- Desbloquear una IP indicando obligatoriamente un motivo.
- Activar o desactivar el modo de solo alerta.

Los usuarios admin y consulta pueden consultar los bloqueos. Solo admin puede desbloquear IP o modificar el modo de solo alerta.

### 3.5. Copias de seguridad

Muestra el historial de copias realizadas con:

- Fecha.
- Tipo de copia.
- Tamaño.
- Resultado de la verificación.

Incluye un botón para iniciar una copia manual.

Los usuarios admin y consulta pueden consultar las copias. Solo admin puede iniciar una copia manual.

La restauración de copias se realizará desde consola siguiendo el procedimiento documentado, no desde el panel.

### 3.6. Auditoría

Muestra el registro de acciones realizadas en el sistema:

- Usuario.
- Acción.
- Elemento afectado.
- Fecha y hora.
- Dirección IP de origen.

Se registran, entre otras, las acciones de inicio y cierre de sesión, desbloqueos, cambios del modo de solo alerta y copias manuales.

Esta sección solo estará disponible para usuarios admin.

## 4. Diseño de pantallas

Se contemplan seis pantallas principales:

1. **Login:** formulario de autenticación.
2. **Estado:** resumen del estado de servicios y recursos del servidor.
3. **Incidentes:** listado filtrable y detalle de incidentes.
4. **Bloqueos:** bloqueos activos, historial y acciones administrativas.
5. **Copias:** historial y ejecución de copias manuales.
6. **Auditoría:** registro de acciones administrativas.

## 5. Seguridad y acceso a la red

- El panel estará accesible desde la zona de gestión y mediante VPN.
- El acceso web se realizará mediante Nginx con TLS.
- El firewall limitará el acceso a los orígenes autorizados.
- Las operaciones administrativas requerirán el rol admin.
- Las acciones administrativas quedarán registradas en auditoría.

## 6. Funciones fuera del alcance del panel

El panel no permitirá:

- Configurar reglas del firewall.
- Modificar zonas o interfaces de red.
- Configurar túneles VPN.
- Restaurar copias de seguridad.
- Ejecutar decisiones de bloqueo mediante inteligencia artificial.

La detección y decisión de respuesta automática corresponden al motor determinista del sistema. La IA, si se incorpora, tendrá únicamente una función explicativa.