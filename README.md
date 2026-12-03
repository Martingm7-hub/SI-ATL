# 🐧 SI-DAM — Chuleta Rápida de Bash (Bloques 1–5)

Apuntes resumidos de comandos Linux, scripting en Bash, bucles/contadores, gestión de usuarios/permisos, búsqueda de archivos y flujo de trabajo con Git.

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

### Checklist rápido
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
