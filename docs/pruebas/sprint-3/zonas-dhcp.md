# Zonas, DHCP y reservas en OPNsense — Sprint 3

**Responsable:** Germán · **Fechas:** 30/11/2026 y 02/12/2026 · **Laboratorio:** portátil de Germán (VirtualBox) · **Punto de partida:** instantánea `S0-limpia`

Las cinco zonas de `docs/diseno/red/direccionamiento.md` ya funcionan en OPNsense: cada una tiene su interfaz con la `.1/24`, DHCP en `.100–.199` y reservas por MAC para los equipos fijos. Las zonas aún no tienen reglas de firewall, así que todo lo que no es DHCP se bloquea por la denegación por defecto (las reglas de la matriz son la siguiente tarea).

## 1. Interfaces

| Interfaz OPNsense | Tarjeta | Descripción | IPv4 | IPv6 |
|---|---|---|---|---|
| LAN | `em1` | LAN (gestión) | `10.10.10.1/24` (ya estaba) | — |
| OPT1 | `em2` | CONFIANZA | `10.10.20.1/24` | None |
| OPT2 | `em3` | IOT | `10.10.30.1/24` | None |
| OPT3 | `em4` | CAMARAS | `10.10.40.1/24` | None |
| OPT4 | `em5` | INVITADOS | `10.10.50.1/24` | None |

Todas en *Static IPv4*: OPNsense es la puerta de enlace de cada zona y su dirección no puede cambiar. «Block private networks» y «Block bogon networks» sin marcar (son redes internas). La WAN (`em0`) sigue en DHCP con la reserva `192.168.100.3` y `em6` queda sin asignar (solo se usa en la prueba 802.1Q).

## 2. DHCP

Servicio: **Dnsmasq DNS & DHCP**, el que OPNsense trae por defecto. Escucha DNS en el puerto `53053`, así que no choca con Unbound, que sigue siendo el DNS de la red en el `53`; Unbound le pregunta a Dnsmasq solo por los nombres de los equipos del DHCP. Dominio: `home.arpa`. Con «DHCP register firewall rules», OPNsense abre solo el DHCP en cada zona. La WAN no da DHCP.

| Zona | Rango dinámico |
|---|---|
| Gestión (LAN) | `10.10.10.100 – 10.10.10.199` (ya estaba) |
| Confianza | `10.10.20.100 – 10.10.20.199` |
| IoT | `10.10.30.100 – 10.10.30.199` |
| Cámaras | `10.10.40.100 – 10.10.40.199` (solo para dar de alta cámaras nuevas) |
| Invitados | `10.10.50.100 – 10.10.50.199` |

**Reservas por MAC** (pestaña *Hosts*):

| Equipo | IP | MAC |
|---|---|---|
| alpine-confianza | `10.10.20.90` | `08:00:27:f4:4d:fb` |
| alpine-iot | `10.10.30.10` | `08:00:27:05:e3:ce` |
| alpine-cam | `10.10.40.10` | `08:00:27:ff:f4:5f` |

munio-srv no lleva reserva: tiene `10.10.10.10` configurada en su propio Debian. Kali está en la WAN (apartado 5).

**Opciones DHCP de cámaras** (pestaña *DHCP options*):

| Opción | Valor | Motivo |
|---|---|---|
| `dns-server [6]` | vacío | Las cámaras no reciben DNS: no tienen Internet y así pierden la vía de sacar datos por consultas DNS. Es la primera capa; la segunda es la regla COM-02 del firewall. |
| `ntp-server [42]` | `10.10.40.1` | Solo pueden pedir la hora a OPNsense, para que grabaciones y registros tengan la hora correcta. |

## 3. Comprobaciones

