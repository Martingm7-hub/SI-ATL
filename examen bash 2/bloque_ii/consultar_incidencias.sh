#!/bin/bash
if [ -d "$1" ]; then
    echo "Directorio existente"
elif [ -f "$1" ]; then
    echo "Archivo existente"
else
    echo "No existe"
fi

grep -i "ERROR" equipo01.txt | wc -l
grep -i "ERROR" equipo01.txt 
head -n 1 equipo01.txt
