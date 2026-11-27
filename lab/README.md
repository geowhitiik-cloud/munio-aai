# Laboratorio MUNIO AAI

Scripts de preparación y conexión de redes y máquinas virtuales en VirtualBox. Responsable de los recursos y fichas de VM: Alex. La preparación y validación de conectividad del laboratorio corresponde a Germán.

## Scripts disponibles

- `crear-redes.ps1`: crea las redes de VirtualBox utilizadas por el laboratorio. Germán lo ejecutó en su portátil el 23/11/2026; se corrigió para PowerShell 5.1.
- `conectar-vms.ps1`: conecta cada máquina virtual a su red. Germán lo ejecutó el 23/11/2026 y de nuevo el 27/11/2026, tras importar munio-srv (todas las tarjetas `[OK]`).

No hay que utilizar ni mantener referencias a `conectar-pc.ps1` ni a scripts Bash de red distintos de los dos PowerShell anteriores.

## Estado del laboratorio

Laboratorio completo en el portátil de Germán:

- **OPNsense 26.7** con 7 tarjetas de red. WAN `192.168.100.3` mediante reserva en el DHCP de `munio-wan` para la MAC `08:00:27:7d:3a:92` (fijada el 26/11/2026 y verificada el 27/11/2026 con `arping` desde Kali). Instantánea base: `S0-limpia`.
- **munio-srv** (Debian 13) importado el 27/11/2026 desde el OVA de Alex, con la MAC `08:00:27:9b:f7:49` y en la red de gestión (`10.10.10.10`). Instantánea: `S0-importada`.
- **Kali** y las cuatro **Alpine** (confianza, IoT, cámaras y trunk).

Conectividad validada el 27/11/2026: ver `docs/red/validacion-conectividad.md`.

## Fichas y recursos de las máquinas virtuales

Pendiente a cargo de Alex:

- Medir y documentar los recursos asignados a las máquinas virtuales.
- Añadir las fichas de cada VM con sistema, recursos, interfaces, IP, MAC e instantáneas. En la de OPNsense, anotar la reserva DHCP de la WAN descrita arriba.

No se deben incluir contraseñas, claves privadas, discos de máquinas virtuales ni exportaciones de OPNsense con secretos en el repositorio.
