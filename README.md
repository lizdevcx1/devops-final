# Proyecto final DevOps - estudiante08

API de tareas en Python (Flask) con base de datos PostgreSQL, desplegada con Docker Compose en el droplet 178.128.14.98.

- API: http://178.128.14.98:8008/health
- Puerto publicado: 8008 (hacia el 5000 del contenedor)
- La base de datos (PostgreSQL 18) no publica puertos: solo la API se conecta a ella por la red interna de Docker.
- Los datos se guardan en el volumen `estudiante08_pgdata`.

## Contenido

- `docker-compose.yml`: servicios `db` (est08_db) y `api` (est08_api).
- `seguridad.sh`: Gitleaks, Semgrep, Syft, Trivy, Hadolint y la funcion `monitorear`.
- `reportes/`: resultados de las herramientas de seguridad.
- `monitoreo.log`: registros del monitoreo con fecha.

## Comandos usados, en orden

Conexion por SSH (desde mi computador):

    ssh estudiante08@178.128.14.98

Navegacion, carpetas y clonado del fork:

    mkdir -p ~/estudiante08   # crea la carpeta
    cd ~/estudiante08
    git clone https://github.com/lizdevcx1/devops-final.git
    cd devops-final
    ls -a   # todos los archivos dentro de la carpeta

Variables de entorno (el .env no se sube a GitHub):

    cp .env.example .env
    nano .env

Creacion del compose:

    nano docker-compose.yml

Despliegue y verificacion:

    docker compose up
    docker compose ps
    curl http://localhost:8008/health
    curl -X POST http://localhost:8008/tareas -H "Content-Type: application/json" -d '{"titulo":"Primera tarea"}'
    curl http://localhost:8008/tareas

Permisos y seguridad (cada herramienta por separado):

    nano seguridad.sh
    chmod +x seguridad.sh
    ./seguridad.sh gitleaks
    ./seguridad.sh semgrep
    ./seguridad.sh syft
    ./seguridad.sh trivy
    ./seguridad.sh hadolint
    ./seguridad.sh monitorear
    ls -lh reportes
    cat monitoreo.log

Git:

    git config user.name "user"
    git config user.email "name@example.com"
    git status
    git add docker-compose.yml
    git commit -m "Agrega docker-compose con servicios db y api"
    git add seguridad.sh
    git commit -m "Agrega seguridad.sh con herramientas DevSecOps y monitoreo"
    git push origin main
    git log --oneline --graph

## Reportes de seguridad

- Gitleaks: sin secretos en los 6 commits (`reportes/gitleaks.json`).
- Semgrep: 0 hallazgos con las reglas OWASP Top Ten (`reportes/semgrep.json`).
- Syft: SBOM de la imagen en formato CycloneDX (`reportes/sbom.json`).
- Trivy: vulnerabilidades HIGH y CRITICAL de la imagen (`reportes/trivy.txt`).
- Hadolint: sin observaciones en el Dockerfile (`reportes/hadolint.txt` vacio).

## Nota

El servidor es compartido y tiene poca memoria: al ejecutar todas las herramientas seguidas con el script completo, Syft y Semgrep eran terminados por falta de memoria. Por eso cada herramienta se ejecuto por separado, una a la vez (`./seguridad.sh gitleaks`, `./seguridad.sh semgrep`, etc.).
