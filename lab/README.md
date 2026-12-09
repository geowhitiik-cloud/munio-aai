# Laboratorio MUNIO AAI

Scripts de preparación y conexión de redes y máquinas virtuales en VirtualBox. Responsable de los recursos y fichas de VM: Alex. La preparación y validación de conectividad del laboratorio corresponde a Germán. Los datos de esta página se midieron el 27/11/2026 en el portátil de Germán, que es donde está el laboratorio completo.

## Scripts disponibles

- `crear-redes.ps1`: crea las redes de VirtualBox utilizadas por el laboratorio. Germán lo ejecutó en su portátil el 23/11/2026; se corrigió para PowerShell 5.1.
- `conectar-vms.ps1`: conecta cada máquina virtual a su red. Germán lo ejecutó el 23/11/2026 y de nuevo el 27/11/2026, tras importar munio-srv (todas las tarjetas `[OK]`).

No hay que utilizar ni mantener referencias a `conectar-pc.ps1` ni a scripts Bash de red distintos de los dos PowerShell anteriores.

## Estado del laboratorio

Laboratorio completo en el portátil de Germán. Desplegarlo es trabajo del Sprint 3 (07/12–18/12/2026) según el cronograma del centro; se adelantó entre el 23/11 y el 03/12/2026, durante el Sprint 2.

- **OPNsense 26.7** con 7 tarjetas de red. WAN `192.168.100.3` mediante reserva en el DHCP de `munio-wan` para la MAC `08:00:27:7d:3a:92` (fijada el 26/11/2026 y verificada el 27/11/2026 con `arping` desde Kali). Instantánea base: `S0-limpia`.
- **munio-srv** (Debian 13) importado el 27/11/2026 desde el OVA de Alex, con la MAC `08:00:27:9b:f7:49` y en la red de gestión (`10.10.10.10`). Instantánea: `S0-importada`.
- **Kali** y las cuatro **Alpine** (confianza, IoT, cámaras y trunk).

Conectividad validada el 27/11/2026: ver `docs/pruebas/sprint-3/validacion-conectividad.md`.

## Recursos (Anexo B)

**Anfitrión**

| Dato | Valor |
|---|---|
| VirtualBox | 7.2.6 r172322 |
| CPU | AMD Ryzen AI 7 350 (8 núcleos, 16 hilos, virtualización activada) |
| RAM total | 31,3 GB |
| Disco libre (C:) | 621,2 GB (SSD NVMe) |

**Asignado a las máquinas**

| Máquina | vCPU | RAM | Disco (capacidad máxima, dinámico) |
|---|---|---|---|
| OPNsense | 2 | 3194 MB | 20 GB |
| munio-srv | 2 | 4048 MB | 40 GB |
| Kali | 2 | 2048 MB | 30 GB |
| alpine-confianza | 1 | 512 MB | 4 GB |
| alpine-iot | 1 | 512 MB | 4 GB |
| alpine-cam | 1 | 512 MB | 4 GB |
| alpine-trunk | 1 | 512 MB | 4 GB |
| **Total** | **10** (de 16 hilos) | **11 338 MB ≈ 11,1 GB** | **106 GB** |

**Medición con las 7 máquinas arrancadas** (27/11/2026, tras 2 minutos encendidas)

| Medida | Valor | Criterio acordado | ¿Cumple? |
|---|---|---|---|
| RAM libre del anfitrión | 15,7 GB (15,5 de 31,3 GB en uso, 50 %) | ≥ 4 GB libres | Sí |
| CPU media durante 1 minuto | 19,6 % (12 muestras cada 5 s con `Get-Counter`) | < 80 % | Sí |

La RAM asignada (≈ 11,1 GB) coincide con la estimación de la solicitud (≈ 11 GB sin IA). Con la IA local (≈ 15 GB estimados) seguiría habiendo margen sobre el criterio de 4 GB libres. La estimación de la solicitud se hizo con otro equipo (Core Ultra 7 155H, 32 GB); la medición es la del portátil donde corre el laboratorio.

Capturas: `docs/pruebas/sprint-2/evidencias/recursos-2026-11-27-administrador-tareas.png` y `docs/pruebas/sprint-2/evidencias/recursos-2026-11-27-medicion-powershell.png`.

## Fichas de las máquinas virtuales

