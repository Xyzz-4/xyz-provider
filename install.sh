#!/usr/bin/env bash
# xyz-provider one-command setup
# Usage: bash install.sh [api-key] [domain]
#   bash install.sh freexyz free.example.com
set -e
API_KEY="${1:-freexyz}"
DOMAIN="${2:-}"
echo "== xyz-provider setup =="

# Node 22
if ! command -v node >/dev/null || [ "$(node -v | cut -d. -f1 | tr -d v)" -lt 18 ]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt-get install -y nodejs
fi
# OpenCode CLI
if ! command -v opencode >/dev/null; then
  curl -fsSL https://opencode.ai/install | bash
  export PATH="$HOME/.opencode/bin:$PATH"
  sudo ln -sf "$HOME/.opencode/bin/opencode" /usr/local/bin/opencode || true
fi
opencode --version || true

sudo mkdir -p /opt/xyz-provider
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
sudo cp "$SCRIPT_DIR/gateway.js" /opt/xyz-provider/gateway.js
sudo tee /opt/xyz-provider/.env >/dev/null <<EOF
GATEWAY_HOST=127.0.0.1
GATEWAY_PORT=3210
GATEWAY_API_KEY=$API_KEY
EOF
sudo chmod 600 /opt/xyz-provider/.env
sudo chown -R "$USER":"$USER" /opt/xyz-provider

sudo tee /etc/systemd/system/xyz-provider.service >/dev/null <<EOF
[Unit]
Description=Xyz Provider (free.ai OpenCode gateway)
After=network.target
[Service]
Type=simple
User=$USER
WorkingDirectory=/opt/xyz-provider
EnvironmentFile=/opt/xyz-provider/.env
Environment=PATH=/usr/local/bin:/usr/bin:/bin:$HOME/.opencode/bin
ExecStart=$(command -v node) /opt/xyz-provider/gateway.js
Restart=always
RestartSec=3
OOMScoreAdjust=900
MemoryMax=450M
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now xyz-provider
sleep 5
curl -s http://127.0.0.1:3210/health; echo

if [ -n "$DOMAIN" ]; then
  if ! command -v caddy >/dev/null; then
    sudo apt-get install -y debian-keyring debian-archive-keyring apt-transport-https curl
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
    sudo apt-get update && sudo apt-get install -y caddy
  fi
  sudo tee -a /etc/caddy/Caddyfile >/dev/null <<EOF

$DOMAIN {
    @api path /v1/* /health
    handle @api {
        @models path /v1/models
        handle @models {
            reverse_proxy 127.0.0.1:3210 {
                header_up Authorization "Bearer $API_KEY"
            }
        }
        handle {
            reverse_proxy 127.0.0.1:3210
        }
    }
    handle {
        respond "API only" 404
    }
}
EOF
  sudo caddy validate --config /etc/caddy/Caddyfile
  sudo systemctl reload caddy || sudo systemctl restart caddy
  echo "API: https://$DOMAIN/v1  Key: $API_KEY"
else
  echo "API: http://127.0.0.1:3210/v1  Key: $API_KEY"
  echo "Domain ke liye DNS A record is server par lagao, phir: bash install.sh $API_KEY your.domain"
fi
echo "Claude Code: ANTHROPIC_BASE_URL=https://$DOMAIN ANTHROPIC_API_KEY=$API_KEY ANTHROPIC_MODEL=claude-sonnet-4-5-xyz"
echo "== Done =="
