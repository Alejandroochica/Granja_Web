#!/bin/bash

FILE_NAME="../../docker-compose.yml"

# Obtener la ruta completa del archivo
FILE_PATH=$(realpath "$FILE_NAME")

# Verificar si el archivo existe
if [ -f "$FILE_PATH" ]; then
    echo "La ruta completa del archivo es: $FILE_PATH"
else
    echo "El archivo $FILE_NAME no se encontró."
    exit 1
fi

# Ejecutar docker-compose para levantar los contenedores en segundo plano
docker-compose -f "$FILE_PATH" up -d

# Opcionalmente, puedes verificar que los contenedores están corriendo
docker-compose -f "$FILE_PATH" ps
	
