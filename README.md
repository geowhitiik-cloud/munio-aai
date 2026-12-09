# Munio AAI

Puerta de enlace de seguridad para hogares sin conocimientos técnicos: segmenta la red de la casa en zonas con OPNsense, detecta intrusiones con Suricata y bloquea a los atacantes de forma automática, controlada y reversible. TFG de ASIX (Escola Balmes, curso 2026-2027) de Alex Guerra, Germán Grifo y Alejandro Benito.

La planificación es el cronograma del centro: [`docs/gestion/cronograma.md`](docs/gestion/cronograma.md).

## Dónde está cada cosa

| Carpeta | Qué hay | Responsable |
|---|---|---|
| `docs/gestion/` | **La planificación:** cronograma del centro y presupuesto de desarrollo para el cliente | Germán (cronograma) y Alex (presupuesto) |
| `docs/diseno/` | **Lo que se planifica para el producto.** Una subcarpeta por tema: | |
| `docs/diseno/red/` | Direccionamiento, matriz de reglas, diagrama lógico, esquema simplificado y «qué es real y qué es simulado» | Germán |
| `docs/diseno/respuesta/` | Respuesta automática (umbrales, bloqueos, lista blanca) y diagrama de secuencia | Germán y Alejandro |
| `docs/diseno/panel/` | Panel web, API y gestión de secretos | Alejandro |
| `docs/diseno/datos/` | Modelo de datos (ERD) | Alex y Alejandro |
| `docs/diseno/vivienda/` | Plano 2D de la vivienda tipo | Germán y Alejandro |
| `docs/pruebas/` | **Lo que se ha hecho y probado**, por sprint, con sus capturas en `evidencias/` | Quien hace la prueba |
| `docs/informes/` | Informes individuales de cada sprint (PDF) | Los tres |
| `docs/vias-futuras/` | Ideas fuera del alcance del proyecto, como la venta por gamas | Los tres |
| `lab/` | Scripts de VirtualBox, recursos medidos y fichas de las máquinas virtuales | Germán y Alex |
| `esquemas/` | Formato JSON de incidentes y bloqueos, ejemplos y validador | Alejandro |
| `opnsense/` | Documentación de la configuración de OPNsense (las copias `.xml` no se suben) | Germán |
| `servidor/` | munio-srv: bastionado, Docker Compose, Nginx y colector syslog (Sprint 3); PostgreSQL y copias (Sprint 4) | Alex y Alejandro |
| `backend/` | FastAPI: ingesta de alertas (Sprint 4), motor de respuesta y panel (Sprint 5) | Alejandro |
| `ataques/` | Scripts de ataque repetibles (desde el Sprint 6) | Germán |

El índice completo de documentos está en [`docs/README.md`](docs/README.md).

## Cómo trabajamos

Rama → pull request → revisión de Germán → Alejandro fusiona en `main`. Nadie sube directamente a `main`.

- Las ramas se llaman `tNN-descripcion`, con el número de la tarea del plan (por ejemplo `t01-laboratorio`).
- Los cambios parten siempre de la versión actual de `main`, nunca de una copia local antigua.
- Cada tarea va en el sprint donde la pone el cronograma del centro. Si algo se hace antes, sus pruebas van en la carpeta de su sprint, marcadas como «adelantada».
- Las capturas de cada prueba van a `docs/pruebas/sprint-N/evidencias/`, con el nombre `tema-NN-descripcion.png`.
- Nunca se suben contraseñas, claves privadas, certificados, `.env`, copias `.xml` de OPNsense ni discos de máquinas virtuales.
