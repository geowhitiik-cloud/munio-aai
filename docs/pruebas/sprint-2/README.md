# Pruebas del Sprint 2 — Diseño del laboratorio

Sprint del 16/11 al 04/12/2026, según el cronograma del centro. Es un sprint de diseño: las dos pruebas de esta carpeta son las que pide el cronograma (comprobar los recursos del portátil y la viabilidad de 802.1Q).

| Prueba | Fecha | Resultado | Detalle | Evidencias |
|---|---|---|---|---|
| 802.1Q en VirtualBox | 25/11/2026 | VLAN 20 (con regla): 4/4. VLAN 50 (sin regla): 0/4. `tcpdump -e` muestra las tramas `802.1Q … vlan 20` | [`../../diseno/red/memoria-real-simulado.md`](../../diseno/red/memoria-real-simulado.md) | `8021q-01` a `8021q-03` |
| Recursos con las 7 máquinas arrancadas | 27/11/2026 | 15,7 GB de RAM libres de 31,3 y CPU media del 19,6 %: cumple (≥ 4 GB y < 80 %) | [`../../../lab/README.md`](../../../lab/README.md) | `recursos-2026-11-27-*.png` |

La WAN fija de OPNsense y la conectividad C1–C3 (27/11/2026) son trabajo del Sprint 3 que se adelantó: están en [`../sprint-3/`](../sprint-3/README.md).

## Evidencias

| Archivo | Qué muestra |
|---|---|
| `8021q-01-ping-vlan20-y-captura.png` | Ping a la VLAN 20 (4/4) y a la VLAN 50 (0/4) desde alpine-trunk, y captura `tcpdump -e` con las tramas `ethertype 802.1Q … vlan 20` |
| `8021q-02-captura-vlan50.png` | Petición ICMP con `vlan 50` que llega a OPNsense sin respuesta |
| `8021q-03-registro-firewall.png` | *Live View* de OPNsense: bloqueos ICMP en `PRUEBA50` (denegación por defecto) y DHCP sin etiqueta bloqueado en `em6` |
| `recursos-2026-11-27-administrador-tareas.png` | Administrador de tareas con las 7 máquinas arrancadas |
| `recursos-2026-11-27-medicion-powershell.png` | Medición de RAM y CPU con PowerShell (`Get-Counter`, 12 muestras) |
