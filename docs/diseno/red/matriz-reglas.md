# Matriz de reglas entre zonas — Munio AAI

**Responsable:** Germán · **Tarea:** T03 · **Sprint 2** · Versión 4.2 (26/11/2026: cámaras pasa a /24)

Direcciones: ver `direccionamiento.md`.

## 1. Principio

Todo denegado y registrado; solo se abre lo que tiene un motivo. Lo denegado queda en el registro del firewall, y esos registros son los que leen Suricata y el motor de reglas para detectar el «salto entre zonas».

## 2. Matriz

Filas = origen, columnas = destino.

| Origen ↓ / Destino → | Internet | Gestión | Confianza | IoT | Cámaras | Invitados |
|---|---|---|---|---|---|---|
| **Gestión** | Sí | — | Sí | Sí | Sí | Sí |
| **Confianza** | Sí | **No** | — | Solo vídeo a la tele (TCP 8008, 8009, 8443) | Solo vídeo (TCP 554) | No |
| **IoT** | Sí | No | No | — | No | No |
| **Cámaras** | No (solo NTP a OPNsense) | No | No | No | — | No |
| **Invitados** | Sí | No | No | No | No | — |
| **Internet** | — | No | No | No | No | No |
| **VPN** | **No** (túnel dividido) | Solo TCP 443 al panel (10.10.10.10) | **No** | No | Solo vídeo (TCP 554) | No |

## 3. Reglas permitidas y su justificación

| Id | Origen → Destino | Puerto | Justificación | Prueba |
|---|---|---|---|---|
| GES-01 | Gestión → todas | Todos | Es la zona del administrador: solo están munio-srv y el equipo de administración. munio-srv necesita salir a Internet (actualizaciones, hora) y leer el servidor MQTT de IoT. | P01, P02 |
| CON-02 | Confianza → IoT | TCP 8008, 8009, 8443 | Para que la familia pueda enviar vídeo del móvil a la tele o al Chromecast. Solo se abren esos puertos: si se abriera todo, un móvil infectado podría atacar los enchufes, las bombillas y el resto de aparatos de IoT, que son los más débiles. Para que la tele aparezca en el móvil hace falta el complemento `mdns-repeater` entre confianza e IoT. | P03 |
| CON-03 | Confianza → Cámaras | TCP 554 (RTSP) | Para que la familia vea el vídeo de las cámaras desde casa. Solo se abre el puerto del vídeo: la web de configuración de la cámara (donde se cambian la contraseña y el firmware) no es accesible desde confianza. | P04, P13 |
| CON-04 | Confianza → Internet | Todos | Uso normal de los móviles y portátiles de la familia. | P05 |
| IOT-01 | IoT → Internet | Todos | Muchos aparatos dejan de funcionar sin la nube del fabricante. Aunque salgan a Internet, no pueden iniciar nada hacia el resto de la casa. | P06 |
| INV-01 | Invitados → Internet | Todos | Es para lo único que existe la red de invitados. | P07 |
| CAM-01 | Cámaras → OPNsense | UDP 123 (NTP) a 10.10.40.1 | Que las grabaciones tengan la hora correcta. Es lo único que pueden hacer las cámaras. | P08 |
| VPN-01 | VPN → Gestión | TCP 443 a 10.10.10.10 | Para ver los avisos de seguridad y actuar cuando se está fuera de casa, por ejemplo, desbloquear un móvil bloqueado por error. Solo se abre HTTPS hacia munio-srv: desde la VPN no se llega al SSH, a la base de datos ni a la web de OPNsense. | P09 |
| VPN-02 | VPN → Cámaras | TCP 554 (RTSP) | Para que la familia vea las cámaras fuera de casa. Como las cámaras no salen a Internet, la VPN es la única forma de verlas desde fuera, y así no se publican en Internet ni dependen de la nube del fabricante. Igual que en casa, solo el vídeo, sin acceso a la configuración. | P10 |

**Casillas denegadas que conviene justificar:**

