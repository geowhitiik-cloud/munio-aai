# VLAN: qué es real y qué es simulado

*Texto para la memoria (apartado de Diseño). Autor: Germán. Resultado de la prueba 802.1Q del 25/11/2026.*

En una vivienda real, Munio separaría las cinco zonas con VLAN: un switch gestionable recibiría cada dispositivo en un puerto asignado a su VLAN (10 gestión, 20 confianza, 30 IoT, 40 cámaras, 50 invitados) y enviaría todo el tráfico a OPNsense por un único cable troncal, en el que cada trama lleva una etiqueta 802.1Q con el número de su VLAN. OPNsense lee esa etiqueta, sabe de qué zona viene cada paquete y le aplica las reglas de esa zona.

En el laboratorio no tenemos ese switch, así que lo simulamos en VirtualBox de la forma más fiel posible: cada zona es una red interna conectada a su propia tarjeta de OPNsense (de em1 a em5). Para OPNsense, el resultado es el mismo que tener un puerto de acceso por VLAN: cada zona llega por su propia interfaz, con su propia red y sus propias reglas. Lo que no se ve así es la etiqueta 802.1Q, porque las tramas viajan sin etiquetar.

Por eso lo separamos en tres partes:

| Parte | Dónde | Real o simulado |
|---|---|---|
| Direcciones, DHCP, DNS y reglas de cada zona | OPNsense en VirtualBox | **Real**: es la misma configuración que en una casa |
| Separación de zonas | Una red interna por zona en VirtualBox | **Simulado**: equivale a un puerto de acceso por VLAN |
| Etiquetado 802.1Q (trunk) | Prueba en la tarjeta em6 de OPNsense | **Real**, pero solo como prueba aislada |
| Switch gestionable y Wi-Fi por zona | Packet Tracer | **Simulado** en Packet Tracer |

Para comprobar que OPNsense sí sabe trabajar con tramas etiquetadas, hicimos una prueba aparte con una séptima tarjeta (em6) y dos VLAN de prueba (20 y 50, con redes 172.16.x.x para no mezclarlas con las reales). Una máquina Alpine conectada a esa tarjeta envió tráfico etiquetado a cada VLAN.

**Resultado de la prueba (25/11/2026):** la prueba funcionó. En OPNsense 26.7 se crearon dos VLAN sobre `em6` (`vlan01` con etiqueta 20 y `vlan02` con etiqueta 50), cada una con su interfaz (`PRUEBA20`, `172.16.20.1/24`, y `PRUEBA50`, `172.16.50.1/24`) y una sola regla: ICMP permitido en `PRUEBA20`. En alpine-trunk se crearon `eth0.20` (`172.16.20.10`) y `eth0.50` (`172.16.50.10`) sobre la misma tarjeta.

| Comprobación | Resultado |
|---|---|
| Ping a `172.16.20.1` (VLAN 20, con regla) | 4 de 4 respuestas, 0 % de pérdida |
| Ping a `172.16.50.1` (VLAN 50, sin regla) | 0 de 4 respuestas, 100 % de pérdida |
| Captura con `tcpdump -e` en alpine-trunk | Las peticiones y respuestas viajan como `ethertype 802.1Q (0x8100) … vlan 20`; las de la VLAN 50 salen con `vlan 50` y no reciben respuesta |
| Registro del firewall (*Live View*) | Cuatro bloqueos ICMP en la interfaz `PRUEBA50` por la regla de denegación por defecto |

La prueba demuestra que OPNsense lee la etiqueta 802.1Q de cada trama, la asigna a la interfaz de su VLAN y le aplica las reglas de esa zona: el mismo cable lleva las dos VLAN y cada una se trata por separado. Como detalle, las peticiones DHCP sin etiqueta que alpine-trunk enviaba por `eth0` también se bloquearon en `em6`, porque el tráfico sin etiqueta no pertenece a ninguna zona. Las capturas están en `docs/pruebas/sprint-2/evidencias/` (`8021q-01` a `8021q-03`). Cuando el equipo disponga del switch gestionable, la prueba se repetirá con hardware real.
