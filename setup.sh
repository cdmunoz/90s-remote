#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# setup.sh — Bootstrap del proyecto Flutter "Classic Remote 90s"
#
# Ejecuta este script UNA SOLA VEZ desde el directorio remote_control/:
#   cd remote_control
#   chmod +x setup.sh
#   ./setup.sh
# ─────────────────────────────────────────────────────────────────────────────

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║        Classic Remote 90s — Setup Flutter Project           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# 1. Verifica que Flutter esté disponible
if ! command -v flutter &> /dev/null; then
  echo "❌  Flutter no encontrado. Instálalo desde https://flutter.dev/docs/get-started/install"
  exit 1
fi

echo "✅  Flutter $(flutter --version --machine 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['frameworkVersion'])" 2>/dev/null || echo '(versión no disponible)')"
echo ""

# 2. Genera el scaffold Android con flutter create
#    --org: identifica el paquete Android (com.cdmunoz.remote_control)
#    --project-name: nombre de la app Dart
#    Solo Android por ahora — iOS se agrega cuando sea necesario.
echo "📁  Generando scaffold Android..."
flutter create \
  --org com.cdmunoz \
  --project-name remote_control \
  --description "Classic Remote 90s — Control remoto para equipos de los 90s" \
  --platforms android \
  . 2>&1 | grep -v "^$" | sed 's/^/   /'

echo ""
echo "📦  Obteniendo dependencias (flutter pub get)..."
flutter pub get

echo ""
echo "🔨  Generando mocks de Mockito (build_runner)..."
dart run build_runner build --delete-conflicting-outputs 2>&1 | tail -5 | sed 's/^/   /'

echo ""
echo "🧪  Ejecutando tests..."
flutter test --reporter=compact 2>&1 | sed 's/^/   /'

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    ✅  Setup completo                       ║"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║                                                              ║"
echo "║  Próximos pasos:                                             ║"
echo "║                                                              ║"
echo "║  1. Conecta el Broadlink RM4 Mini a tu red WiFi             ║"
echo "║     (usa la app Broadlink para configurarlo)                 ║"
echo "║                                                              ║"
echo "║  2. Anota la IP del Broadlink en tu router o app            ║"
echo "║                                                              ║"
echo "║  3. Corre la app en tu Pixel:                               ║"
echo "║       flutter run                                            ║"
echo "║                                                              ║"
echo "║  4. Ve a ⚙️  Configuración e ingresa la IP del Broadlink    ║"
echo "║                                                              ║"
echo "║  5. Prueba el botón 'Guardar y probar conexión'             ║"
echo "║                                                              ║"
echo "║  ¡Y a disfrutar la música! 🎵                               ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