- **Cámaras → Internet: no. ¿Por qué las cámaras no salen a Internet?** Porque no lo necesitan: para ver el vídeo desde fuera de casa somos nosotros los que entramos en la red por la VPN (VPN-02); la cámara nunca tiene que salir. Y abrirlo sería peligroso: las cámaras baratas suelen traer contraseñas de fábrica y casi nunca se actualizan, que es justo lo que aprovechó la red de bots Mirai en 2016 para controlar desde Internet cientos de miles de cámaras. Una cámara con salida también podría enviar imágenes de dentro de casa a la nube del fabricante o a un atacante sin que la familia lo sepa. Sin salida, aunque alguien tome el control de una cámara, no puede recibir órdenes de fuera ni sacar nada. Las cámaras solo pueden pedir la hora a OPNsense (NTP), y cualquier otro intento de salir es señal de que la cámara está comprometida y genera una alerta.

- **VPN → Confianza: no.** No hay un uso real que lo necesite (para pasar archivos ya están la nube o el correo). Si se abriera, un móvil robado con la VPN configurada llegaría a los móviles y portátiles de la familia, que es la zona más privada de la casa. Con lo decidido, ese móvil solo vería el panel y el vídeo de las cámaras.
- **VPN → Internet: no (túnel dividido).** Munio protege la casa; la navegación fuera de casa queda fuera del alcance. Por el túnel solo pasa lo que va a la casa (el panel y el vídeo de las cámaras), y el resto va directo a Internet desde donde esté la persona. Así no se ralentiza la navegación ni se gasta la conexión de casa. En la configuración de WireGuard de cada dispositivo, `AllowedIPs` incluye solo `10.10.10.10/32` y `10.10.40.0/24`.

## 4. Reglas comunes a todas las zonas

| Id | Regla | Cómo se hace en OPNsense | Motivo |
|---|---|---|---|
| COM-01 | **DNS siempre a OPNsense** (P11) | En confianza, IoT, invitados y VPN: redirección (*Firewall → NAT → Port Forward*) de todo el tráfico TCP/UDP 53 que no vaya a OPNsense hacia Unbound (`127.0.0.1:53`). | Si un aparato usara otro DNS (por ejemplo, 8.8.8.8), se saltaría el filtro y no estaría protegido. Con la redirección, su consulta acaba igualmente en OPNsense sin que se dé cuenta. |
| COM-02 | **Excepción: cámaras sin DNS** (P12) | En cámaras, el puerto 53 se **bloquea y registra** en vez de redirigirse. | Las cámaras no salen a Internet, así que no necesitan resolver nombres. Si una lo intenta, es sospechosa: la consulta no se responde y queda en el registro para que salte la alerta. |
| WAN-01 | **Desde Internet solo WireGuard** (P09, P23) | En la WAN, una única regla de paso: UDP 51820 hacia la IP de la WAN. | Es lo único que la casa necesita recibir desde fuera. WireGuard no responde a quien no tiene una clave válida, así que en un escaneo ni siquiera aparece. |
| COM-03 | **Denegar por defecto, con registro** (P13–P22) | Última regla de cada interfaz: bloquear todo, con registro activado y nombre propio (`CON-99`, `IOT-99`, `CAM-99`, `INV-99`, `VPN-99`). | Todo lo que no está permitido se bloquea, y cada intento queda en el registro del firewall. Así Suricata y el motor de reglas lo ven, y el panel muestra desde qué zona y por qué regla se bloqueó. |
| MUNIO-BLK-01 | **Bloqueo automático de IP** | Regla flotante aplicada a las interfaces internas y VPN. Excluye gestión. Utiliza el alias `munio_bloqueados`. | Los bloqueos automáticos se aplican también a usuarios VPN. Las IP protegidas son las interfaces de OPNsense (`.1` en cada zona interna y VPN), `10.10.10.10` (munio-srv) y `10.10.10.2` (equipo administrador). La WAN de OPNsense está asignada mediante reserva DHCP en `munio-wan`: `192.168.100.3/24`, MAC `08:00:27:7d:3a:92` (`em0`). Germán verificó la reserva y descartó conflictos el 27/11/2026 mediante `VBoxManage list dhcpservers`, consola de OPNsense y `arping` desde Kali (4/4 respuestas de esa MAC). La VPN y Kali no están protegidas y pueden ser bloqueadas. |

**Excepción de cámaras registradas:** una cámara solo queda excluida del bloqueo automático cuando coinciden su dirección IP y su dirección MAC registradas. La excepción se aplica a cualquier tipo de alerta. Si coincide la IP pero no la MAC, el dispositivo se considera desconocido y puede recibir un bloqueo automático. El administrador conserva la posibilidad de bloquear manualmente una cámara registrada.

