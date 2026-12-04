# Guía de incorporación y mapa del proyecto — MUNIO AAI

**Objetivo:** que una persona que se incorpore al equipo pueda localizar los documentos y entender quién mantiene cada área, qué se ha trabajado en cada sprint y qué está todavía en desarrollo.  
**Repositorio:** https://github.com/geowhitiik-cloud/munio-aai  
**Última revisión documental:** 04/12/2026.

Para entender el objetivo, el alcance y la arquitectura, empieza por **Definición del proyecto** (definicion-proyecto.md). Esta guía explica dónde está cada cosa y cómo se organiza el trabajo.

## 1. Cómo empezar

1. Leer definicion-proyecto.md.
2. Leer esta guía para conocer la estructura y las responsabilidades.
3. Consultar el README de la carpeta antes de modificarla.
4. Revisar los documentos de diseño antes de cambiar una decisión técnica.
5. Comprobar la rama main antes de preparar una modificación.
6. No subir secretos, claves privadas, certificados privados, discos de máquinas virtuales ni exportaciones sensibles de OPNsense.

## 2. Mapa del repositorio

| Ruta | Qué contiene | Responsable principal |
|---|---|---|
| README.md | Entrada al repositorio y resumen de su estructura. Debe mantenerse sincronizado con las carpetas reales. | Alejandro |
| docs/diseno/ | Diseño del panel, API, ERD, respuesta automática y gestión de secretos. | Equipo; Alejandro coordina los documentos de servicios y panel |
| docs/red/ | Direccionamiento, matriz de reglas, zonas, DHCP, diagramas y documentación de red. | Germán |
| docs/red/evidencias/ | Capturas y resultados de pruebas de red, OPNsense, Kali y VLAN. | Germán |
| docs/plano/ | Plano físico: bocetos, versiones, archivos editables y PDF. | Trabajo de equipo; boceto inicial de Alejandro |
| docs/presupuesto/ | Presupuesto por gamas y documentación económica. | Alex |
| docs/informes/ | Informes individuales y documentos de cierre de cada sprint. La carpeta old/ conserva informes antiguos archivados. | Cada integrante; integración coordinada por Alejandro |
| docs/servicios/evidencias/ | Evidencias de Nginx, Compose, colector syslog y despliegue de servicios. | Alejandro |
| docs/sistemas/evidencias/ | Evidencias del bastionado, sistema Debian, Docker de servidor y PostgreSQL. | Alex |
| lab/ | Scripts PowerShell de VirtualBox, README del laboratorio, fichas de las VM y evidencias de recursos. | Germán prepara y valida el laboratorio; Alex participa en sistemas y recursos |
| opnsense/ | Material de configuración relacionado con OPNsense. Las exportaciones con secretos se guardan fuera de GitHub. | Germán |
| esquemas/ | Esquemas JSON de incidentes y bloqueos, validador y ejemplos. | Alejandro, coordinado con el diseño de detección de Germán |
| backend/ | Backend FastAPI: ingesta de alertas, motor de reglas y API/panel. | Alejandro |
| ataques/ | Scripts y material de pruebas de seguridad repetibles. | Germán |
| servidor/ | Carpeta que figura actualmente en main con documentación histórica de Docker Compose y Nginx. | En transición |
| srv/ | Estructura objetivo acordada para servicios y sistema: Compose, Nginx, colector, bastionado y base de datos. | Alejandro para servicios; Alex para bastionado y base de datos |

### 2.1. Transición de servidor/ a srv/

A fecha de esta guía, el README de main todavía referencia servidor/. La organización de Sprint 3 utiliza srv/ como estructura objetivo:

- Alejandro: srv/docker-compose.yml, srv/nginx/ y srv/colector/.
- Alex: srv/bastionado.sh y srv/db/.

No se deben mantener dos copias divergentes. Hasta que el cambio de nombre esté integrado en main, hay que comprobar la ruta real de la rama antes de crear o mover archivos.

## 3. Dónde encontrar cada decisión técnica

