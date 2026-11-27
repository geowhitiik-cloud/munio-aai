# Munio AAI

Sistema de protección y vigilancia de red para hogares con pocos recursos.

## Cómo está organizado

- `lab/` · Scripts de VirtualBox y documentación de las máquinas virtuales.
- `docs/red/` · Direcciones, matriz de reglas, diagramas y evidencias de red.
- `docs/diseno/` · Diseño del panel, API, respuesta automática y gestión de secretos.
- `docs/informes/` · Informes individuales del equipo en PDF.
- `opnsense/` · Documentación de configuración de OPNsense (las exportaciones con secretos no se suben).
- `servidor/` · docker-compose y Nginx.
- `backend/` · FastAPI: ingesta, motor de reglas y panel.
- `ataques/` · Scripts de ataque repetibles.
- `esquemas/` · Formato JSON de incidentes y bloqueos, esquemas y ejemplos.

## Cómo trabajamos

Rama → pull request → revisión de otra persona → merge.
Nadie sube directamente a `main`. Las ramas se llaman `tNN-descripcion`, con el número de la tarea del plan (por ejemplo `t01-laboratorio`).
Nunca se suben contraseñas, claves privadas ni discos de máquinas virtuales.
