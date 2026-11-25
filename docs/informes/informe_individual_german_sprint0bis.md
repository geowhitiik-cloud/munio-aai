# Informe individual de trabajo — MUNIO AAI

**Fecha:** 25/11/2026 · **Equipo:** Germán, Alex, Alejandro · **Repo:** `geowhitiik-cloud/munio-aai` (privado, propietario Alejandro; Germán = `cybersecurityPortfolio`, revisor)

**Estado: parte de Germán terminada.** Solo quedan revisiones y lo que depende de Alex y Alejandro.

## 1. Tareas hechas

| Tarea | Resultado | Dónde |
|---|---|---|
| Direccionamiento (T03) | v3.1, en `main` | `docs/red/direccionamiento.md` |
| Matriz de reglas + pruebas | v4.1 (alias `munio_bloqueados`, P01–P23), en `main` | `docs/red/matriz-reglas.md` |
| Esquema de red draw.io | En `main` | `docs/red/diagrama-red.drawio` / `.png` |
| Diseño de la respuesta automática | Umbrales decididos con Alejandro, en `main` | `docs/diseno/respuesta-automatica.md` |
| Prueba 802.1Q | Hecha 25/11, con 3 capturas, en `main` | `docs/red/evidencias/` |
| Media página «real y simulado» | Completada con el resultado, en `main` | `docs/red/memoria-real-simulado.md` |
| Texto «por qué cinco zonas» | Para la memoria (Drive, no GitHub) | `memoria-zonas.md` |
| Laboratorio en el portátil | Montado: OPNsense, Kali, 4 Alpine | Scripts `lab/crear-redes.ps1` y `lab/conectar-vms.ps1` |
| Máquinas Alpine (a cambio de que Alex haga el Trello) | 4 creadas y con instantánea | — |
| Copia de configuración de OPNsense | Cifrada (AES-256) y en el Drive. Las copias sin cifrar están borradas | Drive |

## 2. Decisiones de red

- **Zonas:** gestión VLAN10 `10.10.10.0/24` · confianza VLAN20 `/24` · IoT VLAN30 `/24` · cámaras VLAN40 **`10.10.40.0/27`** · invitados VLAN50 `/24` · VPN WireGuard `10.10.99.0/24`. El tercer octeto es el número de VLAN.
- **Por qué 10.x:** son direcciones privadas RFC 1918, y así no chocan con el 192.168.x.x de los hoteles o las casas desde donde se conecte la VPN.
- **Por qué máscaras mixtas:** el /24 sirve para cualquier familia. El /27 de cámaras es por seguridad, no por ahorro: en una red pequeña cualquier aparato extraño destaca.
- **Convención en cada /24:**
  - `.1`: OPNsense.
  - `.2–.89`: fijas; el equipo principal de cada zona en `.10`.
  - `.90–.99`: equipos de prueba del laboratorio.
  - `.100–.199`: DHCP.
  - `.200–.254`: margen.
- **Convención en cámaras:**
  - `.2–.19`: reservas por MAC.
  - `.20–.29`: dinámicas, solo para dar de alta cámaras nuevas.
  - `.31`: broadcast.
- **Cámaras sin DNS ni Internet:** solo NTP a `.1`. Si una cámara intenta usar DNS, es una alerta.
- **WAN:** red NAT de VirtualBox `munio-wan`, `192.168.100.0/24`. OPNsense tiene ahora `.3` por DHCP; está propuesta como fija y pendiente de Alex.
- **Dominio:** `home.arpa` (RFC 8375).
- **IP fijas:**
  - Windows de administración: `10.10.10.2`.
  - munio-srv: `10.10.10.10`.
  - alpine-confianza: `10.10.20.90`.
  - alpine-iot (MQTT): `10.10.30.10`.
  - alpine-cam: `10.10.40.10`.
- **Kali:** WAN `.50`, invitados `10.10.50.90`, confianza `10.10.20.91`, VPN `10.10.99.90`. **No** está en la lista blanca.
- **El panel solo se abre desde gestión o por la VPN.** Por eso se eliminó la regla CON-01.

## 3. Respuesta automática

- **Flujo:** Suricata (IDS) y el registro del firewall → syslog → motor en munio-srv → munio-api → alias `munio_bloqueados` + regla flotante en todas las interfaces menos gestión.
- **Umbrales:**
  - Escaneo: 20 puertos distintos en 60 s.
  - Fuerza bruta: 5 fallos en 10 min (criterio de fail2ban), en SSH y logins web, no en WireGuard.
  - Salto de zona: 5 en 60 s, sin contar broadcast, multicast ni mDNS.
