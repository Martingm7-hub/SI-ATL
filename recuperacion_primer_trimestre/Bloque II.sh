nano organizar_empresa.sh
chmod u+x organizar_empresa.sh
cd empresa
mkdir archivo
cd ..
mv empresa/registros/enero empresa
cd empresa
cp -r documentos copias
cd documentos
mv instrucciones.txt procedimiento.txt
cd ..
rm -r temporal
find . -name "*.txt"
cd documentos
wc -l manual.txt
cd ..
cd registros
cd febrero
grep "ERROR" equipo01.txt
tail -n 2 equipo03.txt
cd ..
nano revisar_registro.sh
##!/bin/bash
# if [ $# -ne 2 ]; then
    # echo "Error: tienes que poner 2 parametros (fichero y palabra)"
    # exit 1
# fi

# if [ ! -f "$1" ]; then
    # echo "Error: $1 no es un fichero o no existe"
    # exit 1
# fi

# echo "Nombre del fichero: $1"

# echo "Numero de lineas:"
# wc -l < "$1"

# echo "Primera linea:"
# head -n 1 "$1"

# echo "Ultima linea:"
# tail -n 1 "$1"

# echo "Lineas que tienen la palabra $2:"
# grep "$2" "$1"

# echo "Cuantas lineas tienen la palabra $2:"
# grep -c "$2" "$1" " 

chmod u+x revisar_registro.sh
./revisar_registro.sh enero/equipo01.txt ERROR
