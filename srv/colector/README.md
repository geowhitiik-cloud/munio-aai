# Colector de registros MUNIO

## 1. Descripción

Servicio encargado de recibir y almacenar los registros enviados por OPNsense durante el Sprint 3 del proyecto MUNIO AAI.

El colector utiliza **rsyslog** y se ejecuta en un contenedor Docker gestionado mediante Docker Compose.

En este sprint su función se limita a la recepción y almacenamiento de registros. La normalización y el procesamiento de eventos se abordarán en los siguientes sprints.

## 2. Tecnología elegida

Se ha elegido **rsyslog** por su madurez, estabilidad y sencillez de configuración. Permite recibir mensajes de sistemas externos mediante TCP y almacenarlos directamente en archivos.

## 3. Configuración

- **Protocolo:** TCP.
- **Puerto de escucha:** 514.
- **Archivo de destino:** `/var/log/munio/opnsense.log`.
- **Rotación:** al alcanzar 10 MB.
- **Copias conservadas:** 5.
- **Compresión:** habilitada para los registros rotados.

## 4. Archivos del servicio

| Archivo | Descripción |
|---|---|
| `Dockerfile` | Construye la imagen del colector e instala rsyslog y logrotate. |
| `rsyslog.conf` | Configura la recepción TCP y el almacenamiento de mensajes. |
| `logrotate.conf` | Define las condiciones de rotación y conservación de registros. |
| `entrypoint.sh` | Inicializa el directorio de registros, arranca rsyslog y comprueba periódicamente la rotación. |

## 5. Ejecución

Desde la raíz del repositorio:

```powershell
docker compose --env-file .env.example -f .\srv\docker-compose.yml up -d colector
```

Para comprobar el estado:

```powershell
docker compose --env-file .env.example -f .\srv\docker-compose.yml ps
```

Para consultar los registros del contenedor:

```powershell
docker logs munio-colector
```

## 6. Prueba de recepción

Se ha realizado una prueba local enviando un mensaje de prueba desde PowerShell mediante una conexión TCP al puerto 514.

El mensaje se recibió correctamente y se almacenó en:

`/var/log/munio/opnsense.log`

Resultado obtenido:

```text
2026-12-11T15:42:00+00:00 munio-prueba Prueba de recepcion TCP desde PowerShell
2026-12-11T15:52:00+00:00 munio-prueba Prueba TCP despues de rotacion
```

La prueba confirma la recepción TCP y la escritura en el archivo de destino en el entorno local de Docker.

La integración con OPNsense y la comprobación en el servidor Debian quedan pendientes de la sesión de despliegue.

## 7. Alcance del Sprint 3

El servicio implementa exclusivamente la recepción y el almacenamiento de registros. No realiza todavía normalización JSON, análisis de eventos ni integración con el motor de reglas de MUNIO; esas tareas corresponden a sprints posteriores.
