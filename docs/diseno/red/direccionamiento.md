# Plan de direccionamiento — Munio AAI

**Responsable:** Germán · **Tarea:** T03 · **Sprint 2** · Versión 3.3 (27/11/2026: cámaras pasa a /24, WAN de OPNsense fijada y verificada)

## 1. Tabla de zonas

| Zona (nombre JSON) | VLAN | Red | Máscara | Puerta de enlace | DNS | Broadcast | DHCP dinámico | Tarjeta OPNsense |
|---|---|---|---|---|---|---|---|---|
| WAN («Internet») | — | 192.168.100.0/24 | 255.255.255.0 | Router NAT de VirtualBox | — | — | Lo da VirtualBox | `em0` |
| Gestión (`gestion`) | 10 | 10.10.10.0/24 | 255.255.255.0 | 10.10.10.1 | 10.10.10.1 | 10.10.10.255 | .100 – .199 | `em1` |
| Confianza (`confianza`) | 20 | 10.10.20.0/24 | 255.255.255.0 | 10.10.20.1 | 10.10.20.1 | 10.10.20.255 | .100 – .199 | `em2` |
| IoT (`iot`) | 30 | 10.10.30.0/24 | 255.255.255.0 | 10.10.30.1 | 10.10.30.1 | 10.10.30.255 | .100 – .199 | `em3` |
| Cámaras (`camaras`) | 40 | 10.10.40.0/24 | 255.255.255.0 | 10.10.40.1 | **Sin DNS** (solo NTP a 10.10.40.1) | 10.10.40.255 | .100 – .199 (solo para dar de alta cámaras nuevas) | `em4` |
| Invitados (`invitados`) | 50 | 10.10.50.0/24 | 255.255.255.0 | 10.10.50.1 | 10.10.50.1 | 10.10.50.255 | .100 – .199 | `em5` |
| VPN WireGuard | — | 10.10.99.0/24 | 255.255.255.0 | 10.10.99.1 | 10.10.99.1 | — (túnel) | Sin DHCP: IP fija por dispositivo desde .11 | `wg0` |

El tercer octeto coincide con el número de VLAN. Los nombres de zona son los que usa el JSON de incidentes y no cambian.

**Dominio interno:** `home.arpa`, reservado para redes domésticas (RFC 8375), así que nunca chocará con un dominio real de Internet. Ejemplos: `munio-srv.home.arpa`, `opnsense.home.arpa`.

## 2. Por qué estas direcciones

**Rango privado 10.0.0.0/8.** Usamos direcciones privadas (RFC 1918), que no salen a Internet: OPNsense hace NAT hacia la IP de la WAN. Elegimos el rango 10 y no el 192.168.x.x habitual para evitar conflictos con las redes desde las que la familia se conecte por VPN (un hotel, la casa de un amigo), que casi siempre usan 192.168.x.x. Además, todo el diseño cabe en 10.10.0.0/16. Históricamente es el rango privado de clase A, pero hoy se trabaja con CIDR, que es lo que nos permite usar la máscara que queramos.

**Máscaras: /24 en todas las zonas.** Munio debe servir para cualquier tipo de familia, y el número de dispositivos varía mucho de una casa a otra. Por eso todas las zonas usan /24 (253 dispositivos por zona): en una vivienda que no conocemos, una máscara ajustada podría quedarse corta, y cambiarla después obliga a reconfigurar todos los dispositivos. Es una plantilla estándar, igual para una casa con dos cámaras que para una con cuarenta. La seguridad de cada zona no la marca la máscara, sino sus reglas. En un primer planteamiento cámaras era /27 (la red más pequeña para unas 12 cámaras); se revisó el 26/11/2026 y pasa a /24, porque lo que protege la zona son las reservas por MAC, el inventario de cámaras (IP + MAC), el bloqueo automático de cualquier aparato no registrado y la falta de Internet y DNS, y todo eso funciona igual con /24.

**WAN 192.168.100.0/24.** La WAN no forma parte de la casa: es la red que une OPNsense con su propia puerta de enlace hacia Internet. En una vivienda real la pondría la operadora; en el laboratorio es la red NAT `munio-wan` de VirtualBox, cuyo router hace de puerta de enlace de OPNsense. Hay dos puertas de enlace en cadena: los dispositivos salen por OPNsense (la .1 de su zona) y OPNsense sale por el router de la WAN. Que tenga un rango distinto ayuda a ver en los registros qué tráfico viene de fuera. Comprobado que no coincide con la red del instituto (192.168.0.0/22) ni con las redes de VMware del PC.

## 3. Convención dentro de cada red

**Todas las zonas (/24):**

| Rango | Uso |
|---|---|
| `.1` | OPNsense (puerta de enlace y DNS) |
| `.2 – .89` | IP fijas y reservas por MAC (el equipo principal de cada zona en `.10`) |
| `.90 – .99` | Equipos que solo existen para las pruebas del laboratorio. En una vivienda real este rango queda vacío |
| `.100 – .199` | DHCP dinámico (100 direcciones, el doble del máximo previsto por zona) |
| `.200 – .254` | Libre, margen para crecer |

