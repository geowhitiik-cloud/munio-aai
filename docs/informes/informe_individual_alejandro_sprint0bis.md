# Informe individual de trabajo — MUNIO AAI

**Alumno:** Alejandro Benito  
**Proyecto:** MUNIO AAI  
**Periodo original:** Sprint 0 bis (16/11/2026–23/11/2026)  
**Seguimiento actualizado:** 25/11/2026  
**Correspondencia oficial:** Sprint 2 — Diseño del laboratorio (16/11/2026–04/12/2026)

---

## 1. Objetivo y responsabilidad individual

Durante este periodo he trabajado principalmente en el diseño de los servicios web, el panel de administración, la documentación funcional y la coordinación de la integración de los componentes de MUNIO AAI.

Mis responsabilidades individuales comprenden:

- Diseño funcional del panel web.
- Diseño de la base de datos y sus relaciones.
- Definición de la API del sistema.
- Diseño del flujo de respuesta ante incidentes.
- Documentación de seguridad y gestión de secretos.
- Integración entre detección de incidentes, PostgreSQL, bloqueos y panel.
- Definición del formato de incidentes y de los mecanismos de auditoría.
- Revisión de la documentación de red, direccionamiento y reglas para mantenerla coherente con las decisiones del equipo.

El trabajo se ha realizado coordinadamente con Germán Grifo y Alex Guerra, responsables de otras partes de la infraestructura.

## 2. Documentación y entregables de diseño completados

Los siguientes documentos y diagramas se crearon, versionaron y fusionaron en la rama principal (main) mediante la PR #5:

### 2.1. Diseño funcional del panel

**Archivo:** docs/diseno/panel.md

Se ha definido el diseño funcional del panel de MUNIO AAI, incluyendo:

- Consulta del estado de los servicios.
- Visualización y consulta de incidentes.
- Consulta de bloqueos activos.
- Gestión de desbloqueos manuales.
- Consulta del estado de las copias de seguridad.
- Consulta de auditoría.
- Separación de permisos entre los perfiles de administrador y consulta.

**Estado:** completado y fusionado en main.

### 2.2. Modelo entidad-relación de la base de datos

**Archivos:**
- docs/diseno/ERD-MUNIO-AAI.drawio
- docs/diseno/ERD-MUNIO-AAI.png

Se ha diseñado el modelo entidad-relación con siete tablas:

1. usuarios
2. estado_servicios
3. incidentes
4. bloqueos
5. lista_blanca
6. copias
7. auditoria

**Estado:** completado y fusionado en main.

### 2.3. Diseño de la API

**Archivo:** docs/diseno/api.md

Se ha documentado la API del sistema, definiendo las operaciones previstas para inicio y cierre de sesión, consulta del estado de los servicios, incidentes, bloqueos, desbloqueos manuales, modo solo alertas, copias de seguridad y auditoría.

También se han definido criterios de seguridad: perfiles de administrador y consulta, hash de contraseñas mediante Argon2, sesiones de 30 minutos, TLS a través de Nginx y acceso restringido a las redes de administración y VPN.

Se ha establecido que la ingesta de eventos se realizará internamente mediante syslog, sin exponer un endpoint público para esta función.

**Estado:** completado y fusionado en main.

### 2.4. Diagrama de secuencia de respuesta

**Archivos:**
- docs/diseno/secuencia-respuesta.drawio
- docs/diseno/secuencia-respuesta.png

Representa el flujo de respuesta ante un incidente, desde la detección y recepción del evento hasta su tratamiento y la posible aplicación de un bloqueo.

**Estado:** completado y fusionado en main.

### 2.5. Seguridad y gestión de secretos

**Archivo:** docs/diseno/secretos.md

Documenta el tratamiento de secretos y credenciales del sistema, incluyendo la protección de accesos, configuración sensible y claves.

**Estado:** completado y fusionado en main.

## 3. Trabajo de Git y GitHub

He trabajado con ramas individuales y solicitudes de integración para versionar y revisar los cambios.

