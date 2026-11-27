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