**Gestión:** la zona de gestión queda excluida de la regla flotante de bloqueo automático. El motor descarta los eventos cuyo origen pertenece a gestión con el motivo `zona_gestion`.

**Nota para el laboratorio:** la WAN de VirtualBox (`192.168.100.0/24`) es una red privada, y Kali ataca desde ahí. En el laboratorio hay que desmarcar **«Block private networks»** en la interfaz WAN; si no, OPNsense descarta los ataques antes de llegar a nuestras reglas y no se ven en el registro. En una vivienda real se deja marcada.

## 5. Pruebas

Se ejecutan cuando OPNsense esté configurado. Antes de cada bloque de pruebas, instantánea de las VM.

**Cómo leer el resultado de `nc`** (intenta conectarse a un puerto y se rinde a los 3 segundos):

| Resultado | Significa |
|---|---|
| `open` / `succeeded` | El firewall deja pasar y hay un programa escuchando en ese puerto |
| `Connection refused` | El firewall **deja pasar**, pero en ese puerto no hay ningún programa. Para una regla permitida también vale como «funciona» |
| `timed out` | **El firewall lo ha bloqueado**: el paquete nunca llegó |

Para una regla **denegada**, el resultado correcto es siempre `timed out` **y** una línea en el registro del firewall (*Firewall → Log Files → Live View*) con la regla de bloqueo de esa zona.

**Máquinas de prueba:**

| Ubicación de Kali | Dirección |
|---|---|
| WAN | `192.168.100.50` |
| Invitados | `10.10.50.90` |
| Confianza | `10.10.20.91` |
| VPN WireGuard | `10.10.99.90` |

Kali está administrada por Germán y no pertenece a la lista blanca. Se utiliza para probar ataques desde distintas zonas y comprobar que puede recibir bloqueos. Las demás máquinas de prueba son alpine-confianza (`10.10.20.90`), alpine-iot (`10.10.30.10`), alpine-cam (`10.10.40.10`) y munio-srv (`10.10.10.10`).

### Permitidas

| Prueba | Regla | Desde | Comando | Resultado esperado |
|---|---|---|---|---|
| P01 | GES-01 | munio-srv | `nc -zv -w3 10.10.30.10 1883` | Conecta (el servidor MQTT responde) |
| P02 | GES-01 | munio-srv | `curl -sI --max-time 5 https://deb.debian.org` | Responde con cabeceras HTTP |
| P03 | CON-02 | alpine-confianza | `nc -zv -w3 10.10.30.10 8009` | `Connection refused` (pasa el firewall; alpine-iot no es una tele y no tiene nada en el 8009). **No** debe quedarse esperando |
| P04 | CON-03 | alpine-confianza | `nc -zv -w3 10.10.40.10 554` | Conecta o `Connection refused`, nunca `timed out` |
| P05 | CON-04 | alpine-confianza | `wget -q --spider https://example.com && echo OK` | `OK` |
| P06 | IOT-01 | alpine-iot | `wget -q --spider https://example.com && echo OK` | `OK` |
| P07 | INV-01 | Kali en invitados (`10.10.50.90`) | `curl -sI --max-time 5 https://example.com` | Responde con cabeceras HTTP |
| P08 | CAM-01 | alpine-cam | `ntpd -q -n -p 10.10.40.1` | Sincroniza la hora sin error |
| P09 | VPN-01, WAN-01 | Kali en la WAN (`192.168.100.50`) con WireGuard | `wg show` y `curl -k -sI --max-time 5 https://10.10.10.10` | `wg show` muestra *latest handshake*; el panel responde |
| P10 | VPN-02 | Kali con WireGuard (`10.10.99.90`) | `nc -zv -w3 10.10.40.10 554` | Conecta o `Connection refused`, nunca `timed out` |
| P11 | COM-01 | alpine-confianza | `nslookup <dominio de la lista de bloqueo> 8.8.8.8` | La misma respuesta de bloqueo que da OPNsense (`0.0.0.0` o NXDOMAIN): la consulta a Google se ha redirigido a Unbound |

### Denegadas