- **PR #5 — Sprint 0 bis:** incorporó el panel, el modelo de datos, la API, el diagrama de secuencia y la documentación de secretos. Está fusionada en main.
- **PR #6 — Laboratorio:** incorporó el plan de direccionamiento y los scripts lab/crear-redes.ps1 y lab/conectar-vms.ps1. Está fusionada en main. Los scripts superaron la comprobación de sintaxis de PowerShell; queda documentar su ejecución y validación efectiva en el laboratorio.
- **PR #7 — Respuesta automática:** incorporó los criterios actualizados de detección y bloqueo. Está fusionada en main.
- **PR #8 — Correcciones y evidencias:** fusionada en `main` el 25/11/2026. Incluyó correcciones de documentación, ejemplos JSON y la prueba 802.1Q con sus tres capturas.

La PR #8 ya está integrada en `main`; sus documentos y evidencias forman parte de la rama principal.

## 4. Diseño y decisiones de respuesta automática

He participado en la revisión de las propuestas técnicas de respuesta automática y en la aprobación de los criterios junto con Germán.

### 4.1. Lista blanca y zonas protegidas

Se acordó proteger las direcciones de OPNsense en las interfaces correspondientes, el servidor MUNIO (10.10.10.10) y el equipo administrador (10.10.10.2).

La VPN y los equipos de pruebas no quedan protegidos frente a bloqueos automáticos. La red de gestión queda excluida de la regla flotante.

### 4.2. Cámaras registradas

La excepción de las cámaras registradas exige coincidencia de IP y MAC con el inventario. La excepción acordada es limitada: evita el bloqueo automático por cambio de zona; no debe interpretarse como una exención general frente a cualquier alerta o bloqueo. Si coincide la IP pero no la MAC, el dispositivo se trata como desconocido.

**Esta precisión corrige la redacción más amplia que figuraba en la versión anterior de este informe.**

### 4.3. WireGuard

Se acordó que WireGuard puede quedar sujeto al bloqueo de tráfico en el firewall, pero no se considera una fuente de intentos fallidos de autenticación para detección de fuerza bruta, porque descarta los paquetes no válidos en silencio. La retirada de la clave pública del peer corresponde al administrador; MUNIO no recibe permisos para modificar peers.

### 4.4. Umbrales de detección confirmados

En la actualización de criterios del 24/11 se confirmaron, entre otros, estos puntos:

- Fuerza bruta: 5 fallos en 10 minutos para SSH y accesos web.
- WireGuard queda fuera de la detección de fuerza bruta por no ofrecer intentos fallidos observables.
- RTSP se mantiene como detección obligatoria; el bloqueo requiere una fuente fiable de fallos de autenticación.
- Escaneo: 20 puertos distintos contra el mismo equipo en 60 segundos.
- Intentos entre zonas: 5 en 60 segundos, excluyendo broadcast y multicast.
- Dispositivo desconocido en el rango dinámico de cámaras: bloqueo desde el primer evento.
- Primer y segundo episodio de bloqueo automático: 1 hora; tercer episodio: 24 horas.
- Umbrales y duraciones configurables, con valores reducidos para pruebas.

Estos criterios se incorporaron mediante la PR #7, fusionada el 24/11.

### 4.5. Alias y reglas de firewall

Se actualizó el nombre del alias a munio_bloqueados, de tipo Host(s), y se documentó la regla flotante en las interfaces correspondientes, excluyendo gestión. La documentación de la PR #8 normaliza el nombre del alias y actualiza la matriz de reglas.

## 5. Direccionamiento y laboratorio

Se ha trabajado sobre la documentación de direccionamiento y la preparación de las redes virtuales.

La PR #6 integró en main:

- docs/red/direccionamiento.md
- lab/crear-redes.ps1
- lab/conectar-vms.ps1

Los dos scripts superaron la comprobación de sintaxis de PowerShell. La ejecución real y la comprobación de conectividad de las máquinas virtuales deben quedar verificadas y documentadas, no darse por completadas solo por superar la comprobación de sintaxis.

La propuesta de IP WAN fija de OPNsense `192.168.100.3` sigue pendiente de confirmación y configuración por parte de Alex.

## 6. Prueba 802.1Q del 25/11/2026

Germán ha realizado y documentado una prueba funcional de VLAN 802.1Q en OPNsense. He incorporado su memoria y las evidencias a la PR #8.

