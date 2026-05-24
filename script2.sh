#!/bin/bash

# $1, $2... son los argumentos que le pasas al script
# $0 es el nombre del script
# $# es cuántos argumentos recibió
# $@ es todos los argumentos juntos

echo "Nombre del script: $0"
echo "Primer argumento: $1"
echo "Segundo argumento: $2"
echo "Total de argumentos: $#"
echo "Todos: $@"
