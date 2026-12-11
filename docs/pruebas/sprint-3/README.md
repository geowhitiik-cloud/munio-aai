# Pruebas del Sprint 3 — Redes y servicios base

Sprint del 07/12 al 18/12/2026, según el cronograma del centro. Las pruebas marcadas como **adelantada** se hicieron antes de empezar el sprint, durante el Sprint 2. Cuentan aquí porque son trabajo de este sprint, y llevan su fecha real. Esta tabla se amplía con cada tarea.

| Prueba | Fecha | Resultado | Detalle | Evidencias |
|---|---|---|---|---|
| WAN de OPNsense fija en `192.168.100.3` (adelantada) | 27/11/2026 | `arping` desde Kali: 4/4 respuestas, todas de `08:00:27:7d:3a:92` (em0): nadie más usa la `.3` | [`../../../lab/README.md`](../../../lab/README.md) | `wan-arping-2026-11-27.png` |
| Conectividad C1–C3 (adelantada) | 27/11/2026 | C1 munio-srv → OPNsense 4/4; C2 SSH del PC a munio-srv; C3 confianza no llega (la zona aún no estaba configurada; se repite como P14) | [`validacion-conectividad.md`](validacion-conectividad.md) | `conect-01` a `conect-03` |
| Zonas, DHCP y reservas, Z1–Z10 (adelantada) | 30/11 y 02/12/2026 | Las 4 zonas nuevas activas con su `.1/24`; DHCP `.100–.199`; reservas de las Alpine; cámaras sin DNS y con NTP en `10.10.40.1`; denegación por defecto registrada | [`zonas-dhcp.md`](zonas-dhcp.md) | `zonas-01` a `zonas-04`, `dhcp-01` a `dhcp-07` |
| Kali en la WAN, K1–K2 (adelantada) | 02/12/2026 | Reserva `192.168.100.50` para su MAC y una sola tarjeta (`eth0`) | [`zonas-dhcp.md`](zonas-dhcp.md), apartado 5 | `kali-01`, `kali-02` |
| Nginx local | 11/12/2026 | Configuración válida; HTTP 301 a HTTPS; HTTPS 200; cabeceras de seguridad presentes y página provisional servida | [servicios.md](servicios.md), apartado 1 | `nginx-01-validacion.png`, `nginx-02-redireccion-http.png`, `nginx-03-https-cabeceras.png`, `nginx-04-panel-provisional.png` |
| Colector syslog local | 11/12/2026 | Recepción TCP 514 comprobada; escritura en fichero; rotación probada y recepción posterior correcta | [servicios.md](servicios.md), apartado 2 | `syslog-01-recepcion-tcp.png`, `syslog-02-rotacion.png`, `syslog-03-recepcion-tras-rotacion.png` |

## Evidencias

| Archivo | Qué muestra |
|---|---|
| `wan-arping-2026-11-27.png` | Desde Kali (`eth0`, `192.168.100.50/24`): `arping -c 4 -I eth0 192.168.100.3` → 4/4 respuestas de `08:00:27:7d:3a:92`, 0 extra |
| `conect-01-munio-srv-ping-opnsense.png` | munio-srv con `10.10.10.10/24` y ping a OPNsense (`10.10.10.1`): 4/4 |
| `conect-02-ssh-pc-a-munio-srv.png` | SSH desde el PC de administración (`10.10.10.2`) a munio-srv: sesión abierta como `munio@munio-srv` |
| `conect-03-confianza-sin-acceso-munio-srv.png` | alpine-confianza sin IP (sin DHCP en confianza todavía) y ping a munio-srv: `Network unreachable` |
| `zonas-01-interfaces-overview.png` | *Interfaces → Overview*: CONFIANZA (`em2`, `10.10.20.1/24`), IOT (`em3`, `.30.1`), CAMARAS (`em4`, `.40.1`) e INVITADOS (`em5`, `.50.1`) activas; WAN `192.168.100.3`, LAN `10.10.10.1`, `em6` sin asignar |
| `zonas-02-config-confianza.png` | Configuración de OPT1 (CONFIANZA): habilitada, *Static IPv4*, IPv6 *None*, sin bloqueo de redes privadas ni bogon |
| `zonas-03-ping-pc-a-puertas.png` | Ruta `10.10.0.0/16` por `10.10.10.1` en el PC y ping desde `10.10.10.2` a las cuatro puertas de enlace: 2/2 en cada una |
| `zonas-04-denegacion-por-defecto.png` | *Live View*: ping y DNS desde alpine-confianza (`10.10.20.90`) a `10.10.20.1` bloqueados por «Default deny» (la zona aún no tiene reglas) |
| `dhcp-01-rangos.png` | Dnsmasq, *DHCP ranges*: `.100–.199` en LAN, CONFIANZA, IOT, CAMARAS (solo altas) e INVITADOS |
| `dhcp-02-reservas.png` | Dnsmasq, *Hosts*: reservas de alpine-confianza (`10.10.20.90`), alpine-iot (`10.10.30.10`) y alpine-cam (`10.10.40.10`) con sus MAC |
| `dhcp-03-alpine-confianza.png` | alpine-confianza por DHCP: `10.10.20.90`, DNS `10.10.20.1`, dominio `home.arpa` |
| `dhcp-04-alpine-iot.png` | alpine-iot por DHCP: `10.10.30.10`, DNS `10.10.30.1`; Mosquitto arrancado |
| `dhcp-05-alpine-cam-antes.png` | alpine-cam por DHCP: `10.10.40.10`, pero recibía DNS `10.10.40.1` (se corrige en Z8) |
| `dhcp-06-opciones-camaras.png` | *DHCP options* de CAMARAS: `dns-server [6]` vacío y `ntp-server [42]` = `10.10.40.1` |
| `dhcp-07-alpine-cam-sin-dns.png` | alpine-cam tras renovar: `10.10.40.10` y sin `/etc/resolv.conf` (sin DNS) |
| `kali-01-reserva-dhcp.txt` | `VBoxManage list dhcpservers`: en `munio-wan`, reservas `.3` (OPNsense) y `.50` (Kali, `08:00:27:b9:94:24`) |
| `kali-02-ip-wan.png` | `ip -br addr` en Kali: solo `eth0`, con `192.168.100.50/24` |

Las capturas de las tareas que faltan (reglas y pruebas P01–P23, bastionado de munio-srv, Nginx y syslog) van a esta misma carpeta `evidencias/`, con el prefijo de su tema (`reglas-`, `srv-`, `nginx-`, `syslog-`). Las de las reglas de confianza que se probaron el 03/12/2026 (`reglas-01` a `reglas-05`) las tiene Germán y van aquí.
