#!/bin/bash

# Configuración
USUARIO="tecnicatura"
CLAVE="1234"
BASE_DATOS="sglabdb"
RUTA_DESTINO="~/SGLAB-Grupo5-TX/respaldos"
FECHA=$(date +%Y-%m-%d_%H-%M)
ARCHIVO="$RUTA_DESTINO/respaldo_$FECHA.sql"
ARCHIVO_COMPRIMIDO="$ARCHIVO.gz"

# Crear carpeta si no existe
mkdir -p "$RUTA_DESTINO"

# Realizar respaldo
mysqldump -u "$USUARIO" -p"$CLAVE" "$BASE_DATOS" > "$ARCHIVO"

#comprimir el respaldo
gzip "$ARCHIVO"

#elimino los respaldos antiguos que yo haya creado 7 dias para atras
find "$RUTA_DESTINO" -type f -name "*.gz" -mtime +7 -exec rm {} \;

echo "Respaldo comprimido completado: $ARCHIVO_COMPRIMIDO"