| # | Comprobación | Esperado | Obtenido | Evidencia |
|---|---|---|---|---|
| Z1 | Interfaces en *Interfaces → Overview* | Las 4 zonas *up* con su `.1/24` | OK | `evidencias/zonas-01-interfaces-overview.png`, `evidencias/zonas-02-config-confianza.png` |
| Z2 | Ping desde el PC de administración (`10.10.10.2`) a las 4 puertas de enlace | Responden | 4/4, 0 % de pérdidas | `evidencias/zonas-03-ping-pc-a-puertas.png` |
| Z3 | Rangos DHCP | `.100–.199` en las 5 zonas | OK | `evidencias/dhcp-01-rangos.png` |
| Z4 | Reservas | 3 reservas con IP y MAC del direccionamiento | OK | `evidencias/dhcp-02-reservas.png` |
| Z5 | alpine-confianza por DHCP | `10.10.20.90`, DNS `10.10.20.1`, dominio `home.arpa` | OK | `evidencias/dhcp-03-alpine-confianza.png` |
| Z6 | alpine-iot por DHCP | `10.10.30.10`, DNS `10.10.30.1` | OK | `evidencias/dhcp-04-alpine-iot.png` |
| Z7 | alpine-cam por DHCP, antes de las opciones | `10.10.40.10` (recibía DNS `10.10.40.1`) | Visto el problema | `evidencias/dhcp-05-alpine-cam-antes.png` |
| Z8 | Opciones DHCP de cámaras | DNS vacío y NTP `10.10.40.1` | OK | `evidencias/dhcp-06-opciones-camaras.png` |
| Z9 | alpine-cam tras renovar | `10.10.40.10` y sin `/etc/resolv.conf` | OK, sin DNS | `evidencias/dhcp-07-alpine-cam-sin-dns.png` |
| Z10 | Denegación por defecto (zonas sin reglas) | Ping y DNS desde confianza a `10.10.20.1` bloqueados y registrados | Bloqueados, etiqueta «Default deny» | `evidencias/zonas-04-denegacion-por-defecto.png` |

## 4. Ruta en el PC de administración

Para que el PC (`10.10.10.2`, adaptador *VirtualBox Host-Only Ethernet Adapter #2*) llegue a las zonas a través de OPNsense hace falta una ruta. Sin ella, Windows manda el tráfico a `10.10.x.x` por la tarjeta real y se pierde. En PowerShell como administrador:

```powershell
route -p add 10.10.0.0 mask 255.255.0.0 10.10.10.1
```

Solo afecta al tráfico del laboratorio. Se mantiene durante el proyecto y se quita al terminar con `route delete 10.10.0.0` (o antes, si el PC se conecta a una red real que use `10.10.x.x`).

## 5. Kali en la WAN

Kali es el atacante externo: tiene **una sola tarjeta** (Adaptador 1) en `munio-wan`, y para los ataques internos se cambia a mano la red de ese mismo adaptador. Se quitó el Adaptador 2 (`eth1`, en una red interna), que venía de la importación: con dos tarjetas, Kali estaría en dos redes a la vez y podría llegar a una zona sin pasar por OPNsense.

Para que `192.168.100.50` no se la pueda dar el DHCP de VirtualBox a otra máquina (el rango es `.3–.254`), se reservó para su MAC, igual que la `.3` de OPNsense:

```powershell
VBoxManage dhcpserver modify --network=munio-wan --vm=Kali --nic=1 --fixed-address=192.168.100.50
```

| # | Comprobación | Esperado | Obtenido | Evidencia |
|---|---|---|---|---|
| K1 | Reservas del DHCP de `munio-wan` | `.3` para OPNsense (`08:00:27:7d:3a:92`) y `.50` para Kali (`08:00:27:b9:94:24`) | OK | `evidencias/kali-01-reserva-dhcp.txt` |
| K2 | Tarjetas e IP de Kali | Solo `eth0`, con `192.168.100.50/24` | OK | `evidencias/kali-02-ip-wan.png` |

## 6. Estado

- Instantánea de OPNsense: `S3-zonas`.
- Copia de la configuración cifrada en el Drive (`config.xml` nunca va a GitHub: lleva la clave privada de la CA y los hashes de las contraseñas).
- Kali: instantánea `S3-kali` (sin `eth1` y con la reserva `.50`).
- Siguiente: reglas de la matriz con las pruebas P01–P23 posibles.
