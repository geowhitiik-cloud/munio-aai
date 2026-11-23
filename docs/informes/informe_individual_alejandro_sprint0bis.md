# Informe individual de trabajo — MUNIO AAI

**Alumno:** Alejandro Benito  
**Proyecto:** MUNIO AAI  
**Periodo:** Sprint 0 bis (16/11/2026–23/11/2026, estado a fecha de 23/11/2026)  
**Correspondencia oficial:** Sprint 2 — Diseño del laboratorio (16/11/2026–04/12/2026)

---

## 1. Objetivo y responsabilidad individual

Durante este sprint he trabajado principalmente en el diseño de los servicios web, el panel de administración y la integración de los componentes de MUNIO AAI.

Mis responsabilidades individuales comprenden:

- Diseño funcional del panel web.
- Diseño de la base de datos y sus relaciones.
- Definición de la API del sistema.
- Diseño del flujo de respuesta ante incidentes.
- Documentación de seguridad y gestión de secretos.
- Integración entre la detección de incidentes, PostgreSQL, los bloqueos y el panel.
- Definición del formato de los incidentes y de los mecanismos de auditoría.

El trabajo se ha realizado coordinadamente con Germán Grifo y Alex Guerra, responsables de otras partes de la infraestructura.

## 2. Documentación y entregables completados

Los siguientes documentos y diagramas se han creado, versionado y fusionado en la rama principal (`main`) del repositorio.

### 2.1. Diseño funcional del panel

**Archivo:** `docs/diseno/panel.md`

Se ha definido el diseño funcional del panel de MUNIO AAI, incluyendo:

- Consulta del estado de los servicios.
- Visualización y consulta de incidentes.
- Consulta de bloqueos activos.
- Gestión de desbloqueos manuales.
- Consulta del estado de las copias de seguridad.
- Consulta de auditoría.
- Separación de permisos entre los perfiles de administrador y consulta.

**Estado:** completado y fusionado en `main`.

### 2.2. Modelo entidad-relación de la base de datos

**Archivos:**
- `docs/diseno/ERD-MUNIO-AAI.drawio`
- `docs/diseno/ERD-MUNIO-AAI.png`

Se ha diseñado el modelo entidad-relación con siete tablas:

1. `usuarios`
2. `estado_servicios`
3. `incidentes`
4. `bloqueos`
5. `lista_blanca`
6. `copias`
7. `auditoria`

El modelo contempla la relación entre usuarios, incidentes, bloqueos, lista blanca, copias y acciones registradas en auditoría.

**Estado:** completado y fusionado en `main`.

### 2.3. Diseño de la API

**Archivo:** `docs/diseno/api.md`

Se ha documentado la API del sistema, definiendo las operaciones previstas para:

- Inicio y cierre de sesión.
- Consulta del estado de los servicios.
- Consulta de incidentes.
- Consulta de bloqueos.
- Desbloqueos manuales con motivo obligatorio.
- Activación del modo solo alertas.
- Gestión de copias de seguridad.
- Consulta de auditoría.

También se han definido criterios de seguridad:

- Perfiles de administrador y consulta.
- Hash de contraseñas mediante Argon2.
- Sesiones de 30 minutos.
- Protección mediante TLS a través de Nginx.
- Acceso restringido a las redes de administración y VPN.

Se ha establecido que la ingesta de eventos se realizará internamente mediante syslog, sin exponer un endpoint público para esta función.

**Estado:** completado y fusionado en `main`.

### 2.4. Diagrama de secuencia de respuesta

**Archivos:**
- `docs/diseno/secuencia-respuesta.drawio`
- `docs/diseno/secuencia-respuesta.png`

Se ha elaborado el diagrama que representa el flujo de respuesta ante un incidente, desde la detección y recepción del evento hasta su tratamiento y la posible aplicación de un bloqueo.

**Estado:** completado y fusionado en `main`.

### 2.5. Seguridad y gestión de secretos

**Archivo:** `docs/diseno/secretos.md`

Se ha documentado el tratamiento de secretos y credenciales del sistema, incluyendo criterios de protección de accesos, configuración sensible y claves.

**Estado:** completado y fusionado en `main`.

## 3. Trabajo de Git y GitHub

He trabajado en la rama individual `sprint0bis-alejandro`.

He realizado las siguientes tareas:

- Creación y mantenimiento de los documentos de diseño.
- Versionado de los archivos mediante Git.
- Preparación de los cambios para su revisión.
- Creación de la solicitud de integración (Pull Request) del trabajo documental.
- Fusión de los cambios en `main`.
- Actualización de la copia local mediante `git pull origin main`.
- Comprobación de que la actualización se realizó correctamente, sin conflictos.

Los entregables quedaron integrados en el repositorio principal.

## 4. Diseño y aprobación de la respuesta automática

El 23/11/2026 he participado en la revisión de las propuestas técnicas de respuesta automática preparadas con Germán.

He revisado y aprobado los siguientes criterios, que Germán también ha confirmado:

### 4.1. Lista blanca y protección de dispositivos

Se ha acordado proteger:

- Las direcciones de OPNsense en las interfaces de las redes del laboratorio.
- El servidor MUNIO (`10.10.10.10`).
- El equipo administrador (`10.10.10.2`).

La VPN y los equipos de pruebas no quedan protegidos frente a bloqueos automáticos.

La gestión queda fuera de la regla flotante y el motor descarta las direcciones correspondientes con el motivo `zona_gestion`.

### 4.2. Excepción de cámaras registradas

Se ha definido que una cámara registrada debe coincidir tanto en IP como en MAC con el inventario.