Las IP de las Alpine en confianza, IoT y cámaras son las previstas en `docs/diseno/red/direccionamiento.md`. Desde el 30/11/2026 (Sprint 3) las reciben por DHCP con reserva por MAC: ver `docs/pruebas/sprint-3/zonas-dhcp.md`.

**OPNsense**

| Dato | Valor |
|---|---|
| Sistema | OPNsense 26.7 (FreeBSD). En VirtualBox el tipo figura como «Debian (64-bit)»: es solo la etiqueta y no afecta |
| Recursos | 2 vCPU · 3194 MB · disco de 20 GB |
| Tarjetas | `em0` WAN → `munio-wan` (`08:00:27:7d:3a:92`, `192.168.100.3` por reserva DHCP) · `em1` gestión → host-only #2 (`08:00:27:d7:d0:87`, `10.10.10.1/24`) · `em2` confianza → `munio-confianza` (`08:00:27:a9:fd:0d`) · `em3` IoT → `munio-iot` (`08:00:27:df:6d:68`) · `em4` cámaras → `munio-camaras` (`08:00:27:86:e9:11`) · `em5` invitados → `munio-invitados` (`08:00:27:8b:30:f5`) · `em6` trunk → `munio-trunk` (`08:00:27:2d:8d:e8`, solo prueba 802.1Q) |
| Instantáneas | S0-importada → S0-limpia (base del Sprint 3) → S0-8021q |

**munio-srv**

| Dato | Valor |
|---|---|
| Sistema | Debian 13 |
| Recursos | 2 vCPU · 4048 MB · disco de 40 GB |
| Tarjetas | `enp0s3` → host-only #2 (`08:00:27:9b:f7:49`, `10.10.10.10/24`) |
| Instantáneas | S0-importada |

**Kali**

| Dato | Valor |
|---|---|
| Sistema | Kali Linux (usuario `munio`; nmap, hydra y wireguard-tools) |
| Recursos | 2 vCPU · 2048 MB · disco de 30 GB |
| Tarjetas | `eth0` → `munio-wan` (`08:00:27:b9:94:24`, `192.168.100.50/24`) · la segunda tarjeta (`eth1`, en `munio-confianza`) se quitó el 02/12/2026: ver `docs/pruebas/sprint-3/zonas-dhcp.md`, apartado 5 |
| Instantáneas | S0-importada → S0-importada SSH enabled → S0-kali-lista |

**alpine-confianza**

| Dato | Valor |
|---|---|
| Sistema | Alpine Linux 3.24.4 |
| Recursos | 1 vCPU · 512 MB · disco de 4 GB |
| Tarjetas | `eth0` → `munio-confianza` (`08:00:27:f4:4d:fb`, prevista `10.10.20.90`) |
| Instantáneas | S0-base |

**alpine-iot**

| Dato | Valor |
|---|---|
| Sistema | Alpine Linux 3.24.4 (Mosquitto en el puerto 1883, anónimo solo en el laboratorio) |
| Recursos | 1 vCPU · 512 MB · disco de 4 GB |
| Tarjetas | `eth0` → `munio-iot` (`08:00:27:05:e3:ce`, prevista `10.10.30.10`) |
| Instantáneas | SO-base → S0-mqtt |

**alpine-cam**

| Dato | Valor |
|---|---|
| Sistema | Alpine Linux 3.24.4 |
| Recursos | 1 vCPU · 512 MB · disco de 4 GB |
| Tarjetas | `eth0` → `munio-camaras` (`08:00:27:ff:f4:5f`, prevista `10.10.40.10`) |
| Instantáneas | S0-base |

**alpine-trunk**

| Dato | Valor |
|---|---|
| Sistema | Alpine Linux 3.24.4 (iproute2 y tcpdump) |
| Recursos | 1 vCPU · 512 MB · disco de 4 GB |
| Tarjetas | `eth0` → `munio-trunk` (`08:00:27:4a:d9:3d`). Durante la prueba 802.1Q: `eth0.20` `172.16.20.10/24` y `eth0.50` `172.16.50.10/24` |
| Instantáneas | S0-trunk → S0-8021q |

No se deben incluir contraseñas, claves privadas, discos de máquinas virtuales ni exportaciones de OPNsense con secretos en el repositorio.
