mkdir mantenimiento
cd mantenimiento
mkdir pendientes resueltas copias temporal
apt install tree
cd pendientes
echo "Revision del Equipo 01" > equipo01.txt
echo "ERROR de Conexion" >> equipo01.txt
echo "Pendiente de Reparacion" >> equipo01.txt
echo "Revision del Equipo 02" > equipo02.txt
echo "ERROR de Almacenamiento" >> equipo02.txt
echo "Incidencia Solucionada" >> equipo02.txt
echo "Revison del Equipo 03" > equipo03.txt
echo "Funcionamiento Correcto" >> equipo03.txt
cd ..
cp pendientes/equipo01.txt copias
cd copias
ls
# equipo01.txtÇ
cd ..
mv pendientes/equipo02.txt resueltas
cd resueltas
ls
# equipo02.txt
cd ..
cd pendientes
mv equipo03.txt equipo03_revisado.txt
ls
# equipo03_revisado.txt
echo "" >> registro.txt
cd ..
rm -r temporal
ls
# copias  pendientes  resueltas
