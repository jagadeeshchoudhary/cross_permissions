#!/bin/bash
# publish_all.sh — Publishes cross_permissions packages to pub.dev
# in the correct dependency order.
#
# Usage:
#   chmod +x publish_all.sh
#   ./publish_all.sh [--dry-run]
#
# Prerequisites:
#   dart pub login   (authenticate with pub.dev first)

set -e

DRY_RUN=""
if [ "$1" = "--dry-run" ]; then
  DRY_RUN="--dry-run"
  echo "🧪 Running in DRY-RUN mode (no actual publishing)"
else
  echo "🚀 Publishing to pub.dev"
fi

ROOT="$(cd "$(dirname "$0")" && pwd)"

# Publishing order matters — dependencies must be published first.
PACKAGES=(
  "cross_permissions_platform_interface"  # 1. No internal deps
  "cross_permissions_android"             # 2. Depends on _platform_interface
  "cross_permissions_apple"               # 3. Depends on _platform_interface
  "cross_permissions_windows"             # 4. Depends on _platform_interface
  "cross_permissions_linux"               # 5. Depends on _platform_interface
  "cross_permissions_web"                 # 6. Depends on _platform_interface
  "cross_permissions"                     # 7. Depends on all above
)

for pkg in "${PACKAGES[@]}"; do
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "📦 Publishing $pkg"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  cd "$ROOT/$pkg"

  if [ -n "$DRY_RUN" ]; then
    dart pub publish --dry-run
  else
    dart pub publish --force
    echo "⏳ Waiting 30s for pub.dev to index $pkg..."
    sleep 30
  fi

  echo "✅ $pkg done"
done

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎉 All packages published successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
