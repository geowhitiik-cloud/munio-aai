# Munio AAI

Sistema de protección y vigilancia de red para hogares con pocos recursos.

## Cómo está organizado

- `lab/` · Scripts de VirtualBox y ficha de las VM
- `docs/red/` · Direcciones, matriz de reglas y diagramas
- `opnsense/` · Copias de configuración exportadas
- `servidor/` · docker-compose y Nginx
- `backend/` · FastAPI: ingesta, motor de reglas y panel
- `ataques/` · Scripts de ataque repetibles
- `esquemas/` · Formato JSON de incidentes y ejemplos

## Cómo trabajamos

Rama → pull request → revisión de otra persona → merge.
Nadie sube directamente a `main`. Las ramas se llaman `tNN-descripcion`, con el número de la tarea del plan (por ejemplo `t01-laboratorio`).
Nunca se suben contraseñas ni discos de máquinas virtuales.