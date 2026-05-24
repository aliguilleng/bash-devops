#!/bin/bash

AMBIENTE=$1

# Verificar que recibimos un argumento
if [ -z "$AMBIENTE" ]; then
    echo "Error: debes especificar un ambiente"
    echo "Uso: ./script3.sh [desarrollo|produccion]"
    exit 1                    # salir con error
fi

# Comparar strings
if [ "$AMBIENTE" == "produccion" ]; then
    echo "⚠️  Cuidado — estás en PRODUCCIÓN"
elif [ "$AMBIENTE" == "desarrollo" ]; then
    echo "✅ Ambiente de desarrollo — puedes experimentar"
else
    echo "❌ Ambiente desconocido: $AMBIENTE"
    exit 1
fi

echo "Continuando con el deploy en: $AMBIENTE"
