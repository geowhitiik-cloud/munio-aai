# Pruebas de servicios — Sprint 3

**Fecha de las pruebas locales:** 11/12/2026  
**Entorno:** Windows con Docker Desktop, Docker Engine 29.10.1 y Docker Compose 5.8.1.

Estas pruebas validan la configuración y el funcionamiento local de Nginx y del colector syslog. No sustituyen las pruebas de despliegue en `munio-srv` (Debian 13).

## 1. Nginx

Configuración en `srv/nginx/`.

| Prueba | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|
| Validación de configuración (`nginx -t`) | Sintaxis correcta | `syntax is ok` y `test is successful` | Correcta |
| Acceso HTTP | Redirección a HTTPS | HTTP 301, destino HTTPS | Correcta |
| Acceso HTTPS | Respuesta satisfactoria | HTTP 200 | Correcta |
| Cabeceras de seguridad | HSTS, nosniff y DENY | Las tres cabeceras presentes | Correcta |
| Página provisional | Mostrar el panel en construcción | Se muestra «MUNIO · Panel en construcción» | Correcta |

Comandos utilizados:

```powershell
docker compose --env-file .env.example -f .\srv\docker-compose.yml run --rm --no-deps nginx nginx -t

curl.exe -I http://127.0.0.1

curl.exe -k -I https://127.0.0.1

curl.exe -k https://127.0.0.1
```

Se utilizó `-k` en las peticiones HTTPS porque el certificado era autofirmado y provisional. Por tanto, esta prueba comprueba la respuesta HTTPS y las cabeceras, pero no valida la confianza del certificado.

El certificado provisional se generó para `munio-srv.home.arpa`. El certificado definitivo deberá proporcionarlo Germán para el despliegue en Debian.

## 2. Colector syslog

Configuración en `srv/colector/`.

Se eligió rsyslog por su sencillez y madurez para recibir mensajes syslog por TCP y almacenarlos en un fichero, sin introducir procesamiento adicional en este sprint.

| Prueba | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|
| Validación de rsyslog | Configuración válida | `End of config validation run. Bye.` | Correcta |
| Sintaxis del entrypoint | Sin errores de shell | Validación sin errores | Correcta |
| Arranque del colector | Contenedor activo y puerto TCP 514 publicado | `munio-colector` en ejecución | Correcta |
| Recepción TCP | Mensaje almacenado en el fichero | Mensaje de prueba presente en `opnsense.log` | Correcta |
| Rotación | Rotar al alcanzar 10 MB y conservar cinco copias | Se creó `opnsense.log.1` y el fichero activo quedó truncado | Correcta |
| Recepción tras rotación | Seguir recibiendo mensajes | Nuevo mensaje almacenado en `opnsense.log` | Correcta |

Comandos de validación utilizados:

```powershell
docker run --rm --entrypoint rsyslogd srv-colector:latest -N1 -f /etc/rsyslog.conf

docker run --rm --entrypoint sh srv-colector:latest -n /usr/local/bin/entrypoint.sh

docker exec munio-colector logrotate -vf -s /tmp/logrotate-test.status /etc/logrotate.d/munio
```

La recepción se probó enviando un mensaje de prueba desde PowerShell mediante una conexión TCP a `127.0.0.1:514`. Se comprobó su escritura en:

`/var/log/munio/opnsense.log`

Después de ejecutar la rotación, se envió otro mensaje y se verificó que el colector seguía escribiendo correctamente.

La rotación está configurada para actuar al alcanzar 10 MB, conservar cinco copias y comprimir los registros rotados. La prueba forzada permitió comprobar el mecanismo de rotación sin tener que generar 10 MB de mensajes.

## 3. Alcance y tareas pendientes

**Comprobado localmente:**
- Nginx sirve la página provisional mediante HTTPS.
- HTTP redirige a HTTPS.
- Se incluyen las cabeceras de seguridad previstas.
- El colector recibe mensajes syslog por TCP 514.
- Los mensajes se almacenan y la rotación funciona.

**Pendiente de comprobar en `munio-srv`:**
- Publicación de los servicios exclusivamente en `10.10.10.10`.
- Uso del certificado definitivo proporcionado por Germán.
- Acceso HTTPS desde el PC administrador (`10.10.10.2`) sin aviso de certificado.
- Recepción de mensajes reales de OPNsense.
- Comprobación de las rutas y permisos de los registros en Debian.
- Verificación del aislamiento desde la zona de confianza, a cargo de Germán.

La normalización de eventos y su conversión a JSON quedan fuera del alcance de este sprint.