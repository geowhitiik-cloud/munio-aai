# VLAN: qué es real y qué es simulado

*Texto para la memoria (apartado de Diseño). Autor: Germán. Completar el último párrafo con el resultado de la prueba del 24/11.*

En una vivienda real, Munio separaría las cinco zonas con VLAN: un switch gestionable recibiría cada dispositivo en un puerto asignado a su VLAN (10 gestión, 20 confianza, 30 IoT, 40 cámaras, 50 invitados) y enviaría todo el tráfico a OPNsense por un único cable troncal, en el que cada trama lleva una etiqueta 802.1Q con el número de su VLAN. OPNsense lee esa etiqueta, sabe de qué zona viene cada paquete y le aplica las reglas de esa zona.

En el laboratorio no tenemos ese switch, así que lo simulamos en VirtualBox de la forma más fiel posible: cada zona es una red interna conectada a su propia tarjeta de OPNsense (de em1 a em5). Para OPNsense, el resultado es el mismo que tener un puerto de acceso por VLAN: cada zona llega por su propia interfaz, con su propia red y sus propias reglas. Lo que no se ve así es la etiqueta 802.1Q, porque las tramas viajan sin etiquetar.

Por eso lo separamos en tres partes:

| Parte | Dónde | Real o simulado |
|---|---|---|
| Direcciones, DHCP, DNS y reglas de cada zona | OPNsense en VirtualBox | **Real**: es la misma configuración que en una casa |
| Separación de zonas | Una red interna por zona en VirtualBox | **Simulado**: equivale a un puerto de acceso por VLAN |
| Etiquetado 802.1Q (trunk) | Prueba en la tarjeta em6 de OPNsense | **Real**, pero solo como prueba aislada |
| Switch gestionable y Wi-Fi por zona | Packet Tracer | **Simulado** en Packet Tracer |

Para comprobar que OPNsense sí sabe trabajar con tramas etiquetadas, hicimos una prueba aparte con una sexta tarjeta (em6) y dos VLAN de prueba (20 y 50, con redes 172.16.x.x para no mezclarlas con las reales). Una máquina Alpine conectada a esa tarjeta envió tráfico etiquetado a cada VLAN.

**Resultado de la prueba (24/11):** *[pendiente: si el ping a la VLAN 20 respondió y el de la VLAN 50 falló por la regla, y la captura de `tcpdump` donde aparece «vlan 20». Si no funcionó, el error exacto y que el 802.1Q queda demostrado solo en Packet Tracer.]*
