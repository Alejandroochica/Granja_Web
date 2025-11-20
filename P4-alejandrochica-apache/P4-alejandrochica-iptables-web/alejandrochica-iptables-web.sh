#!/bin/bash


#Eliminar todas las reglas
echo "Limpiando reglas anteriores..."
iptables -F
iptables -X
iptables -Z
iptables -t nat -F

#Denegar todo el tráfico
echo "Estableciendo políticas por defecto..."
iptables -P INPUT DROP
iptables -P OUTPUT DROP
iptables -P FORWARD DROP

#Manejo de tráfico local entrante y saliente
echo "Permitiendo tráfico local ..."
iptables -A INPUT -i lo -j ACCEPT
iptables -A OUTPUT -o lo -j ACCEPT

#Permitir conexiones ya establecidas o relacionadas
echo "Permitiendo conexiones ya establecidas o relacionadas..."
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

#Conexiones salientes
echo "Permitiendo nuevas conexiones salientes (DNS, HTTP, HTTPS)..."
iptables -A OUTPUT -p udp --dport 8090 -m conntrack --ctstate NEW -j ACCEPT
iptables -A OUTPUT -p tcp --dport 8090 -m conntrack --ctstate NEW -j ACCEPT
iptables -A OUTPUT -p tcp -m multiport --dports 8080,8090 -m conntrack --ctstate NEW -j ACCEPT

#Tráfico HTTP y HTTPS
echo "Permitiendo tráfico HTTP y HTTPS..."
IP_BALANCEADOR="192.168.10.50" 
iptables -A INPUT -p tcp -s $IP_BALANCEADOR --dport 80 -j ACCEPT
iptables -A INPUT -p tcp -s $IP_BALANCEADOR --dport 443 -j ACCEPT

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

echo "Configuración de iptables completada."
