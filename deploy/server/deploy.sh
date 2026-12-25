#!/usr/bin/env bash
# Memasang versi terbaru backend ke server. Jalankan dari mana saja di dalam repo:
#   DEPLOY_HOST=<nama host di ~/.ssh/config> bash deploy/server/deploy.sh
set -euo pipefail
: "${DEPLOY_HOST:?Isi DEPLOY_HOST dengan nama host di ~/.ssh/config}"

cd "$(dirname "$0")/../.."
pnpm --filter @gandengin/backend build
scp -q backend/dist/server.js "$DEPLOY_HOST:/opt/gandengin/server.js.baru"

ssh -o BatchMode=yes "$DEPLOY_HOST" 'bash -s' <<'REMOTE'
set -euo pipefail
cd /opt/gandengin
[ -f server.js ] && cp server.js server.js.lama
mv server.js.baru server.js
systemctl restart gandengin-api
port=$(sed -n 's/^PORT=//p' .env)
for _ in $(seq 15); do
  if curl -fsS -m 2 "http://127.0.0.1:$port/api/v1/health" >/dev/null 2>&1; then
    echo "Server berjalan."
    exit 0
  fi
  sleep 1
done
echo "Server gagal menyala, kembali ke versi lama." >&2
[ -f server.js.lama ] && mv server.js.lama server.js && systemctl restart gandengin-api
exit 1
REMOTE
