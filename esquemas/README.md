
# Esquemas MUNIO AAI

Formato JSON de los incidentes y bloqueos, sus esquemas, ejemplos y decisiones de diseño.

## Objetivo

Definir formatos JSON comunes para representar los incidentes de seguridad detectados por Suricata, OPNsense, OpenCanary, el sistema DNS y los registros de autenticación de la aplicación MUNIO.

Los intentos fallidos de acceso al panel MUNIO se obtienen de los registros de la propia aplicación, ya que el tráfico HTTPS está cifrado y Suricata no puede identificar directamente los fallos de autenticación. Estas detecciones se normalizan en el formato común de incidentes.

Estos formatos permiten centralizar los incidentes y bloqueos, facilitar su almacenamiento en PostgreSQL, su procesamiento por el backend y su visualización en el panel web.

## Archivos

- `incidente.schema.json`: define la estructura de los incidentes.
- `bloqueo.schema.json`: define la estructura de los bloqueos automáticos y manuales.
- `validar.py`: valida los archivos JSON de ejemplo.
- `ejemplos/`: contiene ejemplos válidos e inválidos de incidentes y bloqueos.

## Agrupación de alertas

Las alertas relacionadas se agruparán en un único incidente cuando cumplan estos criterios iniciales:

- Misma dirección IP de origen.
- Mismo tipo de incidente.
- Generadas dentro de una ventana de 5 minutos.

Por ejemplo, si Suricata genera 37 alertas de escaneo desde una misma IP durante ese intervalo, se registrarán como un único incidente, indicando el número de eventos en `deteccion.eventos`.

La agrupación definitiva deberá coordinarse con las fuentes de detección para evitar duplicados entre Suricata y OPNsense.

Los registros generados por reglas de bloqueo no deben producir nuevos incidentes por cada paquete descartado. Se podrán utilizar para métricas y contadores.

## Correspondencia con Suricata

Los campos recibidos desde `eve.json` se transformarán al formato común:

| Campo de Suricata | Campo del incidente |
|---|---|
| `src_ip` | `origen.ip` |
| `dest_ip` | `destino.ip` |
| `dest_port` | `destino.puerto` |
| `proto` | `destino.protocolo` |
| `alert.signature` | `deteccion.firma` |
| `alert.signature_id` | `deteccion.sid` |
| `alert.severity` | `severidad` |

La conversión de severidad numérica de Suricata a alta, media y baja deberá realizarse en la lógica de integración.

La zona de red, el dispositivo y la dirección MAC podrán enriquecerse mediante la configuración de subredes, DHCP e inventario. No deben suponerse datos que no estén disponibles en la fuente original.

## Zonas de red

Se utilizarán nombres normalizados:

- `gestion`
- `confianza`
- `iot`
- `camaras`
- `invitados`
- `wan`
- `vpn`

Las zonas definitivas deberán coincidir con la configuración de red del laboratorio.

## Relación entre incidentes y bloqueos

Un incidente representa una detección de seguridad agrupada.

Un bloqueo representa una acción concreta aplicada a una dirección IP como consecuencia de un incidente.

Cada bloqueo tiene:

- Un identificador propio (`id`).
- Una referencia al incidente que lo originó (`incidente_id`).
- Una IP bloqueada (`ip_bloqueada`).
- Una zona de origen (`zona_origen`).
- Un tipo de incidente.
- Una fecha de inicio y una fecha prevista de finalización.
- Información sobre su finalización y reversión.

El campo `bloqueo_id` del incidente identifica el bloqueo asociado.

La relación entre `accion` y `bloqueo_id` es obligatoria:

- `accion: "bloquear"`: requiere un `bloqueo_id` entero positivo.
- `accion: "avisar"`: requiere `bloqueo_id: null`.

Los identificadores de ejemplo permiten comprobar esta relación:

- Incidente de escaneo: bloqueo `42`.
- Incidente de salto de zona IoT: bloqueo `43`.
- Incidente de fuerza bruta contra el panel MUNIO desde la VPN: bloqueo `44`.

La política acordada contempla una hora para el primer y el segundo episodio de bloqueo automático, y 24 horas a partir del tercer episodio. Las duraciones se mantienen configurables para las pruebas del laboratorio.

## Acciones de seguridad e inteligencia artificial

El campo `accion` indica la decisión tomada por el motor de reglas:

- `bloquear`: aplicar un bloqueo.
- `avisar`: registrar y comunicar el incidente sin bloquear.

La inteligencia artificial no decide qué incidentes son peligrosos, no determina las reglas de firewall y no ejecuta bloqueos.

Su única función es generar explicaciones comprensibles a partir de información técnica previamente clasificada por el sistema.

## Privacidad y RGPD

El sistema almacenará únicamente los datos técnicos necesarios para detectar, clasificar y gestionar incidentes de seguridad.

No se almacenará ni se enviará a la IA:

- El contenido del tráfico de los usuarios.
- Las URL completas de las páginas visitadas por la familia.
- Las contraseñas introducidas durante intentos de acceso.
- Los nombres de usuario probados durante ataques de fuerza bruta.
- Tokens, claves API, credenciales o secretos de autenticación.
- Otros datos personales que no sean necesarios para gestionar la seguridad.

La IA recibirá únicamente los datos técnicos necesarios para explicar el incidente, evitando credenciales, secretos y datos personales innecesarios.

## Validación

Los esquemas `incidente.schema.json` y `bloqueo.schema.json` definen las estructuras y los valores permitidos para los incidentes y bloqueos.

El script `validar.py` comprueba ambos formatos mediante la biblioteca `jsonschema` y su `FormatChecker`.

Se incluyen ejemplos válidos e inválidos para verificar que el validador acepta los datos correctos y rechaza los que no cumplen los esquemas.

Para ejecutar las pruebas:

```powershell
py esquemas/validar.py
```

## Decisiones pendientes

Algunas decisiones deberán confirmarse con el equipo antes de cerrar el formato:

- Agrupación y deduplicación de alertas entre fuentes.
- Representación de incidentes con varios destinos, puertos o firmas.
- Tratamiento de `credenciales_defecto` como incidente o hallazgo de auditoría.
- Correspondencia definitiva entre severidad de Suricata y severidad común.
- Ajuste de umbrales y ventanas temporales tras las pruebas del laboratorio.
- Normalización de protocolos y tratamiento de IPv6.