Resultados documentados:

- VLAN 20: conectividad ICMP permitida, 4 respuestas de 4.
- VLAN 50: conectividad ICMP bloqueada, 0 respuestas de 4, por la denegación por defecto.
- Las capturas muestran las etiquetas VLAN y los bloqueos registrados en el firewall.

Archivos incorporados a la PR #8:

- docs/red/memoria-real-simulado.md
- docs/red/evidencias/README.md
- docs/red/evidencias/8021q-01-ping-vlan20-y-captura.png
- docs/red/evidencias/8021q-02-captura-vlan50.png
- docs/red/evidencias/8021q-03-registro-firewall.png

**Estado:** integrados en `main` mediante la PR #8, fusionada el 25/11/2026. El commit de fusión es `aae71979392fe5cb3346fcca641a2fdc82557fad`.

## 7. Estado actual: completado, pendiente y fechas

El Sprint 2 oficial, «Diseño del laboratorio», comprende del 16/11/2026 al 04/12/2026. La fecha límite del sprint es el **04/12/2026**.

### 7.1. Completado e integrado en main

- Documentación de diseño del panel, base de datos, API, secuencia y secretos (PR #5).
- Integración del plan de direccionamiento y los scripts de preparación de redes virtuales (PR #6).
- Actualización de criterios de detección y respuesta automática (PR #7).

### 7.2. Integrado en main y correcciones adicionales

- PR #8 fusionada en `main` el 25/11/2026.
- Correcciones de direccionamiento, matriz de reglas, respuesta automática, documentación de OPNsense y ejemplos JSON.
- Memoria y tres capturas de la prueba 802.1Q aportadas por Germán.
- Nueva corrección pendiente de PR: añadir `munio` como fuente válida, actualizar el ejemplo 02 y explicitar el origen de los fallos de login del panel.

### 7.3. Pendiente de completar antes del 04/12/2026

1. Confirmar los recursos reales del portátil y dejar documentada la asignación de CPU, RAM y almacenamiento para las máquinas virtuales.
2. Cerrar la definición de las máquinas virtuales OPNsense, Debian, Kali y Alpine.
3. Ejecutar los scripts de creación y conexión de redes virtuales y comprobar su funcionamiento real.
4. Verificar y documentar la conectividad entre las máquinas virtuales y que la configuración corresponde al direccionamiento y las reglas acordadas.
5. Preparar una nueva PR con las correcciones adicionales de fuente `munio`, documentación e informe, y solicitar revisión antes de fusionarla.

La comprobación de sintaxis de los scripts ya está hecha; lo pendiente es su ejecución y validación efectiva en el laboratorio.

### 7.4. Confirmaciones externas pendientes

- **Germán:** revisar la nueva PR de correcciones cuando esté abierta y comunicar cualquier observación. La fuente de los fallos de autenticación del panel ya queda definida como los registros de la aplicación MUNIO, no Suricata.
- **Alex:** confirmar si la IP WAN fija de OPNsense será 192.168.100.3.

## 8. ¿Necesito algo de Germán?

La parte de pruebas de VLAN 802.1Q que Germán ha comunicado como terminada ya está documentada y sus capturas están incorporadas a la PR #8.

Por mi parte, necesito de Germán únicamente:

1. La revisión de la nueva PR de correcciones y sus observaciones o aprobación. La fuente de los fallos HTTPS del panel ya está documentada como los registros de la aplicación MUNIO.

No necesito que repita la prueba 802.1Q salvo que durante la revisión aparezca alguna discrepancia.

## 9. Conclusión y estado a 25/11/2026

El diseño funcional y documental principal está integrado en main. También están integradas las actualizaciones de laboratorio y de respuesta automática de las PR #6 y #7.

La PR #8 reunió las correcciones documentales y la evidencia de la prueba 802.1Q, y ya está fusionada en `main`.

El trabajo que queda para cerrar el Sprint 2 se concentra en terminar de definir los recursos y las máquinas virtuales, ejecutar y validar los scripts en el laboratorio, documentar las comprobaciones y cerrar la nueva PR de correcciones.

**Fecha de actualización:** 25/11/2026.  
**Fecha límite oficial del Sprint 2:** 04/12/2026.
