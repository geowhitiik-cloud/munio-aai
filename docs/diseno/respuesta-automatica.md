# Dise├▒o de la respuesta autom├ítica ÔÇö Munio AAI

**Responsable:** Germ├ín (reglas) ┬À Alejandro (secuencia e ingesta) ┬À **Sprint 0 bis** ┬À Borrador 16/11/2026
**Estado:** las decisiones marcadas como *propuesta* se cierran en la sesi├│n con Alejandro del lunes 23.

## 1. Qu├® es

Cuando Munio detecta un ataque, puede pedir a OPNsense que bloquee la IP que lo hace, sin esperar a una persona. Debe ser **controlada** (solo act├║a con alertas fiables y tiene l├¡mites), **trazable** (cada bloqueo queda registrado con su motivo) y **reversible** (todo bloqueo caduca o se deshace con un clic).

## 2. Recorrido de una alerta

1. **Detecci├│n:** Suricata (modo IDS) y el registro del firewall (reglas `*-99` de bloqueo final).
2. **Env├¡o:** OPNsense manda ambos registros por syslog a munio-srv (10.10.10.10).
3. **Motor de reglas** (munio-srv): agrupa los eventos por IP de origen y comprueba los umbrales del apartado 3.
4. **Decisi├│n:** si se supera un umbral y la IP no est├í en la lista blanca, se pide el bloqueo.
5. **Bloqueo:** munio-srv llama a la API de OPNsense con el usuario `munio-api` y a├▒ade la IP al alias `munio_bloqueados`.
6. **Registro:** se guarda en PostgreSQL: IP, zona, tipo de ataque, reglas o firmas que lo dispararon, hora, duraci├│n y si fue autom├ítico o manual.
7. **Panel:** aparece el incidente con su explicaci├│n y un bot├│n de desbloqueo.
8. **Caducidad:** al cumplirse el tiempo, munio-srv quita la IP del alias y lo apunta.

## 3. Qu├® dispara un bloqueo *(propuesta)*

| Tipo | Se├▒al | Umbral inicial | Bloqueo |
|---|---|---|---|
| Escaneo de puertos | Suricata (firmas de escaneo) o registro del firewall: muchos puertos distintos desde la misma IP | 20 puertos distintos en 60 s | Autom├ítico |
| Fuerza bruta | Intentos fallidos de acceso (SSH, web de la c├ímara, WireGuard) desde la misma IP | 10 intentos en 60 s | Autom├ítico |
| Salto entre zonas | Bloqueos de las reglas `CON-99`, `IOT-99`, `INV-99` o `VPN-99` desde la misma IP hacia otra zona | 5 intentos en 60 s | Autom├ítico |
| C├ímara registrada que hace algo raro | Bloqueos de `CAM-99` o COM-02 (DNS) desde una IP con reserva en c├ímaras | Cualquiera | **Nunca autom├ítico:** solo aviso (ver apartado 4) |
| Aparato desconocido en c├ímaras | Cualquier tr├ífico desde `10.10.40.20 ÔÇô .29` (rango din├ímico, sin reserva) | 1 evento | Autom├ítico |

Se usan solo **alertas fiables**: firmas de Suricata de prioridad alta y registros de nuestras propias reglas de bloqueo. Las alertas de prioridad baja solo se muestran en el panel.

## 4. C├ímaras

- **C├ímaras registradas:** son las que tienen reserva por MAC en `10.10.40.2 ÔÇô .19`. Para registrar una nueva: se conecta, recibe una IP del rango din├ímico, se mira su MAC en las concesiones de OPNsense y se crea la reserva.
- **Munio nunca bloquea solo una c├ímara registrada.** Avisa en el panel y explica el motivo (por ejemplo: ┬½La c├ímara de la entrada ha intentado conectarse al port├ítil de confianza┬╗). Motivo: las reglas ya impiden que una c├ímara llegue a ning├║n sitio, as├¡ que bloquearla autom├íticamente no a├▒ade seguridad y solo dejar├¡a a la familia sin v├¡deo.
- **Bloqueo manual:** desde el panel, el administrador ve el aviso y su motivo y puede bloquear la c├ímara con un bot├│n. Queda registrado qui├®n la bloque├│ y por qu├®.
- **Consultas DNS de las c├ímaras:** las c├ímaras reales lo intentan a menudo (buscan la nube del fabricante). Se agrupan en un ├║nico aviso por c├ímara y d├¡a, con los dominios que ha intentado resolver, para no llenar el panel. Un dominio que no sea del fabricante se marca como sospechoso.
- **Aparato desconocido en c├ímaras:** cualquier equipo sin reserva se bloquea autom├íticamente.

## 5. C├│mo se bloquea en OPNsense

