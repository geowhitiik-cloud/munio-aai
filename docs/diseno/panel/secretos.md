# Gestión de secretos y protección de accesos

## 1. Objetivo

Definir cómo se protegen las credenciales, los secretos y los accesos administrativos de MUNIO AAI.

## 2. Gestión de secretos

Los secretos se almacenarán en un archivo `.env` ubicado en el servidor `munio-srv`.

Se utilizará para guardar, entre otros:

- Credenciales de acceso a PostgreSQL.
- Claves y credenciales de las integraciones internas.
- Credenciales de acceso a la API de OPNsense.
- Claves y parámetros privados necesarios para los servicios.

Medidas de protección:

- El archivo `.env` estará excluido del repositorio Git mediante `.gitignore`.
- Se proporcionará un `.env.example` sin credenciales reales para documentar las variables necesarias.
- Los permisos del archivo limitarán su lectura al usuario administrador y a los servicios que lo necesiten.
- No se incluirán secretos en el código fuente, documentación pública ni registros de aplicación.
- Las credenciales se cambiarán cuando exista sospecha de exposición o compromiso.

## 3. Contraseñas de usuarios

Las contraseñas de acceso al panel no se almacenarán en texto plano.

- Se utilizará Argon2 para generar los hashes.
- Cada usuario tendrá un rol: `admin` o `consulta`.
- Las sesiones tendrán una duración de 30 minutos.
- Las operaciones administrativas estarán restringidas al rol `admin`.

## 4. Protección del panel web

El panel estará disponible únicamente desde:

- La zona de gestión.
- Los clientes autorizados mediante VPN.

Nginx actuará como servidor web frontal y proporcionará HTTPS mediante TLS.

Se aplicarán las siguientes medidas:

- No publicar el panel directamente en Internet.
- Restringir el acceso mediante las reglas del firewall de OPNsense.
- Permitir conexiones únicamente desde las redes autorizadas de gestión y VPN.
- Redirigir las conexiones HTTP a HTTPS, cuando corresponda.
- No exponer servicios internos ni credenciales a través del servidor web.

## 5. Protección de la API de OPNsense

La integración con OPNsense utilizará un usuario específico para la gestión automática de bloqueos.

Este usuario tendrá únicamente los permisos necesarios para modificar y aplicar el alias `munio_bloqueados`.

No tendrá permisos de administración general del firewall.

Las credenciales de esta integración se guardarán en `.env` y no se compartirán con el panel ni con usuarios sin autorización.

## 6. Protección de PostgreSQL

La base de datos no estará expuesta directamente a las redes externas.

- El acceso se limitará a los servicios internos que necesiten consultar o modificar datos.
- Se utilizarán credenciales específicas para la aplicación.
- Las conexiones administrativas se limitarán al entorno de gestión.
- Las credenciales se almacenarán fuera del repositorio.

## 7. Rotación y copias de secretos

Cuando se cambien credenciales o claves:

1. Se actualizarán los valores correspondientes en `.env`.
2. Se reiniciarán o recargarán los servicios que necesiten los nuevos valores.
3. Se comprobará que las integraciones siguen funcionando.
4. Se conservará una copia cifrada y protegida de los secretos necesarios para la recuperación.

El archivo `.env` se incluirá únicamente dentro de una copia cifrada, siguiendo el procedimiento de copias de seguridad del proyecto.

La clave privada de cifrado se conservará fuera del servidor, bajo custodia del administrador.

## 8. Límites de seguridad

- Ningún secreto real se almacenará en Git.
- Ningún servicio administrativo se expondrá directamente a Internet.
- La IA no tendrá acceso a credenciales ni capacidad para ejecutar bloqueos.
- La gestión de reglas de firewall y de la configuración de red se realizará fuera del panel web.

## 9. Aspectos pendientes de implementación

Durante la implementación se concretarán los permisos del sistema de archivos, la configuración TLS de Nginx, las reglas de acceso del firewall y el procedimiento de rotación de credenciales.