| Tema | Documento principal |
|---|---|
| Direcciones IP, VLAN, subredes, reservas y dominio | docs/red/direccionamiento.md |
| Reglas de comunicación y pruebas P01–P23 | docs/red/matriz-reglas.md |
| Configuración de zonas, DHCP y reservas realizadas | docs/red/zonas-dhcp.md |
| Diseño de respuesta automática, umbrales, excepciones y bloqueos | docs/diseno/respuesta-automatica.md |
| Funciones y permisos del panel | docs/diseno/panel.md |
| Endpoints y permisos de la API | docs/diseno/api.md |
| Entidades y relaciones de datos | Diagrama ERD en docs/diseno/ |
| Formatos JSON y validación | esquemas/ |
| Protección de credenciales y secretos | docs/diseno/secretos.md |
| Máquinas virtuales, recursos y scripts del laboratorio | lab/README.md |
| Plano físico | docs/plano/ |
| Presupuesto | docs/presupuesto/ |

Si dos documentos parecen contradecirse, no se debe elegir uno por intuición: comprobar la versión actual en main y los acuerdos posteriores del equipo.

## 4. Quién hace qué

### Germán Grifo — redes y seguridad

Responsable de:
- Direccionamiento, VLAN y zonas de red.
- Matriz de reglas y pruebas de conectividad.
- OPNsense, DHCP, firewall, VPN WireGuard y Suricata.
- Diseño técnico de la respuesta automática y criterios de detección.
- Kali, Alpine, ataques controlados y pentest.
- Preparación y validación del laboratorio oficial en VirtualBox.
- Evidencias de red en docs/red/evidencias/.

### Alex Guerra — sistemas, datos e IA

Responsable de:
- Sistema Debian 13 de munio-srv: cuentas, SSH, actualizaciones y bastionado.
- Cortafuegos nftables, fail2ban y configuración de sistema.
- Docker Engine y preparación del servidor para contenedores.
- PostgreSQL, tablas, esquema SQL, copias y restauraciones.
- Métricas y recursos de las máquinas.
- Ollama/IA local como ampliación subordinada a las reglas.
- Presupuesto y guía de instalación.
- Evidencias de sistemas en docs/sistemas/evidencias/.

### Alejandro Benito — servicios, panel y repositorio

Responsable de:
- Organización y mantenimiento documental del repositorio.
- Gestión de ramas, Pull Requests, integración y mantenimiento de main.
- Formatos JSON de incidentes y bloqueos y coordinación del ERD.
- Diseño e implementación de la API, ingesta, backend, panel y auditoría.
- Nginx, TLS, Docker Compose de los servicios y colector syslog.
- Revisión del SQL de Alex contra el ERD; el SQL y las tablas los desarrolla Alex.
- Evidencias de servicios en docs/servicios/evidencias/.
- Documentación de entregas e informes individuales.

**Límites de responsabilidad:** Alejandro no configura OPNsense, Kali ni las Alpine; Germán no modifica el bastionado ni el SQL de Alex; Alex no modifica los contenedores ni la configuración Nginx/colector de Alejandro. Los cambios compartidos se coordinan antes de aplicarlos en el laboratorio.

## 5. Historial de trabajo por sprints

### Sprint 1 — Solicitud y definición del proyecto

La solicitud inicial del proyecto corresponde al Sprint 1. En esta fase se establecieron el problema, los objetivos, el alcance y la propuesta inicial. La documentación posterior se reorganizó con la numeración oficial de sprints.

No se atribuyen aquí tareas individuales que no estén identificadas en los documentos de seguimiento.

### Sprint 2 — Diseño del laboratorio

**Periodo:** 16/11/2026–04/12/2026.  
**Review:** 04/12/2026.

Objetivo: cerrar el diseño técnico y preparar el laboratorio y la documentación necesaria para la implementación.

