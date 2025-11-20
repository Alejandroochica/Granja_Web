P5 - GranjaWeb (Arquitectura de Balanceo de Carga con Seguridad Avanzada)

Este proyecto despliega una granja de 8 servidores web Apache (servicios web1 a web8) balanceados por un proxy inverso Nginx (balanceador-nginx). La arquitectura implementa políticas de seguridad avanzadas mediante IPTABLES en cada contenedor.

Arquitectura de la Solución

El sistema se compone de nueve contenedores interconectados en dos redes aisladas (red_web y red_servicios) con direcciones IP estáticas para garantizar el funcionamiento del balanceador.

Componentes

Balanceador Nginx

Seguridad: bloqueo de escaneos, filtrado de patrones SQL/XSS y limitación de conexiones

Puertos: 8080 (HTTP) y 8090 (HTTPS)

Servidores Web (8 contenedores Apache)

Seguridad: protección contra ataques SYN Flood y límite de conexiones por IP mediante módulo recent

Acceso: solo interno (no expuestos al host)

Políticas de Seguridad IPTABLES

Protección DDoS

Cadena SYN_FLOOD para mitigar ataques SYN

Módulo limit para restringir ráfagas de nuevas conexiones

Inspección de Contenido (en el balanceador Nginx)

Bloqueo de patrones básicos de Inyección SQL (union select, drop table)

Bloqueo de intentos de XSS (<script>, javascript:)

Requisitos Previos

Antes de ejecutar el proyecto, es necesario tener instalado:

Docker Engine

Docker Compose

Certificados SSL ubicados en la carpeta ./P4-alejandrochica-certificados
(archivos .crt y .key requeridos por el balanceador Nginx)

Instrucciones de Uso

Ejecutar los siguientes pasos desde el directorio raíz del proyecto (donde se encuentra el archivo docker-compose.yml).

1. Iniciar y construir la arquitectura
docker compose up -d --build


Este comando construye las imágenes, aplica los scripts de IPTABLES y despliega los 9 contenedores en segundo plano.

2. Verificar el estado de los contenedores
docker compose ps

3. Acceder a la aplicación
Protocolo	Dirección
HTTP	http://localhost:8080

HTTPS	https://localhost:8090

Cada recarga en la web mostrará una IP distinta del servidor backend, confirmando el balanceo de carga.

Gestión y Limpieza
Detener los servicios (sin eliminar datos)
docker compose stop

Detener y eliminar contenedores, redes y volúmenes
docker compose down
