#!/bin/bash

# Limpiar reglas anteriores
echo "Limpiando reglas anteriores..."
iptables -F
iptables -X
iptables -Z
iptables -t nat -F

# Establecer políticas por defecto (denegar todo)
echo "Estableciendo políticas por defecto..."
iptables -P INPUT DROP
iptables -P OUTPUT DROP
iptables -P FORWARD DROP

# Permitir loopback (tráfico local)
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

# Permitir tráfico ya establecido y relacionado (respuestas a conexiones iniciadas)
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Permitir tráfico entrante HTTP/HTTPS para el balanceador
iptables -A INPUT -p tcp --dport 8080 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
iptables -A INPUT -p tcp --dport 8090 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT

# Permitir tráfico saliente HTTP/HTTPS para responder a clientes (balanceador)
iptables -A OUTPUT -p tcp --sport 8080 -m conntrack --ctstate ESTABLISHED -j ACCEPT
iptables -A OUTPUT -p tcp --sport 8090 -m conntrack --ctstate ESTABLISHED -j ACCEPT

# Limitar nuevas conexiones simultáneas a 50 en HTTP y HTTPS
iptables -A INPUT -p tcp --dport 80 --syn -m connlimit --connlimit-above 50 -j REJECT
iptables -A INPUT -p tcp --dport 8090 --syn -m connlimit --connlimit-above 50 -j REJECT

# Bloquear escaneos de puertos
iptables -A INPUT -p tcp --tcp-flags ALL NONE -j DROP      # NULL scan
iptables -A INPUT -p tcp --tcp-flags ALL URG,PSH,FIN -j DROP  # Xmas scan
iptables -A INPUT -p tcp --tcp-flags ALL FIN -j DROP       # FIN scan

# Bloquear intentos básicos de inyección SQL
iptables -A INPUT -p tcp --dport 8090 -m string --algo bm --string "union select" -j DROP
iptables -A INPUT -p tcp --dport 8090 -m string --algo bm --string "select * from" -j DROP
iptables -A INPUT -p tcp --dport 8090 -m string --algo bm --string "drop table" -j DROP

# Bloquear intentos básicos de XSS
iptables -A INPUT -p tcp --dport 8090 -m string --algo bm --string "<script>" -j DROP
iptables -A INPUT -p tcp --dport 8090 -m string --algo bm --string "javascript:" -j DROP

# Limitar nuevas conexiones por segundo para evitar bursts (limit)
iptables -A INPUT -p tcp --syn --dport 8080 -m limit --limit 25/s --limit-burst 100 -j ACCEPT
iptables -A INPUT -p tcp --syn --dport 8090 -m limit --limit 25/s --limit-burst 100 -j ACCEPT

# Protección contra SYN Flood (creamos cadena SYN_FLOOD)
iptables -N SYN_FLOOD
iptables -A INPUT -p tcp --syn -j SYN_FLOOD
iptables -A SYN_FLOOD -m limit --limit 1/s --limit-burst 3 -j RETURN
iptables -A SYN_FLOOD -j DROP

# Limitar conexiones nuevas por IP usando el módulo recent
iptables -A INPUT -p tcp --dport 8080 -m recent --name ddos --set
iptables -A INPUT -p tcp --dport 8080 -m recent --name ddos --update --seconds 10 --hitcount 20 -j DROP

iptables -A INPUT -p tcp --dport 8090 -m recent --name ddos --set
iptables -A INPUT -p tcp --dport 8090 -m recent --name ddos --update --seconds 10 --hitcount 20 -j DROP

# Bloquear paquetes fragmentados (defensa contra fragmentación IP)
iptables -A INPUT -f -j DROP

# Permite a Nginx iniciar nuevas conexiones salientes (OUTPUT) hacia los servidores web (red 192.168.10.0/24) en el puerto 80
iptables -A OUTPUT -p tcp -d 192.168.10.0/24 --dport 80 -m conntrack --ctstate NEW,ESTABLISHED -j ACCEPT
