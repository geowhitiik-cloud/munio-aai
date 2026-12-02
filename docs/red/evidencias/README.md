# Evidencias de red

| Archivo | Prueba | Fecha | Qué muestra |
|---|---|---|---|
| `8021q-01-ping-vlan20-y-captura.png` | 802.1Q | 25/11/2026 | Ping a la VLAN 20 (4/4) y a la VLAN 50 (0/4) desde alpine-trunk, y captura `tcpdump -e` con las tramas `ethertype 802.1Q … vlan 20` |
| `8021q-02-captura-vlan50.png` | 802.1Q | 25/11/2026 | Petición ICMP con `vlan 50` que llega a OPNsense sin respuesta |
| `8021q-03-registro-firewall.png` | 802.1Q | 25/11/2026 | *Live View* de OPNsense: bloqueos ICMP en `PRUEBA50` (denegación por defecto) y DHCP sin etiqueta bloqueado en `em6` |
| `conect-01-munio-srv-ping-opnsense.png` | Conectividad C1 | 27/11/2026 | munio-srv con `10.10.10.10/24` y ping a OPNsense (`10.10.10.1`): 4/4 |
| `conect-02-ssh-pc-a-munio-srv.png` | Conectividad C2 | 27/11/2026 | SSH desde el PC de administración (`10.10.10.2`) a munio-srv: sesión abierta como `munio@munio-srv` |
| `conect-03-confianza-sin-acceso-munio-srv.png` | Conectividad C3 | 27/11/2026 | alpine-confianza sin IP (no hay DHCP en confianza todavía) y ping a munio-srv: `Network unreachable` |
| `wan-arping-2026-11-27.png` | WAN de OPNsense | 27/11/2026 | Desde Kali (`eth0`, `192.168.100.50/24`): `arping -c 4 -I eth0 192.168.100.3` → 4/4 respuestas, todas de `08:00:27:7d:3a:92` (em0 de OPNsense), 0 % sin respuesta y 0 extra: nadie más usa la `.3` |
| `zonas-01-interfaces-overview.png` | Zonas Z1 | 30/11/2026 | *Interfaces → Overview*: CONFIANZA (`em2`, `10.10.20.1/24`), IOT (`em3`, `.30.1`), CAMARAS (`em4`, `.40.1`) e INVITADOS (`em5`, `.50.1`) activas; WAN `192.168.100.3`, LAN `10.10.10.1`, `em6` sin asignar |
| `zonas-02-config-confianza.png` | Zonas Z1 | 30/11/2026 | Configuración de OPT1 (CONFIANZA): habilitada, *Static IPv4*, IPv6 *None*, sin bloqueo de redes privadas ni bogon |
| `zonas-03-ping-pc-a-puertas.png` | Zonas Z2 | 30/11/2026 | Ruta `10.10.0.0/16` por `10.10.10.1` añadida en el PC y ping desde `10.10.10.2` a las cuatro puertas de enlace: 2/2 en cada una |
| `zonas-04-denegacion-por-defecto.png` | Zonas Z10 | 30/11/2026 | *Live View*: ping (ICMP) y DNS (UDP 53) desde alpine-confianza (`10.10.20.90`) a `10.10.20.1` bloqueados por «Default deny», porque la zona aún no tiene reglas |
| `dhcp-01-rangos.png` | DHCP Z3 | 30/11/2026 | Dnsmasq, *DHCP ranges*: `.100–.199` en LAN, CONFIANZA, IOT, CAMARAS (solo altas) e INVITADOS |
| `dhcp-02-reservas.png` | DHCP Z4 | 30/11/2026 | Dnsmasq, *Hosts*: reservas de alpine-confianza (`10.10.20.90`), alpine-iot (`10.10.30.10`) y alpine-cam (`10.10.40.10`) con sus MAC |
| `dhcp-03-alpine-confianza.png` | DHCP Z5 | 30/11/2026 | alpine-confianza con `inet dhcp`: recibe `10.10.20.90`, DNS `10.10.20.1` y dominio `home.arpa`; el ping a la puerta falla por la denegación por defecto |
| `dhcp-04-alpine-iot.png` | DHCP Z6 | 30/11/2026 | alpine-iot por DHCP: `10.10.30.10`, DNS `10.10.30.1`; Mosquitto arrancado |
| `dhcp-05-alpine-cam-antes.png` | DHCP Z7 | 30/11/2026 | alpine-cam por DHCP: `10.10.40.10`, pero recibe DNS `10.10.40.1` (se corrige en Z8) |
| `dhcp-06-opciones-camaras.png` | DHCP Z8 | 02/12/2026 | Dnsmasq, *DHCP options* de CAMARAS: `dns-server [6]` vacío (sin DNS) y `ntp-server [42]` = `10.10.40.1` |
| `dhcp-07-alpine-cam-sin-dns.png` | DHCP Z9 | 02/12/2026 | alpine-cam tras renovar la concesión: sigue con `10.10.40.10` y ya no tiene `/etc/resolv.conf` (sin DNS) |
| `kali-01-reserva-dhcp.txt` | Kali K1 | 02/12/2026 | `VBoxManage list dhcpservers`: en `munio-wan`, reserva `192.168.100.50` para Kali (`08:00:27:b9:94:24`) junto a la `.3` de OPNsense |
| `kali-02-ip-wan.png` | Kali K2 | 02/12/2026 | `ip -br addr` en Kali: solo `eth0` (sin `eth1`) con `192.168.100.50/24` |
