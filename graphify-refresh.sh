#!/usr/bin/env bash
# Regenera el mapa de código de cima/app (graphify) EN 3D y lo re-sube a R2, de donde SIMA lo
# sirve en "Mapa de código". Lo corre Claude/dev tras cambios de código (graphify es un CLI LOCAL;
# el botón "Recargar" de SIMA solo re-baja lo que haya en R2, no regenera).
set -euo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:$PATH"

DEV="/Users/miguel/Documents/dev"
APP="$DEV/cima/cima-desktop/app"
GO="$APP/graphify-out"

echo "→ Re-extrayendo (AST, incremental) cima/app…"
graphify update "$APP" --code-only || graphify "$APP" --code-only   # fallback: rebuild completo
echo "→ Re-clustering + HTML 2D (graph.json + graph.html)…"
graphify cluster-only "$APP" --no-label

echo "→ Generando viz 3D…"
python3 "$DEV/modular-mango/tools/build-graph3d.py" "$GO/graph.json" "$GO/graph3d.html"
echo "→ Generando índice de texto (concordancia)…"
python3 "$DEV/modular-mango/tools/build-text-index.py" "$APP" "$GO/text-index.json"
echo "→ Generando bundle de fuentes (lector)…"
python3 "$DEV/modular-mango/tools/build-sources.py" "$APP" "$GO/sources.json"

echo "→ Subiendo a R2 (2D + 3D + índice de texto + fuentes)…"
cd "$DEV/cima/cima-base-server/worker"
npx wrangler r2 object put "bucket/sima-internal/cima-code-graph-2d.html" --file="$GO/graph.html"    --content-type "text/html; charset=utf-8" --remote
npx wrangler r2 object put "bucket/sima-internal/cima-code-graph-3d.html" --file="$GO/graph3d.html"  --content-type "text/html; charset=utf-8" --remote
npx wrangler r2 object put "bucket/sima-internal/cima-text-index.json"    --file="$GO/text-index.json" --content-type "application/json; charset=utf-8" --remote
npx wrangler r2 object put "bucket/sima-internal/cima-sources.json"       --file="$GO/sources.json"  --content-type "application/json; charset=utf-8" --remote

echo "✓ Mapa (2D + 3D) + índice de texto + fuentes actualizados y re-subidos. En SIMA → DEV → Mapa de código, pulsa Recargar."
