# Diseño de la respuesta automática — Munio AAI

**Responsable:** Germán (reglas) · Alejandro (secuencia e ingesta) · **Sprint 0 bis** · Borrador 16/11/2026
**Estado:** las decisiones marcadas como *propuesta* se cierran en la sesión con Alejandro del lunes 23.

## 1. Qué es

Cuando Munio detecta un ataque, puede pedir a OPNsense que bloquee la IP que lo hace, sin esperar a una persona. Debe ser **controlada** (solo actúa con alertas fiables y tiene límites), **trazable** (cada bloqueo queda registrado con su motivo) y **reversible** (todo bloqueo caduca o se deshace con un clic).

## 2. Recorrido de una alerta

1. **Detección:** Suricata (modo IDS) y el registro del firewall (reglas `*-99` de bloqueo final).
2. **Envío:** OPNsense manda ambos registros por syslog a munio-srv (10.10.10.10).
3. **Motor de reglas** (munio-srv): agrupa los eventos por IP de origen y comprueba los umbrales del apartado 3.
4. **Decisión:** si se supera un umbral y la IP no está en la lista blanca, se pide el bloqueo.
5. **Bloqueo:** munio-srv llama a la API de OPNsense con el usuario `munio-api` y añade la IP al alias `munio_bloqueados`.
6. **Registro:** se guarda en PostgreSQL: IP, zona, tipo de ataque, reglas o firmas que lo dispararon, hora, duración y si fue automático o manual.
7. **Panel:** aparece el incidente con su explicación y un botón de desbloqueo.
8. **Caducidad:** al cumplirse el tiempo, munio-srv quita la IP del alias y lo apunta.

## 3. Qué dispara un bloqueo *(propuesta)*

| Tipo | Señal | Umbral inicial | Bloqueo |
|---|---|---|---|
| Escaneo de puertos | Suricata (firmas de escaneo) o registro del firewall: muchos puertos distintos desde la misma IP | 20 puertos distintos en 60 s | Automático |
| Fuerza bruta | Intentos fallidos de acceso (SSH, web de la cámara, WireGuard) desde la misma IP | 10 intentos en 60 s | Automático |
| Salto entre zonas | Bloqueos de las reglas `CON-99`, `IOT-99`, `INV-99` o `VPN-99` desde la misma IP hacia otra zona | 5 intentos en 60 s | Automático |
| Cámara registrada que hace algo raro | Bloqueos de `CAM-99` o COM-02 (DNS) desde una IP con reserva en cámaras | Cualquiera | **Nunca automático:** solo aviso (ver apartado 4) |
| Aparato desconocido en cámaras | Cualquier tráfico desde `10.10.40.20 – .29` (rango dinámico, sin reserva) | 1 evento | Automático |

Se usan solo **alertas fiables**: firmas de Suricata de prioridad alta y registros de nuestras propias reglas de bloqueo. Las alertas de prioridad baja solo se muestran en el panel.

## 4. Cámaras

- **Cámaras registradas:** son las que tienen reserva por MAC en `10.10.40.2 – .19`. Para registrar una nueva: se conecta, recibe una IP del rango dinámico, se mira su MAC en las concesiones de OPNsense y se crea la reserva.
- **Munio nunca bloquea solo una cámara registrada.** Avisa en el panel y explica el motivo (por ejemplo: «La cámara de la entrada ha intentado conectarse al portátil de confianza»). Motivo: las reglas ya impiden que una cámara llegue a ningún sitio, así que bloquearla automáticamente no añade seguridad y solo dejaría a la familia sin vídeo.
- **Bloqueo manual:** desde el panel, el administrador ve el aviso y su motivo y puede bloquear la cámara con un botón. Queda registrado quién la bloqueó y por qué.
- **Consultas DNS de las cámaras:** las cámaras reales lo intentan a menudo (buscan la nube del fabricante). Se agrupan en un único aviso por cámara y día, con los dominios que ha intentado resolver, para no llenar el panel. Un dominio que no sea del fabricante se marca como sospechoso.
- **Aparato desconocido en cámaras:** cualquier equipo sin reserva se bloquea automáticamente.

## 5. Cómo se bloquea en OPNsense

