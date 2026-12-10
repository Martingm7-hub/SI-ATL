groupadd auditores
useradd -m -g auditores -s /bin/bash vera
usermod -aG soporte bruno
usermod -s /bin/bash lucas
cd srv/servicio/auditoria
chown vera:auditores auditoria
chown vera:auditores auditoria/revision.txt
cd ..
cd operaciones
chown lucas:soporte operaciones
chown lucas:soporte operaciones/turno.txt

