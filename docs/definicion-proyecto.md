# Definición del proyecto — MUNIO AAI

**Proyecto:** MUNIO AAI  
**Tipo:** TFG de ASIX · Curso 2026–2027  
**Equipo:** Germán Grifo, Alex Guerra y Alejandro Benito  
**Estado:** alcance y arquitectura acordados; implementación progresiva por sprints.

## 1. Qué es MUNIO

MUNIO AAI es una pasarela de seguridad para una red doméstica. Se instala entre el router de la operadora y la red de la vivienda para separar los dispositivos en zonas, controlar las comunicaciones, detectar actividad sospechosa y aplicar bloqueos automáticos de forma controlada.

El objetivo es que una familia pueda utilizar una red doméstica más segura sin tener que administrar directamente un cortafuegos profesional.

## 2. Problema y objetivos

En una vivienda conviven equipos personales, dispositivos IoT, cámaras y dispositivos de invitados. Si todos comparten la misma red, un dispositivo comprometido puede tener más posibilidades de alcanzar otros equipos.

MUNIO reduce ese riesgo mediante segmentación, reglas de comunicación, detección de actividad y administración centralizada desde un panel web.

Objetivos:
- Separar la red doméstica en zonas con permisos diferenciados.
- Controlar el tráfico entre zonas y hacia Internet.
- Detectar actividad sospechosa mediante reglas y fuentes de eventos.
- Registrar incidentes y bloqueos para consultarlos y auditarlos.
- Aplicar bloqueos automáticos con límites, caducidad y posibilidad de reversión.
- Proporcionar un panel web seguro para consultar el estado y realizar acciones administrativas autorizadas.
- Mantener la protección básica aunque la IA o la conexión a Internet no estén disponibles.

## 3. Arquitectura funcional

1. **Conectividad:** el router de la operadora proporciona la conexión exterior.
2. **Pasarela:** OPNsense actúa como router y cortafuegos de MUNIO.
3. **Segmentación:** cinco zonas:
   - Gestión — VLAN 10 — 10.10.10.0/24.
   - Confianza — VLAN 20 — 10.10.20.0/24.
   - IoT — VLAN 30 — 10.10.30.0/24.
   - Cámaras — VLAN 40 — 10.10.40.0/24.
   - Invitados — VLAN 50 — 10.10.50.0/24.
4. **Acceso remoto:** WireGuard proporciona una zona VPN independiente, 10.10.99.0/24.
5. **Detección:** Suricata en modo IDS y los registros del firewall aportan eventos. Los fallos de inicio de sesión del panel proceden de los registros de la propia aplicación.
6. **Servidor:** munio-srv ejecuta Debian 13 y aloja los servicios de MUNIO.
7. **Ingesta y reglas:** los eventos se reciben, normalizan y evalúan mediante lógica determinista.
8. **Datos:** PostgreSQL conserva incidentes, bloqueos y auditoría.
9. **Respuesta:** el sistema puede solicitar a la API de OPNsense la actualización del alias de IP bloqueadas, respetando las excepciones y límites acordados.
10. **Panel:** una interfaz web permite consultar estado, incidentes, bloqueos, copias y auditoría, además de realizar las acciones autorizadas.

## 4. Regla fundamental de seguridad

**Las reglas deterministas detectan y deciden; la IA solo ayuda a explicar.**

La IA no decide qué actividad es peligrosa, no define reglas de firewall y no ejecuta bloqueos. Si la IA falla o no está disponible, la protección basada en reglas debe seguir funcionando.

## 5. Alcance

El alcance principal es proteger una vivienda y funcionar de forma autónoma en ella, sin depender de un servicio central externo.

Incluye infraestructura, segmentación, seguridad, respuesta automática controlada, panel básico y copias de seguridad con restauración comprobable.

La IA local, OpenCanary y un servicio de administración remota son ampliaciones y no deben retrasar las funciones obligatorias. La atención a hogares con menos recursos se contempla como vía futura; el público objetivo actual del producto se ha concretado en familias de clase media en adelante.

## 6. Tecnologías y entorno

- OPNsense 26.7 como pasarela y cortafuegos.
- VirtualBox para el laboratorio oficial.
- Debian 13 en munio-srv.
- Suricata para detección IDS.
- WireGuard para acceso remoto.
- PostgreSQL para persistencia.
- FastAPI para la API y los servicios de backend.
- Nginx para el acceso web HTTPS.
- Docker Compose para desplegar servicios.
- Ollama como posible soporte de IA local, subordinado a las reglas deterministas.
- Packet Tracer y un switch gestionable para las prácticas de VLAN/802.1Q previstas.

El laboratorio oficial está en el portátil de Germán. Los cambios se preparan y prueban por separado y se aplican allí en sesiones conjuntas, con instantáneas antes y después.

## 7. Criterios que deben respetarse

- Las cinco zonas internas utilizan redes /24.
- El dominio interno es home.arpa.
- PostgreSQL es la fuente de verdad de los bloqueos.
- Los bloqueos automáticos deben ser trazables, limitados, temporales y reversibles.
- La zona de gestión y los equipos protegidos definidos por el equipo no deben recibir bloqueos automáticos.
- La VPN no se considera una zona protegida frente a bloqueos.
- Las cámaras registradas se identifican por IP y MAC y no se bloquean automáticamente.
- Los secretos, claves privadas, certificados privados y exportaciones sensibles de OPNsense no se suben a GitHub.

## 8. Fechas generales

El desarrollo técnico está planificado hasta el 15/04/2027. La memoria se prepara del 16/04/2027 al 30/04/2027. Las fechas intermedias de los sprints posteriores se ajustarán al calendario definitivo del centro.
