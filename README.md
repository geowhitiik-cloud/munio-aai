# MUNIO AAI

Sistema de protección y vigilancia de red para viviendas. La definición, el alcance y la arquitectura están documentados en [Definición del proyecto](docs/definicion-proyecto.md).

## Para incorporarse al proyecto

1. Leer [Definición del proyecto](docs/definicion-proyecto.md).
2. Consultar la [Guía de incorporación y mapa del proyecto](docs/guia-incorporacion.md), que explica dónde está cada cosa, quién mantiene cada área y cómo se distribuye el trabajo por sprints.

## Estructura principal

- `docs/diseno/` · Diseño del panel, API, ERD, respuesta automática y secretos.
- `docs/red/` · Direccionamiento, matriz de reglas, zonas, DHCP, diagramas y evidencias.
- `docs/plano/` · Plano físico de la vivienda.
- `docs/presupuesto/` · Presupuesto por gamas.
- `docs/informes/` · Informes individuales y documentación de cierre.
- `docs/servicios/evidencias/` · Evidencias de servicios y panel (Alejandro).
- `docs/sistemas/evidencias/` · Evidencias de sistemas y base de datos (Alex).
- `lab/` · Scripts de VirtualBox, documentación y fichas del laboratorio.
- `opnsense/` · Material de configuración de OPNsense; no subir exportaciones con secretos.
- `backend/` · FastAPI: ingesta, motor de reglas y API/panel.
- `esquemas/` · Formatos JSON de incidentes y bloqueos, validador y ejemplos.
- `ataques/` · Scripts de pruebas de seguridad.
- `servidor/` · Carpeta que permanece en `main` hasta completar la transición prevista a `srv/`.

Para el detalle de rutas, responsables y estado de la transición `servidor/` → `srv/`, consultar la [guía de incorporación](docs/guia-incorporacion.md).

## Organización del equipo

- **Germán Grifo:** redes y seguridad.
- **Alex Guerra:** sistemas, datos e IA.
- **Alejandro Benito:** servicios, panel y mantenimiento del repositorio.

La distribución detallada de tareas y sus límites está en la [guía de incorporación](docs/guia-incorporacion.md).

## Flujo de trabajo

- Preparar los cambios en una rama de trabajo.
- Abrir una Pull Request para dejar trazabilidad.
- Comprobar el contenido y las evidencias antes de integrar.
- Alejandro mantiene e integra los cambios en `main`; la revisión técnica se coordina según el área y no se presupone una revisión obligatoria por una persona concreta.

## Protección de información

Nunca subir contraseñas, archivos `.env` con valores reales, claves privadas, certificados privados, discos de máquinas virtuales ni exportaciones de OPNsense que contengan secretos. Usar `.env.example` sin valores reales cuando sea necesario documentar variables.