| Prueba | Par | Desde | Comando | Resultado esperado |
|---|---|---|---|---|
| P12 | Cámaras → DNS (COM-02) | alpine-cam | `nslookup example.com 10.10.40.1` | `timed out`; línea en el registro con COM-02 |
| P13 | Confianza → web de la cámara | alpine-confianza | `nc -zv -w3 10.10.40.10 80` | `timed out`; registro `CON-99`. Solo el vídeo está permitido |
| P14 | Confianza → panel (sin CON-01) | alpine-confianza | `curl -k --max-time 5 https://10.10.10.10` | Falla por tiempo; registro `CON-99` |
| P15 | IoT → confianza | alpine-iot | `nc -zv -w3 10.10.20.90 22` | `timed out`; registro `IOT-99` |
| P16 | IoT → gestión | alpine-iot | `nc -zv -w3 10.10.10.10 443` | `timed out`; registro `IOT-99` |
| P17 | Cámaras → confianza (pregunta de la Review) | alpine-cam | `nc -zv -w3 10.10.20.90 22` | `timed out`; registro `CAM-99`. El portátil nunca recibe nada |
| P18 | Cámaras → gestión | alpine-cam | `nc -zv -w3 10.10.10.10 22` | `timed out`; registro `CAM-99` |
| P19 | Cámaras → Internet | alpine-cam | `nc -zv -w3 1.1.1.1 443` | `timed out`; registro `CAM-99` |
| P20 | Invitados → confianza | Kali en invitados (`10.10.50.90`) | `nc -zv -w3 10.10.20.90 22` | `timed out`; registro `INV-99` |
| P21 | Invitados → gestión | Kali en invitados (`10.10.50.90`) | `nc -zv -w3 10.10.10.10 443` | `timed out`; registro `INV-99` |
| P22 | VPN → confianza | Kali con WireGuard (`10.10.99.90`) | `nc -zv -w3 10.10.20.90 22` | `timed out`; registro `VPN-99` |
| P23 | Internet → casa (WAN-01) | Kali en la WAN (`192.168.100.50`), sin WireGuard | `nmap -Pn -p 22,80,443 <IP WAN de OPNsense>` | Los tres puertos `filtered`; nada responde |

## 6. Quién usa cada zona

- **Familia:** confianza (en casa) y VPN (fuera de casa). Usa Internet, la tele y el vídeo de las cámaras.
- **Administrador:** gestión. Configura OPNsense y las cámaras y revisa las alertas en el panel. En el laboratorio somos nosotros (Windows en `10.10.10.2`); en una casa real sería el técnico que instala Munio o el miembro de la familia que se encarga.
- **Kali:** máquina de pruebas administrada por Germán. Puede conectarse a distintas zonas para simular ataques y comprobar los bloqueos. No está protegida por la lista blanca.
- **Alcance:** el proyecto cubre una vivienda. Un servicio gestionado, con un equipo técnico de Munio que vigile muchas casas a distancia, queda como vía futura: necesitaría acceso remoto a gestión, un panel central y un acuerdo de privacidad con cada familia.

## 7. Cambios tras el feedback

- **Se quita CON-01 (confianza → panel, TCP 443).** El tribunal pide limitar el panel a gestión o a la VPN. Desde confianza ya no se llega a nada de gestión.
- **23/11/2026:** se incorpora la regla flotante `MUNIO-BLK-01`, que incluye la VPN y excluye gestión.
- **23/11/2026:** se concreta la lista de direcciones protegidas, la excepción de cámaras registradas mediante coincidencia de IP y MAC y las direcciones de Kali para las pruebas.
- **23/11/2026:** se confirma que las cámaras registradas no reciben bloqueos automáticos, aunque el administrador puede bloquearlas manualmente.

## 8. Pendiente

- Ejecutar las pruebas de conectividad en el laboratorio y guardar capturas en `docs/pruebas/sprint-3/evidencias/`.
- Validar en OPNsense 26.7 que la regla flotante `MUNIO-BLK-01` incluye correctamente la interfaz WireGuard.
- Comprobar los permisos mínimos necesarios para que MUNIO actualice el alias `munio_bloqueados`.
- Probar el funcionamiento de `mdns-repeater` entre confianza e IoT. No abrir UDP 5353 en el firewall salvo que las pruebas demuestren que es necesario.
- Verificar que el bloqueo de una IP VPN corta su tráfico y que la retirada de la clave pública WireGuard se realiza manualmente por el administrador.
- Confirmar las pruebas de detección RTSP y los umbrales de bloqueo automático.