#!/bin/bash

# Título de la salida
echo "Estado de los Contenedores"
echo "-------------------------"

# Obtener los nombres de los contenedores
containers=$(docker ps --format '{{.Names}}')

port=8081

# Iterar sobre cada contenedor
for container in $containers; do

	echo "Contenedor: $container"
	
	port=$(docker inspect --format '{{range .NetworkSettings.Ports}}{{(index . 0).HostPort}}{{end}}' $container)

	echo "Puerto: $port"

	container_status=docker ps --filter "name=$container"
    if [ -z "$container_status" ]; then
        status=$(docker inspect --format '{{.State.Running}}' $container)

		if [ "$status" == "true" ]; then
			echo "Saludable, el contenedor está corriendo"
		else
			echo "No saludable, el contenedor no está corriendo"
		fi
    else	
        echo "No saludable,no esta corriendo"
    fi
		
done
