# Validación de conectividad del laboratorio

*Sprint 3 — Redes y servicios base · Autor: Germán · 27/11/2026 (adelantada: se hizo durante el Sprint 2)*

Laboratorio completo en el portátil de Germán: OPNsense 26.7 (instantánea S0-limpia, WAN `192.168.100.3` por reserva DHCP), munio-srv (importado del OVA de Alex, Debian 13, MAC `08:00:27:9b:f7:49`, conectado con `lab/conectar-vms.ps1`), Kali y las cuatro Alpine.

| # | Prueba | Desde | Comando | Resultado esperado | Resultado obtenido | Evidencia |
|---|---|---|---|---|---|---|
| C1 | munio-srv llega a OPNsense | munio-srv | `ip -4 addr` y `ping -c 4 10.10.10.1` | IP `10.10.10.10/24`; 4/4 respuestas | IP `10.10.10.10/24`; 4/4, 0 % de pérdida | `evidencias/conect-01-munio-srv-ping-opnsense.png` |
| C2 | SSH del PC de administración a munio-srv | PC `10.10.10.2` | `ssh munio@10.10.10.10` | Sesión abierta | Sesión abierta (`munio@munio-srv`) | `evidencias/conect-02-ssh-pc-a-munio-srv.png` |
| C3 | Confianza no llega a munio-srv | alpine-confianza | `ip -4 addr` y `ping -c 4 10.10.10.10` | Sin acceso | Sin IP y `Network unreachable` | `evidencias/conect-03-confianza-sin-acceso-munio-srv.png` |

**Alcance de C3.** Hoy no hay acceso porque la zona de confianza aún no está configurada en OPNsense: alpine-confianza no recibe IP (`udhcpc failed to get a DHCP lease`). Todavía no lo bloquea una regla. Con las zonas y las reglas ya configuradas, esta prueba se repetirá como P14 de la matriz (`curl -k --max-time 5 https://10.10.10.10` desde alpine-confianza: falla por tiempo y aparece `CON-99` en el registro).

**Pruebas P01–P23.** Dependen de que las zonas, el DHCP y las reglas de la matriz estén configurados en OPNsense. Son trabajo de este mismo sprint y se hacen con las mismas máquinas.