Las cámaras registradas no recibirán bloqueos automáticos, independientemente del tipo de alerta que generen. El administrador podrá bloquearlas manualmente.

Si coincide la IP, pero no la MAC, el dispositivo se tratará como desconocido y podrá recibir un bloqueo automático.

### 4.3. WireGuard

Se ha aprobado:

- Incluir WireGuard en la regla flotante `MUNIO-BLK-01`.
- Bloquear el tráfico del usuario VPN mediante el firewall.
- Retirar manualmente la clave pública del peer por parte del administrador.
- Informar desde el panel de que queda pendiente retirar el peer.
- No conceder a la API de MUNIO permisos para modificar peers de WireGuard.

### 4.4. Detección de fuerza bruta

Se han aprobado estos criterios:

- RTSP contra cámaras: detección obligatoria.
- Fallos de autenticación del panel desde VPN: detección adicional, si se integra correctamente.
- SSH: registro informativo, sin generar bloqueos automáticos.

### 4.5. Alias y sincronización

Se ha aprobado el diseño siguiente:

- Alias de OPNsense: `MUNIO_BLOQUEADOS`.
- Tipo preferido: `External (advanced)`.
- PostgreSQL como fuente de verdad.
- Sincronización periódica del alias cada minuto.
- No modificar el alias a ciegas ante fallos de PostgreSQL o de la API.
- Mantener `Host(s)` como alternativa si no es posible limitar suficientemente los permisos de la API.

### 4.6. Criterios operativos de respuesta

También he aprobado los siguientes criterios:

- Contar conexiones distintas e ignorar retransmisiones SYN.
- Contabilizar reincidencias a partir de la finalización de un bloqueo automático anterior.
- Excluir bloqueos manuales y alertas durante un bloqueo activo del recuento de reincidencias.
- Aplicar un bloqueo de 24 horas en el tercer episodio.
- No atribuir automáticamente la reincidencia al dispositivo anterior cuando cambia la MAC de un dispositivo interno.
- Permitir únicamente a un administrador desactivar el modo solo alertas.
- Registrar en auditoría la activación y desactivación de dicho modo.
- Realizar hasta tres reintentos ante errores transitorios de API, sin reintentar errores 400, 401 o 403.
- Utilizar un único proceso escritor para evitar sobrescrituras del alias.
- Ante una emergencia, desactivar `MUNIO-BLK-01`, conservar el alias y avisar al administrador.
- Utilizar `Block` en lugar de `Reject`.
- Limitar los bloqueos automáticos a diez por minuto; al alcanzar el límite, activar el modo solo alertas.

**Estado:** decisiones aprobadas por Alejandro y confirmadas por Germán el 23/11/2026. Las comprobaciones técnicas correspondientes siguen pendientes de sus respectivos sprints.

## 5. Direccionamiento de Kali y VPN

Se ha confirmado la distribución de direcciones para los escenarios de prueba de Kali, que está bajo responsabilidad de Germán:

| Escenario | Dirección de Kali |
|---|---|
| WAN | `192.168.100.50` |
| Invitados | `10.10.50.90` |
| Confianza | `10.10.20.91` |
| VPN | `10.10.99.90` |

Se mantiene `10.10.99.11` para el primer usuario real de VPN y `10.10.99.91` como posible cliente adicional de pruebas.

**Estado:** distribución confirmada.

## 6. Coordinación con el equipo

Durante el sprint he participado en la revisión conjunta de los diseños y en la resolución de discrepancias entre la documentación y las decisiones técnicas.

En particular:

- He revisado las observaciones técnicas aportadas por Germán y su asistente de IA.
- He participado en la aclaración de los criterios de lista blanca y excepciones.
- He aprobado los criterios de respuesta automática.
- He enviado a Germán un resumen consolidado para su revisión.
- He obtenido su confirmación del conjunto de decisiones el 23/11/2026.

La asignación de la IP WAN fija de OPNsense continúa pendiente de Alex.

## 7. Tareas pendientes

A fecha de 23/11/2026, quedan las siguientes tareas de mi responsabilidad:

1. Crear el documento consolidado `docs/diseno/respuesta-automatica.md`.
2. Actualizar el Anexo E con los criterios aprobados de detección, lista blanca y bloqueos.
3. Revisar `docs/red/matriz-reglas.md` para mantener la coherencia con el diseño aprobado.
4. Actualizar el Anexo C con las direcciones definitivas de Kali y VPN.
5. Revisar los ejemplos JSON y las fichas de pruebas que puedan verse afectados por las decisiones.
6. Comprobar durante la integración que los incidentes llegan correctamente, se almacenan en PostgreSQL y se reflejan en el panel y la auditoría.

Las validaciones técnicas de WireGuard, API, Suricata, mDNS, umbrales, `flowbits`, errores 401 y estados `pf` se realizarán en los sprints correspondientes, coordinadamente con los responsables de infraestructura.

## 8. Conclusión

Durante este sprint he completado cinco entregables principales de diseño: panel, modelo de datos, API, diagrama de secuencia y documentación de secretos. Todos ellos están integrados en la rama principal del repositorio.

Además, he participado en la definición y aprobación de los criterios de respuesta automática, coordinando su revisión con Germán y dejando confirmadas las decisiones de diseño a fecha de 23/11/2026.

Mi trabajo se ha centrado en la capa de servicios, documentación, integración y diseño funcional de MUNIO AAI. La siguiente fase consiste en consolidar documentalmente las decisiones aprobadas y preparar su futura integración y validación en el laboratorio.

**Fecha de actualización:** 23/11/2026.