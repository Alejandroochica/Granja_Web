#!/bin/bash
# Establecer permisos solo si existen los archivos
if [[ -f /etc/apache2/ssl/certificado_alejandrochica.crt && -f /etc/apache2/ssl/certificado_alejandrochica.key ]]; then
  chmod 600 /etc/apache2/ssl/certificado_alejandrochica.crt /etc/apache2/ssl/certificado_alejandrochica.key
fi
# Ejecuta el script de iptables
./alejandrochica-iptables-web.sh
# Luego, ejecuta el comando principal del contenedor
exec "$@"