**Cámaras:** sigue la misma convención, con dos diferencias. Las cámaras registradas tienen siempre reserva por MAC en `.2 – .89` (alpine-cam en `.10`, las cámaras nuevas en `.11`, `.12`…), y el DHCP dinámico (`.100 – .199`) solo sirve para que una cámara nueva reciba IP la primera vez, se vea su MAC y se le haga la reserva. Cualquier aparato que no esté registrado y aparezca en cámaras se bloquea automáticamente desde el primer evento.

## 4. IP fijas y equipos de prueba

Un equipo lleva IP fija cuando otros tienen que saber siempre dónde está o cuando una regla del firewall lo nombra. El equipo principal de cada zona acaba en `.10`, para que se reconozca solo con ver la IP.

| Equipo | IP | Por qué es fija | MAC |
|---|---|---|---|
| OPNsense | `.1` de cada zona interna y VPN | Es la puerta de enlace y el DNS de las zonas correspondientes | — |
| OPNsense — WAN (`em0`) | `192.168.100.3/24` (reserva DHCP por MAC) | Reserva en el DHCP de VirtualBox `munio-wan` para la MAC `08:00:27:7d:3a:92`. Se mantiene DHCP para que OPNsense reciba también el DNS. Verificado el 27/11/2026 con `VBoxManage list dhcpservers`, consola de OPNsense (`WAN (em0) -> v4/DHCP4: 192.168.100.3/24`) y `arping` desde Kali (4/4 respuestas de esa misma MAC; sin conflicto detectado) | `08:00:27:7d:3a:92` |
| Windows del laboratorio | 10.10.10.2 | Equipo de administración | — |
| munio-srv | 10.10.10.10 | El panel está siempre en la misma dirección y hay reglas que la nombran | `08:00:27:9b:f7:49` |
| alpine-confianza | 10.10.20.90 | Solo en el laboratorio: las pruebas del firewall la usan como destino y así se repiten siempre con el mismo comando. En una casa real, los móviles reciben IP dinámica | `08:00:27:f4:4d:fb` |
| alpine-iot (MQTT) | 10.10.30.10 | Los aparatos de la casa envían sus datos a esta IP | `08:00:27:05:e3:ce` |
| alpine-cam | 10.10.40.10 | La familia y la VPN la buscan para ver el vídeo y el panel tiene que saber dónde está | `08:00:27:ff:f4:5f` |

**Kali — equipo de pruebas:**

Kali es la máquina de pruebas de seguridad y está administrada por Germán. No es un equipo protegido ni forma parte de la lista blanca: sus direcciones pueden recibir bloqueos durante las pruebas. Tiene una IP fija en cada escenario para que las pruebas se repitan siempre igual (mismo motivo que alpine-confianza), siguiendo el rango `.90 – .99` de equipos de prueba.

| Ubicación de Kali | Dirección asignada |
|---|---|
| WAN | `192.168.100.50` |
| Invitados | `10.10.50.90` |
| Confianza | `10.10.20.91` |
| VPN WireGuard | `10.10.99.90` |

Las direcciones corresponden a los distintos escenarios de laboratorio. Kali cambia de red según la prueba que se esté realizando.

**VPN WireGuard:** en WireGuard no hay DHCP; cada dispositivo recibe su IP a mano al crearle su clave. Se asignan a partir de 10.10.99.11 (10.10.99.11, .12, .13…), una por dispositivo, dentro del rango de fijas. Así, en los registros se sabe qué dispositivo se ha conectado desde fuera. En el laboratorio, Kali hace de «familia fuera de casa» con la 10.10.99.90, siguiendo el rango `.90 – .99` de equipos de prueba.

**Cámaras nuevas:** se conectan, reciben una IP dinámica, se mira su MAC en las concesiones de OPNsense y se crea una reserva en el rango fijo (10.10.40.11, .12…). Una cámara no debería quedarse nunca en el rango dinámico: si en cámaras hay una IP de `.100 – .199` que nadie ha añadido, es sospechosa.

**alpine-trunk** (solo para la prueba 802.1Q, red `munio-trunk`, sin reserva): `08:00:27:4a:d9:3d`.

## 5. DNS

El DHCP de cada zona reparte como DNS la `.1` de su zona, que es OPNsense. Si un dispositivo preguntara directamente a otro DNS (por ejemplo, 8.8.8.8), se saltaría el filtro; por eso OPNsense redirige a sí mismo cualquier consulta DNS que intente ir a otro sitio.

**Falsos positivos:** si el filtro bloquea una web legítima, el administrador la añade a la lista de permitidos de OPNsense.

**Cámaras sin DNS:** no lo necesitan, porque no tienen salida a Internet. Si una cámara intenta resolver un nombre, es señal de que está comprometida e intenta contactar con el exterior, y se genera una alerta. Sin DNS también pierde la vía de sacar información escondida en consultas DNS (*DNS tunneling*). Solo pueden pedir la hora a OPNsense (NTP), para que las grabaciones tengan la hora correcta.

## 6. Pendiente

- Kali está en la WAN con `192.168.100.50`, dentro del rango del DHCP de `munio-wan` (`.3–.254`): darle una reserva por MAC, igual que a OPNsense, antes de las pruebas del Sprint 3.
- Quitar a Kali la segunda tarjeta (`eth1`, apagada) antes de las pruebas del Sprint 3.
- Comprobar con `ipconfig` que las redes de casa de los portátiles del laboratorio no usan 10.10.x.x ni 192.168.100.x.
