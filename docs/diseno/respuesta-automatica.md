# Diseño de la respuesta automática — MUNIO AAI

**Responsables:** Germán (reglas y seguridad) · Alejandro (secuencia, ingesta e integración) · Alex (sistemas e infraestructura)
**Fase:** Sprint 0 bis — Diseño
**Actualización:** 23/11/2026
**Estado:** decisiones de diseño aprobadas; validaciones técnicas pendientes según el apartado 11.

## 1. Objetivo

Cuando MUNIO detecta actividad sospechosa, puede solicitar a OPNsense el bloqueo de la IP de origen sin esperar a una intervención humana.

La respuesta debe ser:

- **Controlada:** solo actúa ante señales fiables y respeta límites de seguridad.
- **Trazable:** cada bloqueo, desbloqueo y decisión relevante queda registrado.
- **Reversible:** los bloqueos automáticos tienen caducidad y el administrador puede desbloquear manualmente.
- **Segura ante fallos:** si PostgreSQL o la API no están disponibles, MUNIO no modifica el alias a ciegas.

## 2. Recorrido de una alerta

1. **Detección:** Suricata, en modo IDS, y los registros del firewall de OPNsense generan eventos.
2. **Envío:** OPNsense envía los registros por syslog a `munio-srv` (`10.10.10.10`).
3. **Ingesta:** MUNIO recibe y normaliza los eventos para que el motor pueda procesarlos.
4. **Evaluación:** el motor agrupa los eventos, identifica el origen, la zona y el tipo de actividad, y comprueba los umbrales.
5. **Exclusiones:** antes de solicitar un bloqueo, comprueba las IP protegidas, la zona de origen y el inventario de cámaras.
6. **Decisión:** si se cumple una condición de bloqueo y no existe una excepción, se registra la decisión en PostgreSQL.
7. **Aplicación:** el proceso encargado de sincronizar los bloqueos actualiza el alias `MUNIO_BLOQUEADOS` de OPNsense.
8. **Panel:** el incidente y el bloqueo aparecen en el panel, con su motivo y su estado.
9. **Caducidad y reconciliación:** MUNIO comprueba periódicamente los bloqueos activos y mantiene el alias sincronizado con PostgreSQL.

PostgreSQL es la fuente de verdad de los bloqueos. El alias de OPNsense representa los bloqueos que deben estar aplicados en el firewall.

## 3. Detecciones y condiciones de bloqueo

Las detecciones aprobadas son las siguientes:

| Actividad | Tratamiento |
|---|---|
| Fuerza bruta contra RTSP de las cámaras | Detección obligatoria y susceptible de bloqueo automático |
| Fallos de inicio de sesión del panel desde la VPN | Detección adicional, si la integración resulta viable |
| Intentos contra SSH | Informativos; no provocan bloqueos automáticos |
| Saltos o intentos de acceso entre zonas | Se evalúan mediante los registros de las reglas de denegación y los umbrales que se validarán en el laboratorio |
| Actividad de cámaras registradas | Genera avisos, pero nunca un bloqueo automático |
| Dispositivo desconocido en la zona de cámaras | Puede recibir un bloqueo automático si no coincide con el inventario autorizado |

### 3.1. Umbrales

Los umbrales concretos, las ventanas temporales y el tratamiento de eventos duplicados se validarán durante S2–S3.

No se consideran definitivos los valores iniciales que aparecían en el borrador anterior. Se probarán, entre otros aspectos:

- Número de conexiones distintas necesarias para activar una detección.
- Ventana temporal de evaluación.
- Orden de evaluación de las reglas y sus `flowbits`.
- Tratamiento de respuestas HTTP 401 duplicadas.
- Diferenciación entre conexiones nuevas y retransmisiones.

### 3.2. Recuento de intentos

- Se cuentan conexiones distintas.
- Las retransmisiones SYN no cuentan como intentos nuevos.
- Para TCP y UDP se utiliza la combinación de origen, destino, protocolo y puertos (4-tupla).
- Para ICMP se identifica el destino.
- Los eventos de mDNS por UDP 5353 quedan excluidos del recuento de intentos.
- Las alertas producidas mientras una IP mantiene un bloqueo activo no cuentan para reincidencia.

## 4. Lista blanca y excepciones

### 4.1. Direcciones protegidas

Las siguientes direcciones no pueden recibir bloqueos automáticos:

