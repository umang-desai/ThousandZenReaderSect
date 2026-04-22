#!/bin/zsh
set -euo pipefail

bridge_dir="${TZR_BRIDGE_DIR:-$HOME/ThousandZenReaderSectBridge}"
compose_file="$bridge_dir/docker-compose.yml"
data_dir="$bridge_dir/data"
health_url="http://127.0.0.1:4567/api/v1/settings/about"
repo_manifest_url="https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json"

usage() {
  cat <<'EOF'
Thousand Zen Reader Sect Bridge Helper

Usage:
  zsh testflight_bridge_helper.sh install
  zsh testflight_bridge_helper.sh start
  zsh testflight_bridge_helper.sh stop
  zsh testflight_bridge_helper.sh restart
  zsh testflight_bridge_helper.sh status
  zsh testflight_bridge_helper.sh logs
  zsh testflight_bridge_helper.sh reset

What it does:
  - creates a local bridge folder in ~/ThousandZenReaderSectBridge
  - runs Suwayomi + a Cloudflare helper in Docker
  - prints the URLs to paste into the app
EOF
}

require_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed."
    echo "Install Docker Desktop first, then run this again."
    exit 1
  fi

  if ! docker info >/dev/null 2>&1; then
    echo "Docker Desktop is installed but not running."
    echo "Open Docker Desktop, wait for it to finish starting, then run this again."
    exit 1
  fi
}

ensure_bridge_files() {
  mkdir -p "$bridge_dir" "$data_dir"

  cat > "$compose_file" <<'EOF'
services:
  suwayomi:
    image: ghcr.io/suwayomi/suwayomi-server:preview
    environment:
      TZ: America/Los_Angeles
      AUTH_MODE: none
      BIND_PORT: 4567
      EXTENSION_REPOS: '["https://raw.githubusercontent.com/keiyoushi/extensions/repo"]'
      FLARESOLVERR_ENABLED: "true"
      FLARESOLVERR_URL: http://byparr:8191
    volumes:
      - ./data:/home/suwayomi/.local/share/Tachidesk
    ports:
      - "4567:4567"
    restart: unless-stopped

  byparr:
    image: ghcr.io/thephaseless/byparr:latest
    environment:
      TZ: America/Los_Angeles
    restart: unless-stopped
EOF
}

bridge_is_healthy() {
  curl -fsS "$health_url" >/dev/null 2>&1
}

wait_for_bridge() {
  local attempts=0
  until bridge_is_healthy; do
    attempts=$((attempts + 1))
    if [[ $attempts -ge 60 ]]; then
      echo "Bridge did not become healthy in time."
      echo "Try: zsh testflight_bridge_helper.sh logs"
      exit 1
    fi
    sleep 2
  done
}

detect_lan_ip() {
  local ip=""

  ip="$(ipconfig getifaddr en0 2>/dev/null || true)"
  if [[ -z "$ip" ]]; then
    ip="$(ipconfig getifaddr en1 2>/dev/null || true)"
  fi
  if [[ -z "$ip" ]]; then
    ip="$(route -n get default 2>/dev/null | awk '/interface: / { print $2; exit }' | xargs -I{} ipconfig getifaddr {} 2>/dev/null || true)"
  fi

  printf '%s' "$ip"
}

print_urls() {
  local lan_ip
  lan_ip="$(detect_lan_ip)"

  echo
  echo "Bridge is running."
  echo
  echo "Use this URL for the Mac version of the app:"
  echo "  http://127.0.0.1:4567"
  echo
  if [[ -n "$lan_ip" ]]; then
    echo "Use this URL for iPhone or iPad on the same Wi-Fi:"
    echo "  http://$lan_ip:4567"
    echo
  else
    echo "Could not auto-detect a LAN IP."
    echo "If you need iPhone/iPad access, run this on the Mac:"
    echo "  ipconfig getifaddr en0"
    echo
  fi
  echo "In the app:"
  echo "  1. Open Settings"
  echo "  2. Paste the Server URL"
  echo "  3. Open Manage extension repositories"
  echo "  4. Add this repository if needed:"
  echo "     $repo_manifest_url"
  echo "  5. Go to Browse, open a source, then tap Install & Open"
  echo
  echo "Bridge files are stored in:"
  echo "  $bridge_dir"
}

run_compose() {
  docker compose -f "$compose_file" "$@"
}

command_name="${1:-install}"

case "$command_name" in
  -h|--help|help)
    usage
    exit 0
    ;;
  install|start)
    require_docker
    ensure_bridge_files
    if bridge_is_healthy; then
      print_urls
      exit 0
    fi
    run_compose up -d
    wait_for_bridge
    print_urls
    ;;
  stop)
    require_docker
    ensure_bridge_files
    run_compose down
    ;;
  restart)
    require_docker
    ensure_bridge_files
    run_compose down
    run_compose up -d
    wait_for_bridge
    print_urls
    ;;
  status)
    require_docker
    ensure_bridge_files
    run_compose ps
    if bridge_is_healthy; then
      print_urls
    fi
    ;;
  logs)
    require_docker
    ensure_bridge_files
    run_compose logs -f suwayomi byparr
    ;;
  reset)
    require_docker
    ensure_bridge_files
    run_compose down
    rm -rf "$data_dir"
    mkdir -p "$data_dir"
    run_compose up -d
    wait_for_bridge
    print_urls
    ;;
  *)
    echo "Unknown command: $command_name"
    echo
    usage
    exit 2
    ;;
esac
