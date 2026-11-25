# Evidencias de red

| Archivo | Prueba | Fecha | Qué muestra |
|---|---|---|---|
| `8021q-01-ping-vlan20-y-captura.png` | 802.1Q | 25/11/2026 | Ping a la VLAN 20 (4/4) y a la VLAN 50 (0/4) desde alpine-trunk, y captura `tcpdump -e` con las tramas `ethertype 802.1Q … vlan 20` |
| `8021q-02-captura-vlan50.png` | 802.1Q | 25/11/2026 | Petición ICMP con `vlan 50` que llega a OPNsense sin respuesta |
| `8021q-03-registro-firewall.png` | 802.1Q | 25/11/2026 | *Live View* de OPNsense: bloqueos ICMP en `PRUEBA50` (denegación por defecto) y DHCP sin etiqueta bloqueado en `em6` |