| Equipo o interfaz | Dirección |
|---|---|
| OPNsense — Gestión | `10.10.10.1` |
| OPNsense — Confianza | `10.10.20.1` |
| OPNsense — IoT | `10.10.30.1` |
| OPNsense — Cámaras | `10.10.40.1` |
| OPNsense — Invitados | `10.10.50.1` |
| OPNsense — VPN | `10.10.99.1` |
| Servidor MUNIO | `10.10.10.10` |
| Equipo administrador | `10.10.10.2` |

La IP fija de la interfaz WAN de OPNsense queda pendiente de que Alex la asigne.

La zona de gestión queda excluida de la regla flotante. Además, el motor descarta los eventos cuyo origen pertenece a gestión, registrando el motivo `zona_gestion`.

### 4.2. VPN y Kali

La VPN no está protegida frente a bloqueos automáticos. Sus usuarios pueden ser bloqueados si generan actividad que supere las condiciones establecidas.

Kali tampoco está protegida: se utiliza para realizar pruebas desde distintas zonas.

Direcciones de Kali:

| Ubicación de prueba | Dirección |
|---|---|
| WAN | `192.168.100.50` |
| Invitados | `10.10.50.90` |
| Confianza | `10.10.20.91` |
| VPN | `10.10.99.90` |

La administración de Kali corresponde a Germán.

### 4.3. Cámaras registradas

Una cámara se considera registrada únicamente cuando coinciden su dirección IP y su dirección MAC con el inventario autorizado.

- Las cámaras registradas nunca reciben bloqueos automáticos, independientemente del tipo de alerta.
- Sus eventos pueden generar avisos en el panel.
- El administrador puede bloquearlas manualmente.
- Si una IP coincide con una cámara registrada, pero la MAC es distinta, el dispositivo se considera desconocido y puede recibir un bloqueo automático.
- Las cámaras registradas deben identificarse mediante la pareja IP-MAC, no únicamente por la reserva de IP.

## 5. Aplicación de bloqueos en OPNsense

### 5.1. Alias

Se utilizará el alias:

`MUNIO_BLOQUEADOS`

El tipo preferido es `External (advanced)`, para permitir una gestión externa controlada.

Si no es posible restringir suficientemente los permisos de la API con ese tipo, se valorará utilizar `Host(s)` como alternativa.

### 5.2. Regla flotante

Se utilizará la regla flotante:

`MUNIO-BLK-01`

Características previstas:

- Acción: `Block`.
- `Quick`: activado.
- Registro: activado.
- Origen: alias `MUNIO_BLOQUEADOS`.
- Interfaces: las necesarias para cubrir las zonas internas y WireGuard.
- La zona de gestión queda excluida.
- No se utilizará `Reject`.

La selección exacta de la interfaz WireGuard y el comportamiento de la regla en OPNsense 26.7 deben validarse en S1.

### 5.3. Sincronización del alias

PostgreSQL es la fuente de verdad. El alias se sincroniza cada minuto con los bloqueos que deben estar activos.

La sincronización debe:

1. Añadir al alias los bloqueos activos que falten.
2. Retirar del alias las IP que ya no tengan un bloqueo activo en PostgreSQL.
3. Registrar las operaciones y sus resultados.
4. Respetar las fechas de caducidad.
5. Registrar la hora real de finalización cuando un bloqueo expire durante una caída del servicio.

Debe existir un único proceso escritor encargado de actualizar el alias.

Si PostgreSQL o la API no están disponibles, MUNIO no debe vaciar el alias ni modificarlo a ciegas.

La reconciliación también debe ejecutarse al arrancar, reiniciar o restaurar el servicio, además de la sincronización periódica.

## 6. Usuarios y permisos de API

| Usuario | Función | Criterio de permisos |
|---|---|---|
| `munio-api` | Gestionar las entradas del alias de bloqueos | Solo los permisos imprescindibles para la operación sobre el alias |
| `munio-backup` | Descargar copias de configuración | Permisos de descarga, sin restauración |

Los nombres exactos de los privilegios disponibles deben comprobarse en OPNsense 26.7.

La API de MUNIO no tendrá permisos para modificar los peers de WireGuard.

Las claves y credenciales se guardan fuera del repositorio, en el entorno protegido de `munio-srv`.

La IA no tiene acceso a la API ni a las credenciales. Solo puede leer incidentes ya registrados para ayudar a explicarlos.