- **Germán:** direccionamiento, matriz de reglas, diseño de respuesta automática, documentación de red, scripts de preparación de VirtualBox, pruebas 802.1Q, importación de munio-srv, conectividad y evidencias de laboratorio.
- **Alex:** modelo de datos y decisiones de PostgreSQL, revisión de las fichas de máquinas y participación en la estimación económica/presupuesto.
- **Alejandro:** documentación del panel, API, ERD y secretos; organización de documentación; formatos y secuencia de ingesta; coordinación de aportaciones y evidencias; gestión e integración de Pull Requests e informes. Aportó el boceto inicial del plano físico y coordinó la incorporación de documentación al repositorio.

La tabla de recursos y las fichas de las siete VM se midieron en el laboratorio de Germán; Alex comprobó las fichas y Alejandro coordinó su integración. La verificación de conectividad y de la WAN fue realizada por Germán, no por Alejandro.

El trabajo de este sprint se integró mediante las PR #5–#23 y las actualizaciones posteriores de documentación de plano y presupuesto (#25 y #27). El informe específico de cierre del Sprint 2 se redactará por separado cuando estén consolidados todos los documentos y la definición del proyecto.

### Sprint 3 — Núcleo de segmentación

**Periodo:** 30/11/2026–13/12/2026.  
**Nota de calendario:** el Sprint 3 comenzó el 30/11 mientras el Sprint 2 mantenía su cierre formal y Review hasta el 04/12. Por eso hay actividad de ambos sprints en fechas coincidentes; los entregables deben clasificarse por su tarea, no solo por la fecha del commit.

Objetivo: poner en funcionamiento las cinco zonas con DHCP y reglas, bastionar munio-srv, preparar el acceso HTTPS al panel y recibir el syslog del firewall.

- **Germán:** configuración de zonas y DHCP, reservas, Kali en WAN con una sola tarjeta, reglas de la matriz, pruebas P01–P23, certificado y DNS, syslog remoto y pruebas de red. Las PR #28 y #29, con zonas/DHCP y Kali, están fusionadas en main a 02/12/2026. Las reglas y pruebas restantes siguen su planificación de Sprint 3.
- **Alex:** bastionado Debian, cuentas y SSH, nftables, fail2ban, Docker en el servidor, esquema PostgreSQL y actualización del presupuesto. La aplicación en el laboratorio oficial se hace en sesiones conjuntas.
- **Alejandro:** preparar srv/docker-compose.yml, Nginx con TLS, colector syslog TCP 514, pruebas locales, revisión del SQL de Alex contra el ERD, llevar la sesión de despliegue de servicios y documentar evidencias e informe.

### Sprints posteriores

La planificación posterior continúa hasta el cierre técnico previsto para el 15/04/2027. Las fechas y el alcance de cada sprint posterior deben consultarse en la planificación vigente del equipo y ajustarse al calendario definitivo del centro. No se deben presentar tareas futuras como trabajo ya realizado.

## 6. Cómo se trabaja y se integra

- Cada responsable prepara sus archivos y los prueba en su entorno.
- El laboratorio oficial está en el portátil de Germán; nadie lo modifica a distancia.
- Los cambios se aplican en sesiones conjuntas, con instantánea de VirtualBox antes y después.
- Se trabaja en ramas y Pull Requests para mantener trazabilidad.
- Alejandro administra el repositorio e integra los cambios en main tras comprobarlos. La revisión técnica se coordina según el tipo de cambio; no se presupone que una persona concreta tenga que revisar todas las PR.
- Las evidencias se guardan en la carpeta del área responsable.

## 7. Seguridad del repositorio

Nunca se suben a GitHub:
- Archivos .env con valores reales.
- Claves privadas, certificados privados o contraseñas.
- Exportaciones de OPNsense config.xml con secretos.
- Discos de máquinas virtuales (.vdi, .vmdk, .ova) ni instantáneas.

Se mantiene .env.example sin valores secretos para documentar las variables necesarias.

## 8. Mantenimiento de esta guía

Esta guía describe la organización conocida a 04/12/2026. Cuando se cree, renombre o mueva una carpeta, se debe actualizar este mapa y el README de la raíz en la misma entrega. Los resultados de pruebas se marcan como realizados solo cuando existe evidencia o una integración confirmada en main.
