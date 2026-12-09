# 🐧 SI-DAM — Chuleta Rápida de Bash (Bloques 1–5 + Examen 1.ª evaluación)

Apuntes resumidos de comandos Linux, scripting en Bash, bucles/contadores, gestión de usuarios/permisos, búsqueda de archivos, flujo de trabajo con Git y la resolución del examen de la 1.ª evaluación.

---

## 📑 Índice
1. [Crear y ejecutar scripts](#1-crear-y-ejecutar-scripts)
2. [Bucles, aritmética y contadores](#2-bucles-aritmética-y-contadores)
3. [Plantillas de ejercicios tipo (Ej. 15–24)](#3-plantillas-de-ejercicios-tipo-ej-1524)
4. [Comandos del día a día](#4-comandos-del-día-a-día)
5. [Usuarios, grupos y permisos (`chmod` / `chown`)](#5-usuarios-grupos-y-permisos-chmod--chown)
6. [Errores típicos (Solución rápida)](#6-errores-típicos-solución-rápida)
7. [Buscar, filtrar y tuberías (`|`)](#7-buscar-filtrar-y-tuberías-)
8. [Día del examen: Git y Markdown](#8-día-del-examen-git-y-markdown)
9. [Práctica Tech Solutions: usuarios, grupos y permisos](#9-práctica-tech-solutions-usuarios-grupos-y-permisos)
10. [Examen 1.ª evaluación (3-dic-2026): así fue y cómo se resuelve](#10-examen-1ª-evaluación-3-dic-2026-así-fue-y-cómo-se-resuelve)
11. [Plantillas extra para scripts](#11-plantillas-extra-para-scripts-por-si-el-examen-cambia)

---

## 1. Crear y ejecutar scripts

1. **Crear:** `nano script.sh` → primera línea obligatoria: `#!/bin/bash`
2. **Guardar y salir:** `Ctrl+O`, `Enter`, `Ctrl+X` *(Cortar: `Ctrl+K` · Pegar: `Ctrl+U`)*
3. **Permisos:** `chmod u+x script.sh`
4. **Ejecutar:** `./script.sh arg1 arg2` *(o sin permisos: `bash script.sh`)*

### Variables y parámetros
* **Asignar:** `var="valor"` *(sin espacios alrededor del `=`)*.
* **Usar:** `"$var"` *(comillas dobles sustituyen variables; simples `'...'` no)*.
* **Valores con espacios:** pásalos entre comillas → `./script.sh "Ana María" 22`.

| Símbolo | Contiene |
| :--- | :--- |
| `$0` | Nombre del script |
| `$1`, `$2`... | Cada parámetro por orden |
| `$#` | Número total de parámetros |
| `$@` | Todos los parámetros |

### Condicional `if` y operadores

```bash
if [ condición ]; then
    ...
elif [ otra ]; then
    ...
else
    ...
fi
```

> **Regla de oro:** deja espacio después de `[` y antes de `]`, y pon las variables siempre entre comillas (`"$1"`). Usa `exit 1` para error y `exit 0` para éxito (pon las comprobaciones de error primero).

| Tipo | Operadores |
| :--- | :--- |
| **Números** | `-eq` (`=`) · `-ne` (`≠`) · `-gt` (`>`) · `-lt` (`<`) · `-ge` (`≥`) · `-le` (`≤`) |
| **Archivos** | `-e` (existe) · `-f` (archivo normal) · `-d` (directorio) · `-r` (lectura) · `-w` (escritura) · `-x` (ejecución) |
| **Textos** | `=` (igual) · `!=` (distinto) · `-z "$x"` (vacío) · `-n "$x"` (no vacío) |
| **Lógica** | `!` (negación: `[ ! -d "$1" ]`) · `&&` (Y) · `||` (O) |

---

## 2. Bucles, aritmética y contadores

### Operaciones matemáticas (`$(( ... ))`)
En Bash no puedes hacer `contador = contador + 1` directamente; debes usar **doble paréntesis**:
* **Sumar 1 (incrementar):** `contador=$((contador + 1))` o `((contador++))`
* **Restar 1 (decrementar):** `contador=$((contador - 1))` o `((contador--))`
* **Otras operaciones:** `suma=$((a + b))` · `resto=$((a % b))`

### Contador de elementos con bucle `for` *(ej. contar archivos en una carpeta)*
```bash
#!/bin/bash
contador=0

for elemento in "$1"/*; do
    if [ -f "$elemento" ]; then
        contador=$((contador + 1))
    fi
done

echo "Total de archivos encontrados: $contador"
```
> **Truco:** si quieres contar lo que te pasan por parámetros, usa `for param in "$@"; do ... done`.

### Cuenta adelante y cuenta atrás con bucle `while`
```bash
#!/bin/bash
# Cuenta adelante desde 1 hasta $1
i=1
while [ "$i" -le "$1" ]; do
    echo "Número: $i"
    i=$((i + 1))
done

# Cuenta atrás desde $1 hasta 1
i="$1"
while [ "$i" -ge 1 ]; do
    echo "Quedan: $i"
    i=$((i - 1))
done
```

---

## 3. Plantillas de ejercicios tipo (Ej. 15–24)

### Validar parámetros y rutas *(base para Ej. 17, 21, 22 y 23)*
```bash
#!/bin/bash
if [ "$#" -ne 2 ]; then echo "Uso: $0 <arg1> <arg2>"; exit 1; fi
if [ ! -f "$1" ]; then echo "Error: $1 no es un archivo"; exit 1; fi
if [ ! -d "$2" ]; then echo "Error: $2 no es un directorio"; exit 1; fi
```

### Comparar números y signo *(Ej. 18 y 20)*
```bash
if [ "$1" -eq "$2" ]; then
    echo "Son iguales"
elif [ "$1" -gt "$2" ]; then
    echo "$1 es mayor"
else
    echo "$1 es menor"
fi
```

### Tipo de ruta y permiso de ejecución *(Ej. 19 y 22)*
```bash
if [ -d "$1" ]; then
    echo "Directorio existente"
elif [ -f "$1" ]; then
    echo "Archivo existente"
else
    echo "No existe"
fi

# Comprobar ejecución:
if [ -x "$1" ]; then echo "Ejecutable"; fi
```

### Añadir texto y copiar archivos *(Ej. 21, 23 y 24)*
```bash
echo "$2" >> "$1"          # Añade al final (comprobar antes -f "$1")
cp "$1" "$2" && echo "OK"  # Copia archivo $1 en directorio $2

# Parámetro opcional $3 (Ej. 24):
if [ -n "$3" ] && [ -f "$1/$3" ]; then
    cp "$1/$3" "$2"
fi
```

---

## 4. Comandos del día a día

* **Navegar y ver:**
  * `pwd` → ruta actual
  * `ls -la` → lista archivos (incluidos ocultos) con detalles
  * `cat archivo` → muestra el contenido
  * `tree` → estructura en árbol *(instalar con `sudo apt install tree`)*
  * `man comando` → manual *(salir con `q`)*
  * `history` → historial de comandos · `clear` (`Ctrl+L`) → limpiar pantalla
* **Moverse:**
  * `cd carpeta` (entrar) · `cd ..` (subir) · `cd` o `cd ~` (ir al home) · `cd -` (volver al anterior)
* **Crear y escribir:**
  * `mkdir -p ruta/subruta` → crea directorios y sus padres
  * `touch a.txt b.txt` → crea archivos vacíos
  * `echo "texto" > f.txt` → crea o **sobrescribe**
  * `echo "texto" >> f.txt` → **añade** al final
  * `$(comando)` → inserta resultado de comando *(ej. `echo "Hoy es $(date)" >> f.txt`)*
* **Copiar, mover y borrar:**
  * `cp origen destino` → copia *(quedan 2 archivos independientes)*
  * `mv origen destino` → mueve o renombra *(solo queda 1 archivo)*
  * `rm archivo` → borra archivo *(sin papelera)*
  * `rmdir carpeta` → borra directorio **vacío**
  * `rm -r carpeta` → borra directorio **con todo su contenido** *(¡cuidado!)*

---

## 5. Usuarios, grupos y permisos (`chmod` / `chown`)

### Gestión de usuarios *(requiere `sudo`)*
* **Crear usuario:**
  * `sudo adduser usuario` → interactivo, crea `/home/usuario` y pide contraseña *(recomendado en Ubuntu/Debian)*.
  * `sudo useradd -m -s /bin/bash usuario` → manual (`-m` crea `/home`, `-s` asigna shell).
* **Contraseña y estado:** `sudo passwd usuario` *(cambiar contraseña)* · `sudo passwd -l usuario` *(bloquear)* · `sudo passwd -u usuario` *(desbloquear)*.
* **Modificar usuario (`usermod`):**
  * `sudo usermod -aG grupo usuario` → **añade** el usuario a un grupo secundario *(¡no olvides `-a` o perderá los demás grupos!)*.
  * `sudo usermod -g grupo usuario` → cambia su **grupo principal**.
  * `sudo usermod -l nuevo_nombre usuario` → cambia el nombre de login.
* **Eliminar usuario:**
  * `sudo deluser usuario` o `sudo userdel usuario` → borra solo el usuario.
  * `sudo deluser --remove-home usuario` o `sudo userdel -r usuario` → borra usuario **y su carpeta `/home`**.

### Gestión de grupos *(requiere `sudo`)*
* **Crear grupo:** `sudo groupadd nombre_grupo` *(o `sudo addgroup nombre_grupo`)*.
* **Añadir / quitar miembro:** `sudo gpasswd -a usuario grupo` *(añadir)* · `sudo gpasswd -d usuario grupo` *(quitar)*.
* **Administrador («jefe») de grupo:**
  * `sudo gpasswd -A usuario grupo` → nombra administrador del grupo *(permite al usuario ejecutar `gpasswd -a` y `gpasswd -d` en ese grupo **sin necesitar `sudo`**; acepta varios separados por comas: `u1,u2`)*.
* **Renombrar / borrar grupo:** `sudo groupmod -n nuevo viejo` · `sudo groupdel nombre_grupo` *(falla si es el grupo principal de algún usuario)*.

### Consultar información y archivos clave
* **Comandos rápidos:** `whoami` *(mi usuario)* · `id usuario` *(UID, GID y grupos)* · `groups usuario` *(grupos del usuario)* · `su - usuario` *(cambiar de sesión de usuario)*.
* **Archivos del sistema:**
  * `/etc/passwd` → lista de usuarios (`nombre:x:UID:GID:info:home:shell`).
  * `/etc/shadow` → contraseñas cifradas *(solo lectura `root`)*.
  * `/etc/group` → lista de grupos y sus miembros.
  * `/etc/gshadow` → contraseñas y administradores de grupo *(solo lectura `root`)*.

### Permisos (`chmod`) y propietario (`chown`)

```text
-rwxr-xr--
│└┬┘└┬┘└┬┘
│ │  │  └─ otros (o)
│ │  └──── grupo (g)
│ └─────── propietario (u)
└───────── tipo (- archivo, d directorio)
```

**Valores:** `r` = 4 · `w` = 2 · `x` = 1 · `-` = 0 *(se suman por bloque)*.

* **Modo numérico:**
  * `chmod 754 f.sh` → `rwxr-xr--`
  * `chmod 755 f.sh` → `rwxr-xr-x`
  * `chmod 644 f.txt` → `rw-r--r--`
* **Modo simbólico:**
  * `chmod u+x f.sh` · `chmod g-w f.sh` · `chmod o+r f.sh` · `chmod u=rwx,g=rx,o=r f.sh`
* **Cambiar dueño y grupo (`chown` / `chgrp`):**
  * `sudo chown usuario archivo` → cambia el propietario.
  * `sudo chown usuario:grupo archivo` → cambia propietario **y grupo** a la vez *(añade `-R` para carpetas recursivas)*.
  * `sudo chgrp grupo archivo` → cambia solo el grupo.

---

## 6. Errores típicos (Solución rápida)

| Error / Síntoma | Causa | Solución |
| :--- | :--- | :--- |
| `Permission denied` | Falta permiso `x` o privilegios `root` | `chmod u+x script.sh` o usa `sudo` |
| `command not found` | Olvidaste `./` al ejecutar | `./script.sh` |
| `[: missing ]` | Faltan espacios dentro de `[ ]` | `[ "$1" -eq 3 ]` |
| `unary operator expected` | Variable vacía sin comillas | `"$1"` |
| `integer expression expected` | Comparas texto con `-eq`/`-gt` | Revisa el dato pasado |
| `var: command not found` | Espacios alrededor del `=` | `var=valor` |
| `Directory not empty` | `rmdir` en carpeta con archivos | Vacíala o usa `rm -r` |
| El archivo pierde contenido | Usaste `>` en vez de `>>` | Usa `>>` para añadir |
| Usuario pierde sus grupos | Usaste `usermod -G` sin `-a` | Usa siempre `usermod -aG grupo usuario` |

---

## 7. Buscar, filtrar y tuberías (`|`)

* **`find` (buscar archivos):**
  * `find . -type f` → solo archivos normales
  * `find . -type d` → solo directorios
  * `find . -name "*.txt"` → nombre acabado en `.txt` *(sensible a mayúsculas)*
  * `find . -iname "*.txt"` → ignora mayúsculas/minúsculas
* **`grep` (buscar texto):**
  * `grep "palabra" archivo` → líneas que coinciden
  * Opciones: `-i` (ignorar mayúsculas) · `-n` (nº de línea) · `-c` (contar líneas) · `-v` (invertir: las que **NO** coinciden) · `-r` (recursivo en carpeta)
* **Contar y recortar:**
  * `wc -l archivo` → nº de líneas *(solo el número: `wc -l < archivo`)*
  * `head -n 3 archivo` → 3 primeras líneas · `tail -n 3 archivo` → 3 últimas
* **Tuberías (`|`):**
  ```bash
  grep -i "bash" notas.txt | wc -l    # Cuántas líneas mencionan bash
  find . -name "*.txt" | wc -l        # Cuántos archivos .txt hay
  ```

---

## 8. Día del examen: Git y Markdown

> 📌 El examen real (3-dic-2026) tuvo otra estructura (`examen_primer_trimestre/bloque_ii` y `bloque_iii`): mira la [sección 10](#10-examen-1ª-evaluación-3-dic-2026-así-fue-y-cómo-se-resuelve). Este checklist es de los escenarios de práctica.

### Checklist rápido (escenarios de práctica)
1. Ejecuta el script de inicialización (`./inicializar_escenario1.sh` o `2`).
2. Crea la estructura exacta de golpe:
   ```bash
   mkdir -p examen-bash/ejercicio{1,2,3,4}
   touch examen-bash/ejercicio{1,2}/comandos.md examen-bash/ejercicio{3,4}/pruebas.md
   touch examen-bash/ejercicio3/comprobar.sh examen-bash/ejercicio4/inventario.sh
   chmod +x examen-bash/ejercicio3/comprobar.sh examen-bash/ejercicio4/inventario.sh
   tree examen-bash
   ```
3. Prueba cada script con casos válidos, errores y sin parámetros.
4. Haz `add`, `commit` y `push` tras **cada ejercicio** y comprueba en GitHub que todo se ha subido antes de cambiar de escenario *(al cambiar se pierden los archivos)*.

### Git esencial
```bash
# Identificarse (una vez por entorno)
git config --global user.name "Tu Nombre"
git config --global user.email "tu@email.com"

# Flujo habitual
git clone <url-del-repo>
git status
git add .
git commit -m "Ejercicio X completado"
git push
```
> **Nota:** GitHub requiere un **Personal Access Token (PAT)** en lugar de contraseña para hacer `git push`.

### Formato de entregas `.md`
* **`comandos.md`:** cada apartado con su comando y una breve explicación de qué hace.
* **`pruebas.md`:** cada prueba ejecutada junto con la salida real copiada de la terminal.

---

## 9. Práctica Tech Solutions: usuarios, grupos y permisos

**Alumno:** Martín Gorlat Mata · **Ciclo:** DAM

### 9.1 Objetivo
Crear en Linux la estructura de la empresa Tech Solutions con sus usuarios, grupos, carpetas y permisos, comprobar que funciona y resolver tres incidencias **sin modificar la estructura de directorios**. Comandos empleados: `groupadd`, `useradd`, `chmod`, `chown`, `usermod` y `sudo su` para las pruebas. Todo se deja en un script para poder recrearlo rápidamente.

### 9.2 Usuarios y grupos

| Usuario | Grupo (departamento) | Jefe de departamento |
| :--- | :--- | :--- |
| `ana` | desarrollo | Sí |
| `carlos` | desarrollo | No |
| `lucia` | diseno | Sí |
| `pablo` | diseno | No |
| `marta` | administracion | Sí |

Se crean tres grupos (`desarrollo`, `diseno`, `administracion`). Cada usuario se crea con `-m` (crea `/home`) y `-g` (lo añade directamente a su grupo). Los nombres no llevan tildes ni eñes.

### 9.3 Estructura de directorios

```text
/techsolutions
├── normas.txt
├── desarrollo/
│   └── informe.txt
├── diseno/
│   └── informe.txt
├── administracion/
│   └── informe.txt
└── compartido/
    └── informe.txt
```

### 9.4 Propietarios y permisos

| Elemento | Propietario:grupo | Permisos | Motivo |
| :--- | :--- | :--- | :--- |
| `/techsolutions` | `root:root` | 755 | Todos pueden entrar a la carpeta raíz. |
| `desarrollo/` | `ana:desarrollo` | 770 | Propietario todo; grupo entra, consulta, crea y modifica; resto nada. |
| `diseno/` | `lucia:diseno` | 770 | Igual, con el jefe de diseño. |
| `administracion/` | `marta:administracion` | 770 | Igual, con el jefe de administración. |
| `compartido/` | `root:root` | 755 | Todos entran y consultan; solo root crea o elimina. |
| `normas.txt` | `root:root` | 644 | Todos leen; solo el propietario modifica; nadie ejecuta. |
| `informe.txt` (departamentos) | jefe:grupo del departamento | 640 | Propietario lee y modifica; grupo solo lee; resto nada. |
| `compartido/informe.txt` | `root:root` | 644 | Debe poder consultarlo cualquier usuario (carpeta compartida). |

### 9.5 Script de creación

```bash
#!/bin/bash
# Ejecutar como root: sudo bash techsolutions.sh

# --- Grupos ---
groupadd desarrollo
groupadd diseno
groupadd administracion

# --- Usuarios (-m crea /home, -g asigna el grupo) ---
useradd -m -g desarrollo ana
useradd -m -g desarrollo carlos
useradd -m -g diseno lucia
useradd -m -g diseno pablo
useradd -m -g administracion marta

# --- Estructura de directorios ---
mkdir -p /techsolutions/{desarrollo,diseno,administracion,compartido}

# --- Contenido de los ficheros ---
cd /techsolutions
echo "Todos los empleados de Tech Solutions deben respetar las normas de seguridad." > normas.txt
echo "Este es el informe del departamento desarrollo." > desarrollo/informe.txt
echo "Este es el informe del departamento diseno." > diseno/informe.txt
echo "Este es el informe del departamento administracion." > administracion/informe.txt
echo "Este es el informe de la carpeta compartida." > compartido/informe.txt

# --- Propietarios ---
chown root:root /techsolutions normas.txt compartido compartido/informe.txt
chown ana:desarrollo desarrollo desarrollo/informe.txt
chown lucia:diseno diseno diseno/informe.txt
chown marta:administracion administracion administracion/informe.txt

# --- Permisos ---
chmod 755 /techsolutions compartido
chmod 770 desarrollo diseno administracion
chmod 644 normas.txt compartido/informe.txt
chmod 640 desarrollo/informe.txt diseno/informe.txt administracion/informe.txt

ls -lR /techsolutions
```

### 9.6 Verificación

Cada prueba se hace entrando como el usuario con `sudo su - usuario` (o con `sudo su - usuario -c "comando"`) y ejecutando el comando indicado.

| Prueba | Comando | Resultado esperado |
| :--- | :--- | :--- |
| Ana accede a desarrollo | `cd /techsolutions/desarrollo` | Permitido |
| Carlos crea un archivo en desarrollo | `touch /techsolutions/desarrollo/prueba.txt` | Permitido |
| Lucia accede a desarrollo | `cd /techsolutions/desarrollo` | Denegado (`Permission denied`) |
| Pablo accede a diseno | `cd /techsolutions/diseno` | Permitido |
| Marta accede a administracion | `cd /techsolutions/administracion` | Permitido |
| Carlos accede a administracion | `cd /techsolutions/administracion` | Denegado (770, no es de ese grupo) |
| Lucia modifica normas.txt | `echo x >> /techsolutions/normas.txt` | Denegado (solo lectura) |

### 9.7 Retos

**Reto 1. Carlos colabora con diseño sin dejar desarrollo.** Se añade como grupo secundario. La opción `-a` es imprescindible: sin ella, `-G` sustituiría sus grupos actuales.

```bash
sudo usermod -aG diseno carlos
id carlos    # debe mostrar desarrollo (principal) y diseno
```

**Reto 2. Empleados que modifican archivos usando `sudo`.** Con `sudo` el usuario actúa como root, y root ignora los permisos de archivo, por eso los empleados podían modificar ficheros. Los permisos por sí solos no lo evitan: hay que revisar y retirar el acceso a `sudo` a los empleados, y opcionalmente proteger los ficheros críticos.

```bash
# Revisar sudoers (siempre con visudo) y qué pueden hacer con sudo
sudo visudo -c
sudo cat /etc/sudoers
sudo -l -U ana
getent group sudo    # (en Red Hat/CentOS: getent group wheel)
sudo grep -r "ana\|carlos\|lucia\|pablo\|marta" /etc/sudoers /etc/sudoers.d/

# Quitar a los empleados del grupo sudo
sudo gpasswd -d ana sudo
sudo gpasswd -d carlos sudo
sudo gpasswd -d lucia sudo
sudo gpasswd -d pablo sudo
sudo gpasswd -d marta sudo

# Opcional: proteger normas.txt incluso frente a root (atributo inmutable)
sudo chattr +i /techsolutions/normas.txt
```

**Reto 3. Desarrollo puede editar `informe.txt` (Ana o Carlos), solo ellos.** El fichero ya pertenece al grupo desarrollo. Basta con dar escritura al grupo y mantener al resto sin permisos.

```bash
sudo chmod 660 /techsolutions/desarrollo/informe.txt   # propietario y grupo: leer/escribir; resto: nada
sudo chmod g+s /techsolutions/desarrollo               # opcional: lo nuevo hereda el grupo desarrollo
ls -l /techsolutions/desarrollo/informe.txt            # -rw-rw---- ana desarrollo
```

### 9.8 Conclusión
Con grupos por departamento, propietario igual al jefe y permisos 770/755/644/640 se cumplen todos los requisitos de acceso. Las incidencias se resuelven con grupos secundarios (`usermod -aG`), retirando los privilegios de `sudo` a los empleados y ajustando los permisos de grupo del informe de desarrollo, sin tocar la estructura de directorios.

---

## 10. Examen 1.ª evaluación (3-dic-2026): así fue y cómo se resuelve

**Formato:** 2 h 30 min (11:30–14:00). Solo vale lo del repo de GitHub + `man`. La parte de ordenador es en **Killercoda** y se entrega en el repo dentro de `examen_primer_trimestre/`. Lo entregado tarde **no cuenta**.

| Bloque | Qué es | Puntos | Dónde se entrega |
|---|---|---|---|
| I | Sistemas de numeración (en **papel**, se entrega antes de empezar el ordenador) | 2 | papel |
| II | Bash básico y scripts (`preparar_entorno.sh` y `consultar_incidencias.sh`) | 4 | `examen_primer_trimestre/bloque_ii/` |
| III | Permisos y usuarios (`configurar_servidor.sh` + `comprobaciones.md`) | 4 | `examen_primer_trimestre/bloque_iii/` |

> Si aprobaste el parcial de bash del mes pasado, el bloque II se puede sustituir proporcionalmente (10 → 4 puntos, 7,5 → 3, 5 → 2). Si lo haces igualmente, **solo cuenta la nota nueva**.

> ⚠️ **Fallos que vi en mi entrega y hay que evitar:** (1) la carpeta debe llamarse exactamente `examen_primer_trimestre` con `bloque_ii` y `bloque_iii` como **subcarpetas hermanas** (yo metí `bloque_iii` dentro de `bloque_ii`); (2) no uses `:` en nombres de archivo (`configurar:servidor.sh` ✗ → `configurar_servidor.sh` ✓); (3) copia el texto **exacto** del enunciado (`Revision del equipo 01`, con "equipo" en minúscula); (4) `registro.txt` va dentro de `temporal/`, no de `pendientes/`; (5) el script tiene que hacerlo **todo solo**, sin comandos manuales aparte; (6) cada script empieza con `#!/bin/bash`.

---

### 10.1 Bloque II — Ejercicio 1: `preparar_entorno.sh`

**Pide:** crear `~/mantenimiento/` con `pendientes/` (equipo01, 02, 03 `.txt`), `resueltas/`, `copias/` y `temporal/`; escribir el texto en cada archivo; copiar, mover, renombrar, crear `registro.txt` en `temporal/` y borrar `temporal/`; y al final mostrar el `ls` detallado de `pendientes`, el contenido de `equipo02.txt` (ya en `resueltas`) y el árbol de `mantenimiento`.

```bash
#!/bin/bash
# preparar_entorno.sh

# instalo tree por si no lo tengo
apt install tree -y

# me voy a mi carpeta personal y creo las carpetas
cd ~
mkdir mantenimiento
cd mantenimiento
mkdir pendientes
mkdir resueltas
mkdir copias
mkdir temporal

# creo los archivos con su texto (> la primera vez y >> para añadir mas lineas)
cd pendientes
echo "Revision del equipo 01" > equipo01.txt
echo "ERROR de conexion" >> equipo01.txt
echo "Pendiente de reparacion" >> equipo01.txt

echo "Revision del equipo 02" > equipo02.txt
echo "ERROR de almacenamiento" >> equipo02.txt
echo "Incidencia solucionada" >> equipo02.txt

echo "Revision del equipo 03" > equipo03.txt
echo "Funcionamiento correcto" >> equipo03.txt

# vuelvo a mantenimiento
cd ..

# copio equipo01 a copias
cp pendientes/equipo01.txt copias

# muevo equipo02 a resueltas
mv pendientes/equipo02.txt resueltas

# cambio el nombre de equipo03
mv pendientes/equipo03.txt pendientes/equipo03_revisado.txt

# creo registro.txt vacio en temporal
touch temporal/registro.txt

# borro temporal con todo lo que tiene dentro
rm -r temporal

# ahora lo que piden que se vea al final
echo "--- Archivos de pendientes ---"
ls -l pendientes

echo "--- Contenido de equipo02.txt ---"
cat resueltas/equipo02.txt

echo "--- Estructura final ---"
cd ~
tree mantenimiento
```

**Cómo se lanza:**
```bash
nano preparar_entorno.sh     # pegar, Ctrl+O, Enter, Ctrl+X
chmod +x preparar_entorno.sh
./preparar_entorno.sh
```
> Si lo ejecutas dos veces, el `mkdir` falla porque ya existe: borra antes con `rm -r ~/mantenimiento`.

---

### 10.2 Bloque II — Ejercicio 2: `consultar_incidencias.sh`

**Pide:** recibir **2 parámetros** (fichero y palabra). Comprobar que son exactamente 2 y que el primero es un fichero que existe (si no, error y `exit`). Si todo bien, mostrar: nombre del fichero, nº de líneas, primera línea, última línea, las líneas que tienen la palabra y cuántas son.

```bash
#!/bin/bash
# consultar_incidencias.sh

# compruebo que hay 2 parametros justos
if [ $# -ne 2 ]; then
    echo "Error: tienes que poner 2 parametros (fichero y palabra)"
    exit 1
fi

# compruebo que el primer parametro es un fichero que existe
if [ ! -f "$1" ]; then
    echo "Error: $1 no es un fichero o no existe"
    exit 1
fi

# si llega aqui es que esta todo bien
echo "Nombre del fichero: $1"

echo "Numero de lineas:"
wc -l < "$1"

echo "Primera linea:"
head -n 1 "$1"

echo "Ultima linea:"
tail -n 1 "$1"

echo "Lineas que tienen la palabra $2:"
grep "$2" "$1"

echo "Cuantas lineas tienen la palabra $2:"
grep -c "$2" "$1"
```

**Pruebas (hacer las 4 y guardar captura/salida):**
```bash
./consultar_incidencias.sh                                  # sin parametros -> error
./consultar_incidencias.sh equipo01.txt                     # 1 parametro -> error
./consultar_incidencias.sh equipo01.txt ERROR otra          # 3 parametros -> error
./consultar_incidencias.sh noexiste.txt ERROR               # fichero que no existe -> error
./consultar_incidencias.sh ~/mantenimiento/copias/equipo01.txt ERROR   # todo bien
```
> `grep "$2"` distingue mayúsculas; si quieres que no, `grep -i`.
> Truco de la tubería para el contador: `grep "$2" "$1" | wc -l` también vale.

---

### 10.3 Bloque III — `configurar_servidor.sh` (ejercicios 1, 2 y 3)

**Datos del enunciado**

| Usuario | Grupo principal | Shell inicial |
|---|---|---|
| lucia | redactores | /bin/bash |
| marcos | redactores | /bin/bash |
| nora | revisores | /bin/bash |
| pablo | revisores | /bin/sh *(luego se cambia a /bin/bash)* |

| Archivo o directorio | Propietario | Grupo | Permisos pedidos | Número |
|---|---|---|---|---|
| `/srv/editorial/` | root | root | dueño todo; grupo y resto listar y acceder (`r-x`) | **755** |
| `borradores/` | lucia | redactores | dueño y grupo todo; resto nada | **770** |
| `ideas.txt` | lucia | redactores | dueño y grupo leer/escribir; resto nada | **660** |
| `entregas/` | marcos | revisores | dueño todo; grupo listar y acceder; resto nada | **750** |
| `articulo.txt` | marcos | revisores | dueño leer/modificar; grupo solo leer; resto nada | **640** |
| `normas.txt` | root | root | dueño leer/modificar; grupo y resto solo leer | **644** |

```bash
#!/bin/bash
# configurar_servidor.sh
# se ejecuta como root: bash configurar_servidor.sh

# ==============================
# EJERCICIO 1: grupos y usuarios
# ==============================

# creo los grupos
groupadd redactores
groupadd revisores

# creo los usuarios (-m para que tengan su carpeta, -g grupo principal, -s shell)
useradd -m -g redactores -s /bin/bash lucia
useradd -m -g redactores -s /bin/bash marcos
useradd -m -g revisores -s /bin/bash nora
useradd -m -g revisores -s /bin/sh pablo

# añado a nora al grupo redactores sin quitarle el suyo (con la -a !!)
usermod -aG redactores nora

# cambio la shell de pablo a bash
usermod -s /bin/bash pablo

# enseño la info para ver que esta bien
echo "--- Usuarios ---"
id lucia
id marcos
id nora
id pablo
grep -E "lucia|marcos|nora|pablo" /etc/passwd
echo "--- Carpetas personales ---"
ls /home

# ==============================
# EJERCICIO 2: carpetas y archivos
# ==============================

# creo las carpetas
mkdir /srv/editorial
mkdir /srv/editorial/borradores
mkdir /srv/editorial/entregas

# creo los archivos con una linea de texto cada uno
echo "Aqui van las ideas para los articulos" > /srv/editorial/borradores/ideas.txt
echo "Este es el articulo para entregar" > /srv/editorial/entregas/articulo.txt
echo "Normas de la editorial: respetar los plazos" > /srv/editorial/normas.txt

# pongo propietarios y grupos
chown root:root /srv/editorial
chown lucia:redactores /srv/editorial/borradores
chown lucia:redactores /srv/editorial/borradores/ideas.txt
chown marcos:revisores /srv/editorial/entregas
chown marcos:revisores /srv/editorial/entregas/articulo.txt
chown root:root /srv/editorial/normas.txt

# ==============================
# EJERCICIO 3: permisos
# ==============================

chmod 755 /srv/editorial
chmod 770 /srv/editorial/borradores
chmod 660 /srv/editorial/borradores/ideas.txt
chmod 750 /srv/editorial/entregas
chmod 640 /srv/editorial/entregas/articulo.txt
chmod 644 /srv/editorial/normas.txt

# miro como ha quedado todo
ls -lR /srv/editorial
```

> Si el script se vuelve a lanzar, fallarán `groupadd`/`useradd`/`mkdir` porque ya existen. Para repetir pruebas en un entorno limpio: `userdel -r lucia` (y así con cada usuario), `groupdel redactores`, `rm -r /srv/editorial`.

---

### 10.4 Bloque III — Ejercicio 4: comprobaciones (`comprobaciones.md`)

Se entra como cada usuario con `su - usuario -c "comando"` (o `su - usuario` y escribir el comando). Hay que documentar **comando + resultado + justificación**, con capturas.

| Usuario | Operación | Comando | Resultado esperado | Justificación |
|---|---|---|---|---|
| lucia | Leer `articulo.txt` | `su - lucia -c "cat /srv/editorial/entregas/articulo.txt"` | ❌ **Permission denied** | Lucia no es de `revisores`, es "resto" y `entregas/` es 750 (resto sin permisos) |
| marcos | Añadir línea a `articulo.txt` | `su - marcos -c "echo 'linea nueva' >> /srv/editorial/entregas/articulo.txt"` | ✅ Permitido | Marcos es el propietario y tiene `rw-` (640) |
| nora | Añadir línea a `ideas.txt` | `su - nora -c "echo 'idea de nora' >> /srv/editorial/borradores/ideas.txt"` | ✅ Permitido | Nora está en `redactores` (secundario), el grupo tiene `rw-` en `ideas.txt` y `rwx` en `borradores/` |
| pablo | Leer `articulo.txt` | `su - pablo -c "cat /srv/editorial/entregas/articulo.txt"` | ✅ Permitido | Pablo es de `revisores`: el grupo tiene `r-x` en `entregas/` y `r--` en el archivo |
| pablo | Modificar `articulo.txt` | `su - pablo -c "echo 'cambio' >> /srv/editorial/entregas/articulo.txt"` | ❌ **Permission denied** | El grupo solo tiene lectura (`r--`), no escritura |
| lucia | Leer `normas.txt` | `su - lucia -c "cat /srv/editorial/normas.txt"` | ✅ Permitido | `normas.txt` es 644: el resto puede leer |

Plantilla de `comprobaciones.md`:

````markdown
# Comprobaciones - Bloque III

## 1. lucia lee articulo.txt
**Comando:**
```bash
su - lucia -c "cat /srv/editorial/entregas/articulo.txt"
```
**Resultado:** (pegar la salida real o captura)

**Justificación:** Lucia no pertenece a revisores y entregas/ no deja pasar al resto.

## 2. marcos añade una línea a articulo.txt
...
````
> Truco: tras cada prueba de escritura, comprueba que de verdad se escribió con `cat /srv/editorial/.../archivo.txt`.

---

### 10.5 Checklist del examen real

1. Crear en el repo: `mkdir -p examen_primer_trimestre/bloque_ii examen_primer_trimestre/bloque_iii`
2. Bloque I en papel → entregarlo **antes** de empezar con el ordenador.
3. Bloque II: crear los dos `.sh`, dar permisos con `chmod +x`, ejecutar y probar los casos válidos y los errores.
4. Bloque III: crear `configurar_servidor.sh`, ejecutarlo con `bash` como root, hacer las 6 comprobaciones y guardar `comprobaciones.md` con capturas.
5. `git add .` → `git commit -m "..."` → `git push` y **comprobar en GitHub** que está todo (capturas incluidas) **antes de las 14:00**.
6. Haz push a mitad del examen también (por si Killercoda se cierra y pierdes todo).

---

## 11. Plantillas extra para scripts (por si el examen cambia)

Todas con el mismo estilo sencillo: variables claras, comentarios y nada raro. Se cambian los nombres y ya está.

### 11.1 Esqueleto base (con las comprobaciones de siempre)
```bash
#!/bin/bash
# script con parametros

# miro que haya los parametros que piden (cambiar el 2 por los que sean)
if [ $# -ne 2 ]; then
    echo "Error: tienes que poner 2 parametros"
    exit 1
fi

# miro si es un fichero / carpeta (-f fichero, -d carpeta)
if [ ! -f "$1" ]; then
    echo "Error: $1 no es un fichero"
    exit 1
fi
if [ ! -d "$2" ]; then
    echo "Error: $2 no es una carpeta"
    exit 1
fi

echo "Todo bien"
```

### 11.2 Mostrar informacion de un fichero
```bash
#!/bin/bash
fichero=$1

echo "Nombre: $fichero"
echo "Lineas:"
wc -l < "$fichero"
echo "Palabras:"
wc -w < "$fichero"
echo "Caracteres:"
wc -c < "$fichero"
echo "Permisos y dueño:"
ls -l "$fichero"
echo "Las 3 primeras lineas:"
head -n 3 "$fichero"
echo "Las 3 ultimas lineas:"
tail -n 3 "$fichero"
```

### 11.3 Contar cosas de una carpeta (con bucle for)
```bash
#!/bin/bash
carpeta=$1
archivos=0
carpetas=0

for cosa in "$carpeta"/*; do
    if [ -f "$cosa" ]; then
        archivos=$((archivos + 1))
    elif [ -d "$cosa" ]; then
        carpetas=$((carpetas + 1))
    fi
done

echo "Archivos: $archivos"
echo "Carpetas: $carpetas"
```

### 11.4 Buscar archivos
```bash
#!/bin/bash
# $1 = carpeta donde buscar, $2 = extension (ej: txt)
echo "Archivos .$2 en $1:"
find "$1" -type f -name "*.$2"

echo "Cuantos hay:"
find "$1" -type f -name "*.$2" | wc -l

echo "Carpetas que hay:"
find "$1" -type d
```

### 11.5 Hacer copia de seguridad con la fecha
```bash
#!/bin/bash
# $1 = carpeta que quiero copiar
fecha=$(date +%Y-%m-%d)

mkdir -p ~/copias_seguridad
cp -r "$1" ~/copias_seguridad/copia_$fecha

echo "Copia hecha en ~/copias_seguridad/copia_$fecha"
ls ~/copias_seguridad
```

### 11.6 Comparar y decidir (if / elif / else)
```bash
#!/bin/bash
# $1 y $2 son numeros
if [ "$1" -gt "$2" ]; then
    echo "$1 es mayor que $2"
elif [ "$1" -lt "$2" ]; then
    echo "$1 es menor que $2"
else
    echo "Son iguales"
fi

# par o impar
resto=$(($1 % 2))
if [ $resto -eq 0 ]; then
    echo "$1 es par"
else
    echo "$1 es impar"
fi
```

### 11.7 Pedir datos al usuario (read) y menu (case)
```bash
#!/bin/bash
echo "Dime tu nombre:"
read nombre
echo "Hola $nombre"

echo "Elige: 1) fecha  2) quien soy  3) archivos"
read opcion
case $opcion in
    1) date ;;
    2) whoami ;;
    3) ls -l ;;
    *) echo "Opcion no valida" ;;
esac
```

### 11.8 Leer un fichero linea a linea y bucles con numeros
```bash
#!/bin/bash
# recorrer un fichero linea a linea
n=0
while read linea; do
    n=$((n + 1))
    echo "Linea $n: $linea"
done < "$1"

# contar del 1 al 5
for i in 1 2 3 4 5; do
    echo "Numero $i"
done

# contar con while
i=1
while [ $i -le 5 ]; do
    echo "Vuelta $i"
    i=$((i + 1))
done
```

### 11.9 Crear usuarios y grupos desde un script (variantes)
```bash
#!/bin/bash
# se ejecuta como root

# grupos
groupadd ventas
groupadd soporte

# usuario con home, grupo principal y shell
useradd -m -g ventas -s /bin/bash juan

# usuario con grupo principal y un grupo secundario a la vez
useradd -m -g ventas -G soporte -s /bin/bash maria

# añadir un usuario a otro grupo SIN quitarle los que tiene (la -a !!)
usermod -aG soporte juan

# cambiar el grupo principal / la shell / el nombre
usermod -g soporte juan
usermod -s /bin/sh juan
usermod -l juan2 juan

# poner contraseña sin que pregunte (usuario:contraseña)
echo "juan2:1234" | chpasswd

# bloquear / desbloquear usuario
passwd -l juan2
passwd -u juan2

# comprobar
id juan2
groups maria
grep "maria" /etc/passwd
grep "soporte" /etc/group
```

### 11.10 Borrar usuarios y grupos (para limpiar y repetir)
```bash
#!/bin/bash
userdel -r juan2        # borra usuario y su carpeta
userdel -r maria
groupdel ventas
groupdel soporte        # falla si es grupo principal de alguien
```

### 11.11 Carpetas, archivos y permisos (variantes)
```bash
#!/bin/bash
# crear varias carpetas de golpe (con las de dentro)
mkdir -p /srv/proyecto/{docs,codigo,backup}

# crear archivos con texto
echo "hola" > /srv/proyecto/docs/leeme.txt
touch /srv/proyecto/codigo/main.txt

# dueño y grupo (-R para todo lo de dentro)
chown ana:ventas /srv/proyecto/docs
chown -R ana:ventas /srv/proyecto/codigo
chgrp soporte /srv/proyecto/backup

# permisos en numero
chmod 755 /srv/proyecto
chmod 770 /srv/proyecto/docs
chmod 640 /srv/proyecto/docs/leeme.txt

# permisos con letras (u=dueño g=grupo o=resto a=todos)
chmod u+x script.sh
chmod g-w fichero.txt
chmod o-rwx fichero.txt
chmod u=rwx,g=rx,o= carpeta
chmod -R 750 /srv/proyecto/codigo

# la carpeta guarda el grupo en lo que se cree dentro
chmod g+s /srv/proyecto/codigo

# solo el dueño puede borrar sus archivos dentro de la carpeta
chmod +t /srv/proyecto/backup

ls -lR /srv/proyecto
```

### 11.12 Tabla de permisos rapida
| Quiero... | Número |
|---|---|
| Dueño todo, el resto lee y entra | `755` |
| Dueño y grupo todo, resto nada | `770` |
| Dueño todo, grupo lee y entra, resto nada | `750` |
| Dueño lee/escribe, grupo lee, resto nada | `640` |
| Dueño y grupo leen/escriben, resto nada | `660` |
| Todos leen, solo dueño escribe | `644` |
| Solo el dueño (todo) | `700` |
| Solo el dueño (lee/escribe) | `600` |

Carpeta: `r` = ver lo que hay dentro · `w` = crear/borrar dentro · `x` = poder entrar (`cd`). Sin `x` no entras aunque tengas `r`.

### 11.13 Probar como otro usuario
```bash
# un comando como ese usuario
su - lucia -c "cat /srv/editorial/normas.txt"
su - lucia -c "echo hola >> /srv/editorial/normas.txt"

# entrar como el usuario (y salir con exit)
su - lucia
whoami
exit

# ver el codigo de salida del ultimo comando (0 = bien, otro = fallo)
echo $?
```

### 11.14 Filtrar texto con tuberias
```bash
grep "ERROR" fichero.txt                    # lineas con ERROR
grep -i "error" fichero.txt                 # sin mirar mayusculas
grep -c "ERROR" fichero.txt                 # cuantas lineas
grep -v "ERROR" fichero.txt                 # las que NO lo tienen
grep -n "ERROR" fichero.txt                 # con el numero de linea
grep -r "ERROR" carpeta                     # en todos los archivos de la carpeta
sort fichero.txt                            # ordenar
sort fichero.txt | uniq                     # ordenar y quitar repetidas
cut -d: -f1 /etc/passwd                     # primera columna (separador :)
ls -l | wc -l                               # contar lo que hay en la carpeta
cat fichero.txt | head -n 2 | tail -n 1     # solo la linea 2
```

### 11.15 Comprimir, procesos y disco
```bash
tar -cvf copia.tar carpeta/        # empaquetar
tar -czvf copia.tar.gz carpeta/    # empaquetar y comprimir
tar -xvf copia.tar                 # desempaquetar
df -h                              # espacio en disco
du -sh carpeta                     # lo que ocupa una carpeta
ps aux | grep nombre               # buscar un proceso
date                               # fecha y hora
hostname                           # nombre del equipo
```