### 6.1. Errores de API

- Ante errores transitorios se permiten hasta tres reintentos.
- No se reintenta ante errores HTTP 400, 401 o 403.
- Los fallos quedan registrados.
- Un fallo de comunicación no debe provocar que se borren entradas del alias.

## 7. Duración y reincidencia

Los bloqueos automáticos siguen este criterio:

- Los dos primeros episodios de bloqueo automático tienen una duración de una hora.
- El tercer episodio de bloqueo automático recibe una duración de 24 horas.
- La reincidencia se calcula a partir de nuevos episodios después de que haya finalizado el bloqueo automático anterior.
- Las alertas que se produzcan durante un bloqueo activo no cuentan como nuevos episodios.
- Los bloqueos manuales no cuentan para la reincidencia.
- Las anulaciones de bloqueos por falsos positivos no cuentan como reincidencia.
- Si cambia la MAC de un dispositivo interno, no se le atribuye automáticamente la reincidencia del dispositivo anterior.

## 8. Límites y modo «solo alertar»

Se establece un máximo de diez bloqueos automáticos por minuto.

Si se alcanza el límite:

1. Se mantienen los diez primeros bloqueos aplicados.
2. El undécimo no se aplica.
3. Se registra el motivo `limite_seguridad`.
4. MUNIO activa el modo «solo alertar».
5. Se informa al administrador.

El modo «solo alertar» impide aplicar nuevos bloqueos automáticos, pero permite seguir detectando y registrando incidentes.

Solo un administrador puede desactivarlo. Tanto su activación como su desactivación quedan registradas en auditoría.

## 9. WireGuard

La regla flotante `MUNIO-BLK-01` incluye el tráfico de WireGuard, por lo que una IP de VPN puede quedar bloqueada como cualquier otra IP no protegida.

El bloqueo de tráfico y la revocación del acceso VPN son operaciones distintas:

- MUNIO bloquea el tráfico mediante el alias de OPNsense.
- El administrador elimina manualmente la clave pública del peer correspondiente.
- El panel informa de que la eliminación del peer está pendiente.
- La API de MUNIO no modifica los peers de WireGuard.

Cada dispositivo dispone de su propia clave y dirección VPN, por lo que se puede revocar individualmente sin afectar al resto.

## 10. Procedimiento de emergencia

Si el servicio MUNIO deja de responder o se detecta un comportamiento inseguro del sistema de bloqueo:

1. El administrador accede a OPNsense desde la red de gestión.
2. Desactiva la regla flotante `MUNIO-BLK-01`.
3. Conserva el contenido del alias `MUNIO_BLOQUEADOS`; no lo vacía automáticamente.
4. Se notifica al administrador.
5. Se registra la incidencia y el motivo de la intervención.
6. Antes de reactivar la regla, se comprueba la coherencia entre PostgreSQL y el alias mediante la reconciliación.

La desactivación de la regla detiene la aplicación de los bloqueos por firewall, pero conserva la información necesaria para recuperar el estado correcto.

## 11. Validaciones técnicas pendientes

Las decisiones de diseño están aprobadas, pero las siguientes cuestiones necesitan pruebas:

| Fase | Validación |
|---|---|
| S1 | Selección de la interfaz WireGuard en la regla flotante de OPNsense 26.7 |
| S1 | Operación de la API sobre el alias y comprobación de permisos mínimos |
| S1 | Versión de Suricata instalada (`suricata -V`) |
| S1 | Denegación de mDNS UDP 5353 y comportamiento del envío de vídeo a la televisión |
| S2–S3 | Umbrales y ventanas temporales de detección |
| S2–S3 | Orden y funcionamiento de `flowbits` |
| S2–S3 | Tratamiento de respuestas HTTP 401 duplicadas |
| S3 | Necesidad de limpiar los estados de `pf` después de aplicar un bloqueo |

Los valores definitivos de los umbrales se documentarán después de las pruebas.

## 12. Decisiones aprobadas y alcance

Este documento recoge las decisiones consolidadas el 23/11/2026 por Alejandro y confirmadas por Germán.

La implementación técnica se realizará de forma progresiva durante los sprints correspondientes. La aprobación del diseño no significa que las operaciones de OPNsense, Suricata o WireGuard estén ya implementadas o validadas.

Las pruebas, resultados y cambios posteriores deberán documentarse para mantener la trazabilidad del diseño.
