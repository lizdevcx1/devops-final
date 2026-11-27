#!/bin/bash
# seguridad.sh - DevSecOps y monitoreo del proyecto estudiante08
# Uso: ./seguridad.sh [gitleaks|semgrep|syft|trivy|hadolint|monitorear]
#      sin argumento: ejecuta todo
cd "$(dirname "$0")" || exit 1

IMAGEN="estudiante08-api:latest"
API_URL="http://localhost:8008/health"
mkdir -p reportes

herramienta() {
  command -v "$1" > /dev/null 2>&1 || { echo "[!] $1 no está instalado"; return 1; }
}

t_gitleaks() {
  echo "[1/5] Gitleaks: secretos en el repositorio"
  herramienta gitleaks && gitleaks detect --source . \
    --report-format json --report-path reportes/gitleaks.json || true
}

t_semgrep() {
  echo "[2/5] Semgrep: análisis estático del código"
  herramienta semgrep && semgrep --config p/owasp-top-ten --jobs 1 \
    --json -o reportes/semgrep.json app/ || true
}

t_syft() {
  echo "[3/5] Syft: inventario (SBOM) de la imagen"
  herramienta syft && syft "$IMAGEN" \
    -o cyclonedx-json=reportes/sbom.json || true
}

t_trivy() {
  echo "[4/5] Trivy: vulnerabilidades de la imagen"
  herramienta trivy && trivy image --severity HIGH,CRITICAL \
    -o reportes/trivy.txt "$IMAGEN" || true
}

t_hadolint() {
  echo "[5/5] Hadolint: buenas prácticas del Dockerfile"
  herramienta hadolint && hadolint Dockerfile > reportes/hadolint.txt || true
}

monitorear() {
  {
    echo "===== Monitoreo $(date '+%Y-%m-%d %H:%M:%S') ====="
    if curl -sf "$API_URL" > /dev/null; then
      echo "API: responde (OK)"
    else
      echo "API: NO responde"
    fi
    echo "--- Estado de los contenedores ---"
    docker compose ps
    echo "--- Últimos registros de la API ---"
    docker logs --tail 5 est08_api 2>&1
    echo
  } | tee -a monitoreo.log
}

case "$1" in
  gitleaks|semgrep|syft|trivy|hadolint) "t_$1" ;;
  monitorear) monitorear ;;
  "") t_gitleaks; t_semgrep; t_syft; t_trivy; t_hadolint; monitorear ;;
  *) echo "Uso: $0 [gitleaks|semgrep|syft|trivy|hadolint|monitorear]"; exit 1 ;;
esac


