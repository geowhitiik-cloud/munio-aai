# Cronograma del centro

Fuente: «Cronograma de sprints · MUNIO AAI», de las tutoras (Escola Balmes, curso 2026-2027). Es la planificación que manda: cada tarea va en el sprint donde la pone esta tabla. Clases: lunes y viernes.

| Sprint | Periodo | Entrega | Actividades técnicas | Entregables y evidencias |
|---|---|---|---|---|
| 1 · Propuesta inicial | Ya realizado | 13/11/2026 (vie.) | Revisar la propuesta y concretar la orientación ASIX, los objetivos, las tecnologías, el alcance y el reparto de responsabilidades | Propuesta MUNIO AAI revisada y validada |
| 2 · Diseño del laboratorio | 16/11 – 04/12 | 04/12/2026 (vie.) | Comprobar los recursos reales del portátil (32 GB de RAM); definir las VM de OPNsense, Debian, Kali y Alpine. Completar topología, IP, cinco zonas y matriz de comunicaciones. Diseñar el bloqueo reversible, el panel y la política de copias; probar la viabilidad de 802.1Q | Diagrama editable, inventario de VM, tabla IP, matriz de reglas, pruebas de RAM y diseño de la respuesta automática |
| 3 · Redes y servicios base | 07/12 – 18/12 | 18/12/2026 (vie.) | Desplegar VirtualBox, OPNsense y Debian. Configurar interfaces, cinco zonas, DHCP y reglas de firewall. Bastionar Debian y preparar el acceso administrativo, Nginx/TLS y la recepción de registros | VM operativas, capturas de interfaces, pruebas de conectividad y aislamiento entre zonas, reglas registradas y consumo de recursos |
| 4 · VPN, IDS y copias | 11/01 – 05/02 | 05/02/2027 (vie.) | Configurar DNS filtrado y WireGuard; activar Suricata en modo IDS. Instalar PostgreSQL y preparar la ingesta de alertas. Automatizar las copias de OPNsense, la base de datos y el servidor; verificar la recuperación inicial | VPN funcional, bloqueo DNS probado, alertas de Suricata, registros centralizados y copias verificadas con prueba de restauración |
| 5 · Bloqueo y panel | 08/02 – 05/03 | 05/03/2027 (vie.) | Procesar alertas y aplicar bloqueos temporales mediante alias/API de OPNsense. Añadir lista blanca, caducidad, modo «solo alertar» y desbloqueo manual. Panel básico con acceso por roles, estado de servicios, incidentes, bloqueos, copias y auditoría | Demostración alerta → bloqueo → desbloqueo; registros en PostgreSQL, panel accesible por gestión/VPN y evidencias de controles de seguridad |
| 6 · Integración y métricas | 08/03 – 19/03 | 19/03/2027 (vie.) | Integrar red, IDS, respuesta y panel. Repetir pruebas de escaneo, fuerza bruta y aislamiento; medir tiempos y falsos positivos. Restaurar OPNsense y PostgreSQL; simulación mínima de VLAN y Wi-Fi en Packet Tracer | Flujo completo demostrado, fichas de pruebas con métricas, restauraciones cronometradas y esquema de Packet Tracer |
| 7 · Validación y cierre | 05/04 – 09/04 | 09/04/2027 (vie.) | Repetir pruebas finales y comprobar la recuperación de Debian, firewall, VPN, DNS, Suricata y panel. Corregir fallos críticos, revisar permisos y secretos; documentar límites. **No se añaden ampliaciones de IA ni otras funciones nuevas** | Sistema integrado, acta de pruebas, evidencias de restauración, configuración definitiva y lista de incidencias |
| Cierre técnico | 12/04 – 15/04 | 12/04/2027 (lun.) | Revisión final en clase y congelación de cambios. El 15/04 es el límite oficial; no se programan funciones nuevas | Versión técnica definitiva y registro de incidencias no críticas |
| Exposición y defensa | 16/04 – 14/05 | 14/05/2027 (vie.) | Completar memoria, diagramas, guía de instalación, fichas y resultados. Preparar la demostración (segmentación, alerta, bloqueo reversible y restauración); repartir intervenciones y ensayar la defensa | Memoria final, presentación, guion de demostración y ensayo de defensa |

## Trabajo hecho antes de su sprint

Durante el Sprint 2, que era de diseño, se adelantó trabajo del Sprint 3. Las tutoras lo señalaron el 04/12/2026, tras la Review: desplegar no tocaba hasta que el cliente aprobara el diseño. Lo hecho se mantiene, pero cuenta en el Sprint 3 con su fecha real:

| Qué | Fecha | Dónde está |
|---|---|---|
| Despliegue de OPNsense, Kali y las Alpine en VirtualBox | 23/11/2026 | [`../../lab/README.md`](../../lab/README.md) |
| munio-srv integrado, WAN fija y conectividad C1–C3 | 26–27/11/2026 | [`../pruebas/sprint-3/validacion-conectividad.md`](../pruebas/sprint-3/validacion-conectividad.md) |
| Zonas, DHCP, reservas y Kali en la WAN | 30/11 – 02/12/2026 | [`../pruebas/sprint-3/zonas-dhcp.md`](../pruebas/sprint-3/zonas-dhcp.md) |
| Reglas de la zona de confianza (P03, P04, P05 y P13) | 03/12/2026 | Capturas `reglas-01` a `reglas-05`: las tiene Germán y van a `docs/pruebas/sprint-3/evidencias/` |

Las pruebas que sí pide el Sprint 2 (recursos del portátil y viabilidad de 802.1Q) están en [`../pruebas/sprint-2/`](../pruebas/sprint-2/README.md).

## Lo que no está en el cronograma

| Qué | Por qué se hizo | Dónde está |
|---|---|---|
| Plano 2D de la vivienda tipo | Lo pidió el tutor el 30/11/2026 para el Sprint 2 | [`../diseno/vivienda/`](../diseno/vivienda/plano-vivienda-munio.pdf) |
| Presupuesto de desarrollo para el cliente | Lo pidieron las tutoras el 04/12/2026, tras la Review del Sprint 2 | [`presupuesto-desarrollo-munio-aai.xlsx`](presupuesto-desarrollo-munio-aai.xlsx) |
| Presupuesto por gamas (precio de venta por familia) | Se hizo el 30/11/2026 pensando que era el presupuesto pedido; no lo era | [`../vias-futuras/`](../vias-futuras/README.md) |