- **Duración:** 1 h, y 24 h a partir del tercer episodio. Es configurable; en las pruebas usamos 5 min.
- **Lista blanca:** OPNsense, munio-srv, el PC de administración y las cámaras registradas. La VPN no está en la lista blanca. Una cámara desconocida se bloquea.
- **Caso de demostración:** fuerza bruta con hydra desde Kali por la VPN contra el login del panel (`10.10.99.90 → 10.10.10.10:443`).
- **Decisión de Germán (25/11):** los fallos de login del panel se sacan de los **registros de la propia aplicación**, no de Suricata, porque el HTTPS va cifrado y Suricata no puede ver si un login falla. Para SSH, del registro de `sshd`.

## 4. Prueba 802.1Q (25/11/2026)

- **Montaje:** en la `em6` de OPNsense, `vlan01` (etiqueta 20, `PRUEBA20` `172.16.20.1/24`, ICMP permitido) y `vlan02` (etiqueta 50, `PRUEBA50`, sin regla). alpine-trunk con `eth0.20` y `eth0.50`.
- **Resultados:**
  - VLAN 20: 4 de 4 pings.
  - VLAN 50: 0 de 4 pings, bloqueados por la denegación por defecto.
  - `tcpdump -e` muestra `ethertype 802.1Q … vlan 20/50`.
- **Conclusión:** OPNsense lee la etiqueta y aplica las reglas de cada VLAN por separado.
- **Real y simulado:** en el laboratorio, cada zona es una red interna de VirtualBox, lo que equivale a un puerto de acceso. El trunk 802.1Q se probó aparte. El switch y el Wi-Fi van en Packet Tracer, y la prueba se repetirá con el switch físico (TL-SG105E/108E, por comprar).

## 5. Laboratorio (portátil de Germán)

- **Redes:**
  - `munio-wan` (red NAT).
  - Host-only con el PC en `10.10.10.2`.
  - Redes internas `munio-confianza`, `munio-iot`, `munio-camaras`, `munio-invitados` y `munio-trunk`.
- **Tarjetas de OPNsense 26.7:** `em0` WAN, `em1` gestión, `em2–em5` zonas y `em6` trunk.
- **Instantáneas:**
  - OPNsense: S0-importada → **S0-limpia** (estado actual, base del Sprint 1) → S0-8021q (para la demo de la Review).
  - alpine-trunk: S0-trunk → S0-8021q.
  - alpine-iot: S0-base y S0-mqtt (Mosquitto en el puerto 1883, anónimo solo en el laboratorio).
  - alpine-confianza y alpine-cam: S0-base.
  - Kali: S0-importada SSH enabled → **S0-kali-lista** (`apt update`, `wireguard-tools`; usuario `munio` en los grupos `sudo` y `wireshark`; nmap y hydra instalados).
- **Pendiente en el laboratorio:** importar munio-srv desde el otro PC, marcando «Incluir todas las MAC», y volver a ejecutar `conectar-vms.ps1`.

## 6. Incidencias y lecciones

- `crear-redes.ps1` fallaba en PowerShell 5.1 porque VBoxManage escribe por stderr. Se corrigió y está en GitHub.
- Alpine no se instalaba por un mirror roto (`alpine.elhacker.net`). Se usa `dl-cdn.alpinelinux.org` y el disco en VDI.
- La PR #6 borró las IP de Kali y la IP pendiente de la WAN, porque el archivo se generó desde una copia antigua. Se recuperaron en la PR #8. **Regla:** partir siempre de la versión actual de GitHub.
- Las copias `.xml` de OPNsense **nunca** van a GitHub, porque llevan la clave privada y el hash de root. Van cifradas al Drive. El `.gitignore` ya las excluye.
- **Normas del equipo:** nadie fusiona su propia PR (Germán revisa). No hay contraseñas ni claves en el repositorio. Kali no se arranca en el trabajo.

## 7. Pendiente (no es de Germán)

**Alejandro:**
- Añadir `munio` a `fuente` en `incidente.schema.json` y en el ejemplo 02.
- Escribir en `respuesta-automatica.md` que los fallos de login salen de los registros de la aplicación.
- Actualizar su informe, que dice que la PR #8 sigue abierta.
- Proteger `main`. Si GitHub no lo deja por ser privado y gratuito, activar GitHub Pro con el Student Pack.
- Confirmar si el sprint acaba el 27/11 o el 04/12.

**Alex:**
- En `lab/README.md`, quitar `conectar-pc.ps1`, que no existe, y añadir la ficha de las VM.
- Confirmar y fijar la IP de la WAN `192.168.100.3`.

**Germán:**
- Revisar la PR con esos cambios.
- Preparar su parte de la Review: direccionamiento, matriz y demo 802.1Q.

**Equipo:**
- Fecha de la Review y ensayo.
- Comprar el switch.
- Decidir el plan de Semana Santa (20–29/03/2027). El desarrollo se cierra el 15/04/2027.