- **Alias `munio_bloqueados`:** tipo *Host(s)*, empieza vac├¡o.
- **Regla flotante, la primera de todas:** *Firewall ÔåÆ Rules ÔåÆ Floating*; acci├│n *Block*, *Quick* activado, todas las interfaces, origen `munio_bloqueados`, registro activado, descripci├│n `MUNIO-BLOQUEO`. Al ser flotante y *quick*, se aplica antes que cualquier otra regla en cualquier zona.
- **Llamada a la API:** `POST /api/firewall/alias_util/add/munio_bloqueados` con la IP, y `.../delete/munio_bloqueados` para quitarla.
- **Despu├®s de un reinicio:** los cambios hechos con `alias_util` pueden no conservarse; al arrancar, munio-srv vuelve a aplicar los bloqueos vigentes que tiene en PostgreSQL. *(Comprobar en el Sprint 1.)*

## 6. Usuarios de la API (m├¡nimo privilegio)

| Usuario | Para qu├® | Privilegio en OPNsense | Nada m├ís |
|---|---|---|---|
| `munio-api` | A├▒adir y quitar IP del alias | *Firewall: Alias: Edit* *(nombre exacto a comprobar en OPNsense 26.7)* | No puede tocar reglas, interfaces ni usuarios |
| `munio-backup` | Descargar copias de la configuraci├│n | *Diagnostics: Configuration History* / *Backup & Restore* *(nombre exacto a comprobar)* | Solo descarga, no restaura |

- Las claves de API est├ín en el `.env` de munio-srv, fuera del repositorio.
- La IA no tiene acceso a la API ni a ninguna credencial: solo lee incidentes ya guardados para explicarlos.

## 7. L├¡mites y protecciones *(propuesta)*

| Protecci├│n | Valor |
|---|---|
| Duraci├│n del bloqueo | 1 h; 24 h si la misma IP vuelve a ser bloqueada en las 24 h siguientes |
| L├¡mite de bloqueos | M├íximo 10 por minuto. Si se supera, Munio deja de bloquear y avisa: puede ser un ataque para que Munio bloquee a media casa |
| Lista blanca (nunca se bloquean) | OPNsense (`.1` de cada zona y 10.10.99.1), munio-srv (10.10.10.10), el equipo de administraci├│n (10.10.10.2) y las c├ímaras registradas |
| Interruptor ┬½solo alertar┬╗ | En el panel. Con ├®l activado, Munio detecta y avisa, pero no bloquea nada. ├Ütil al instalarlo en una casa nueva, mientras se ajustan los umbrales |

**La VPN no va en la lista blanca.** Un dispositivo que entra por la VPN y escanea o prueba contrase├▒as se bloquea como cualquier otro: un m├│vil robado con la VPN configurada no debe quedar libre. Si Munio se equivoca con un familiar, el bloqueo caduca en 1 hora o el administrador lo quita desde el panel.

**M├│vil perdido o robado:** cada dispositivo tiene su propia clave de WireGuard y su propia IP (10.10.99.11, .12ÔÇª). El administrador borra la clave de ese dispositivo en OPNsense (*VPN ÔåÆ WireGuard ÔåÆ Peers*) y deja de poder entrar, sin afectar a los dem├ís.

## 8. Si Munio bloquea por error a alguien de la familia

1. El m├│vil deja de tener conexi├│n y en el panel aparece el bloqueo con su motivo.
2. El administrador lo desbloquea desde el panel (desde gesti├│n, o desde fuera por la VPN) con un clic.
3. Si se repite, a├▒ade ese dispositivo a la lista blanca o sube el umbral.
4. Queda registrado: el bloqueo, el desbloqueo, qui├®n lo hizo y cu├índo.

Como todo bloqueo caduca, en el peor caso el m├│vil vuelve a funcionar solo en 1 hora.

## 9. Procedimiento de emergencia

Si munio-srv no responde y hay alguien bloqueado:

1. Entrar en la web de OPNsense desde gesti├│n (`https://10.10.10.1`).
2. *Firewall ÔåÆ Aliases ÔåÆ* `munio_bloqueados` ÔåÆ borrar las IP ÔåÆ *Aplicar*. (O desactivar la regla flotante `MUNIO-BLOQUEO`.)
3. Apuntarlo despu├®s en el registro de incidencias.

## 10. V├¡as futuras

- **T├®cnicos de Munio a distancia:** un equipo que vigile varias casas y ayude a distancia. Necesitar├¡a acceso remoto a gesti├│n con su propia clave, un panel central y un acuerdo de privacidad con cada familia. Fuera del alcance del proyecto.
- **Solicitud de desbloqueo desde el panel:** la familia pide desbloquear una web o un dispositivo y el administrador lo aprueba.