- **Alias `munio_bloqueados`:** tipo *Host(s)*, empieza vacío.
- **Regla flotante, la primera de todas:** *Firewall → Rules → Floating*; acción *Block*, *Quick* activado, todas las interfaces, origen `munio_bloqueados`, registro activado, descripción `MUNIO-BLOQUEO`. Al ser flotante y *quick*, se aplica antes que cualquier otra regla en cualquier zona.
- **Llamada a la API:** `POST /api/firewall/alias_util/add/munio_bloqueados` con la IP, y `.../delete/munio_bloqueados` para quitarla.
- **Después de un reinicio:** los cambios hechos con `alias_util` pueden no conservarse; al arrancar, munio-srv vuelve a aplicar los bloqueos vigentes que tiene en PostgreSQL. *(Comprobar en el Sprint 1.)*

## 6. Usuarios de la API (mínimo privilegio)

| Usuario | Para qué | Privilegio en OPNsense | Nada más |
|---|---|---|---|
| `munio-api` | Añadir y quitar IP del alias | *Firewall: Alias: Edit* *(nombre exacto a comprobar en OPNsense 26.7)* | No puede tocar reglas, interfaces ni usuarios |
| `munio-backup` | Descargar copias de la configuración | *Diagnostics: Configuration History* / *Backup & Restore* *(nombre exacto a comprobar)* | Solo descarga, no restaura |

- Las claves de API están en el `.env` de munio-srv, fuera del repositorio.
- La IA no tiene acceso a la API ni a ninguna credencial: solo lee incidentes ya guardados para explicarlos.

## 7. Límites y protecciones *(propuesta)*

| Protección | Valor |
|---|---|
| Duración del bloqueo | 1 h; 24 h si la misma IP vuelve a ser bloqueada en las 24 h siguientes |
| Límite de bloqueos | Máximo 10 por minuto. Si se supera, Munio deja de bloquear y avisa: puede ser un ataque para que Munio bloquee a media casa |
| Lista blanca (nunca se bloquean) | OPNsense (`.1` de cada zona y 10.10.99.1), munio-srv (10.10.10.10), el equipo de administración (10.10.10.2) y las cámaras registradas |
| Interruptor «solo alertar» | En el panel. Con él activado, Munio detecta y avisa, pero no bloquea nada. Útil al instalarlo en una casa nueva, mientras se ajustan los umbrales |

**La VPN no va en la lista blanca.** Un dispositivo que entra por la VPN y escanea o prueba contraseñas se bloquea como cualquier otro: un móvil robado con la VPN configurada no debe quedar libre. Si Munio se equivoca con un familiar, el bloqueo caduca en 1 hora o el administrador lo quita desde el panel.

**Móvil perdido o robado:** cada dispositivo tiene su propia clave de WireGuard y su propia IP (10.10.99.11, .12…). El administrador borra la clave de ese dispositivo en OPNsense (*VPN → WireGuard → Peers*) y deja de poder entrar, sin afectar a los demás.

## 8. Si Munio bloquea por error a alguien de la familia

1. El móvil deja de tener conexión y en el panel aparece el bloqueo con su motivo.
2. El administrador lo desbloquea desde el panel (desde gestión, o desde fuera por la VPN) con un clic.
3. Si se repite, añade ese dispositivo a la lista blanca o sube el umbral.
4. Queda registrado: el bloqueo, el desbloqueo, quién lo hizo y cuándo.

Como todo bloqueo caduca, en el peor caso el móvil vuelve a funcionar solo en 1 hora.

## 9. Procedimiento de emergencia

Si munio-srv no responde y hay alguien bloqueado:

1. Entrar en la web de OPNsense desde gestión (`https://10.10.10.1`).
2. *Firewall → Aliases →* `munio_bloqueados` → borrar las IP → *Aplicar*. (O desactivar la regla flotante `MUNIO-BLOQUEO`.)
3. Apuntarlo después en el registro de incidencias.

## 10. Vías futuras

- **Técnicos de Munio a distancia:** un equipo que vigile varias casas y ayude a distancia. Necesitaría acceso remoto a gestión con su propia clave, un panel central y un acuerdo de privacidad con cada familia. Fuera del alcance del proyecto.
- **Solicitud de desbloqueo desde el panel:** la familia pide desbloquear una web o un dispositivo y el administrador lo aprueba.
