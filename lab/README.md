# Laboratorio MUNIO AAI

Scripts de preparación y conexión de redes y máquinas virtuales en VirtualBox. Responsable de los recursos y fichas de VM: Alex. La preparación y validación de conectividad del laboratorio corresponde a Germán.

## Scripts disponibles

- `crear-redes.ps1`: crea las redes internas de VirtualBox utilizadas por el laboratorio. Germán ya lo ejecutó en su portátil el 23/11/2026; se corrigió para PowerShell 5.1.
- `conectar-vms.ps1`: configura la conexión de las máquinas virtuales a las redes del laboratorio. Su ejecución y la documentación de conectividad quedan pendientes a cargo de Germán.

No hay que utilizar ni mantener referencias a `conectar-pc.ps1` ni a scripts Bash de red distintos de los dos PowerShell anteriores.

## Estado del laboratorio

Germán montó el laboratorio en su portátil el 23/11/2026 con OPNsense (7 tarjetas de red), Kali y cuatro máquinas Alpine.

Queda pendiente importar la máquina `munio-srv`, que debe facilitar Alex, y validar la conectividad del conjunto.

## Fichas y recursos de las máquinas virtuales

Pendiente a cargo de Alex:

- Medir y documentar los recursos asignados a las máquinas virtuales.
- Añadir las fichas de cada VM con sistema, recursos, interfaces e IP.
- Confirmar y fijar la dirección WAN de OPNsense (`192.168.100.3`) y comprobar que no colisiona con el DHCP de `munio-wan`.

Pendiente a cargo de Germán:

- Importar `munio-srv` cuando Alex la facilite.
- Ejecutar `conectar-vms.ps1`.
- Validar y documentar la conectividad del conjunto.

No se deben incluir contraseñas, claves privadas, discos de máquinas virtuales ni exportaciones de OPNsense con secretos en el repositorio.
