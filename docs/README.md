# Índice de documentos

`gestion/` es la planificación (cronograma del centro y presupuesto); `diseno/` es lo que se planifica para el producto; `pruebas/` es lo que se ha hecho en el laboratorio, con sus evidencias; `informes/` son los informes individuales de cada sprint; `vias-futuras/` son las ideas que quedan fuera del proyecto.

## Gestión

| Documento | Qué es | Responsable |
|---|---|---|
| [`gestion/cronograma.md`](gestion/cronograma.md) | Cronograma oficial del centro, trabajo hecho antes de su sprint y entregables que no están en el cronograma | Germán |
| [`gestion/presupuesto-desarrollo-munio-aai.xlsx`](gestion/presupuesto-desarrollo-munio-aai.xlsx) | Presupuesto para el cliente: cuánto cuesta desarrollar MUNIO AAI (horas del equipo, equipos, gastos generales, beneficio e IVA), con pago por hitos | Alex |

## Diseño

| Documento | Qué es | Sprint | Responsable |
|---|---|---|---|
| [`diseno/red/direccionamiento.md`](diseno/red/direccionamiento.md) | Zonas, VLAN, redes, convención de IP, IP fijas, DNS (v3.3) | 2 | Germán |
| [`diseno/red/matriz-reglas.md`](diseno/red/matriz-reglas.md) | Qué zona puede hablar con cuál, reglas comunes y 23 pruebas P01–P23 (v4.2) | 2 | Germán |
| [`diseno/red/diagrama-red.png`](diseno/red/diagrama-red.png) (+ `.drawio`) | Esquema lógico completo de la red | 2 | Germán |
| [`diseno/red/esquema-red-simplificado.png`](diseno/red/esquema-red-simplificado.png) (+ `.svg`) | Esquema de red resumido | 2 | Germán |
| [`diseno/red/memoria-real-simulado.md`](diseno/red/memoria-real-simulado.md) | Qué es real y qué es simulado (VLAN), con el resultado de la prueba 802.1Q | 2 | Germán |
| [`diseno/respuesta/respuesta-automatica.md`](diseno/respuesta/respuesta-automatica.md) | Detección, umbrales, duración de los bloqueos, lista blanca y salvaguardas | 2 | Germán y Alejandro |
| [`diseno/respuesta/secuencia-respuesta.png`](diseno/respuesta/secuencia-respuesta.png) (+ `.drawio`) | Secuencia: alerta → ingesta → decisión → bloqueo → registro | 2 | Alejandro |
| [`diseno/panel/panel.md`](diseno/panel/panel.md) | Las seis funciones del panel y sus roles | 2 | Alejandro |
| [`diseno/panel/api.md`](diseno/panel/api.md) | Endpoints de la API y acceso | 2 | Alejandro |
| [`diseno/panel/secretos.md`](diseno/panel/secretos.md) | Gestión de secretos y accesos | 2 | Alejandro |
| [`diseno/datos/ERD-MUNIO-AAI.png`](diseno/datos/ERD-MUNIO-AAI.png) (+ `.drawio`) | Modelo entidad-relación (7 tablas, UUID) | 2 | Alex y Alejandro |
| [`diseno/vivienda/plano-vivienda-munio.pdf`](diseno/vivienda/plano-vivienda-munio.pdf) (+ PNG, `.drawio`, boceto) | Plano físico 2D de la vivienda tipo (versión 4), pedido por el tutor | 2 | Germán y Alejandro |

## Pruebas

| Documento | Qué se probó | Sprint |
|---|---|---|
| [`pruebas/sprint-2/`](pruebas/sprint-2/README.md) | 802.1Q y recursos del laboratorio | 2 |
| [`pruebas/sprint-3/`](pruebas/sprint-3/README.md) | WAN fija, conectividad C1–C3, zonas, DHCP, reservas y Kali en la WAN (adelantadas, hechas durante el Sprint 2) | 3 |

## Otros

| Dónde | Qué es |
|---|---|
| [`informes/`](informes/README.md) | Informes individuales: `sprint-2/` (vigentes) y `old/` (versiones «sprint0bis», sustituidas) |
| [`vias-futuras/`](vias-futuras/README.md) | Ideas fuera del alcance del proyecto, como la venta por gamas |
| [`../lab/README.md`](../lab/README.md) | Scripts del laboratorio, recursos medidos y fichas de las máquinas |
| [`../esquemas/README.md`](../esquemas/README.md) | Formato JSON de incidentes y bloqueos |
