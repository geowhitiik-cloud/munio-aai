# esquemas

Formato JSON de los incidentes, su esquema y ejemplos. Aquí se apuntan las decisiones del formato.



\## Objetivo



Definir un formato JSON común para representar los incidentes de seguridad detectados por los distintos componentes de MUNIO AAI, como Suricata, OPNsense y OpenCanary.



Este formato permite centralizar los incidentes y facilitar su almacenamiento en PostgreSQL, su procesamiento por el backend y su visualización en el panel web.



\## Agrupación de alertas



Las alertas relacionadas se agruparán en un único incidente cuando cumplan estos criterios:



\- Misma dirección IP de origen.

\- Mismo tipo de incidente.

\- Generadas dentro de una ventana de 5 minutos.



Por ejemplo, si Suricata genera 37 alertas de escaneo desde una misma IP durante ese intervalo, se registrarán como un único incidente, indicando el número de eventos en el campo `deteccion.eventos`.



\## Correspondencia con Suricata



Los campos recibidos desde `eve.json` se transformarán al formato común de incidentes:



| Campo de Suricata | Campo del incidente |

|---|---|

| `src\_ip` | `origen.ip` |

| `dest\_ip` | `destino.ip` |

| `dest\_port` | `destino.puerto` |

| `proto` | `destino.protocolo` |

| `alert.signature` | `deteccion.firma` |

| `alert.signature\_id` | `deteccion.sid` |

| `alert.severity` | `severidad` |



La conversión de la severidad numérica de Suricata (1, 2 y 3) a los niveles alta, media y baja deberá definirse en la lógica de integración.



\## Zonas de red



Se utilizarán nombres normalizados para identificar las zonas de la red:



\- `gestion`

\- `confianza`

\- `iot`

\- `camaras`

\- `invitados`

\- `wan`

\- `vpn`



Las zonas definitivas deberán coincidir con la configuración de red del laboratorio.



\## Privacidad y RGPD



El sistema almacenará únicamente los datos técnicos necesarios para detectar, clasificar y gestionar incidentes de seguridad.



No se almacenará el contenido del tráfico de los usuarios ni las URL completas de las páginas visitadas por la familia.



\## Validación



El esquema `incidente.schema.json` define la estructura y los valores permitidos para los incidentes.



El script `validar.py` comprueba los archivos JSON de ejemplo mediante la biblioteca `jsonschema`.



Se incluyen tres ejemplos válidos y un ejemplo inválido para comprobar que el validador acepta los datos correctos y rechaza los que no cumplen el esquema.

