# opnsense

**Aquí no se suben las copias de configuración de OPNsense** (`config-*.xml`).

Aunque no muestren contraseñas en claro, la exportación de OPNsense incluye la **clave privada del certificado** de la web y el **hash de la contraseña de root**. Por eso:

- Las copias se guardan en la carpeta compartida del Drive, exportadas con **«Encrypt this configuration file»** activado.
- En esta carpeta solo va documentación: qué se ha configurado, en qué versión de OPNsense y capturas de las pantallas importantes.
- El `.gitignore` impide subir por error los `.xml` de esta carpeta.

Responsable: Germán.
