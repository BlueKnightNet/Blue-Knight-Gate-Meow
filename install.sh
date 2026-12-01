#!/usr/bin/env bash
set -Eeuo pipefail

if (( EUID != 0 )); then
  command -v sudo >/dev/null || { echo 'Run this installer from a root shell.' >&2; exit 1; }
  exec sudo bash "$0" "$@"
fi

public_url=${1:-}
port=${2:-8080}
if [[ -n $public_url && ! $public_url =~ ^https://[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]] ||
   [[ ! $port =~ ^[0-9]{1,5}$ ]] || (( 10#$port < 1024 || 10#$port > 65535 )); then
  echo 'Usage: bash install.sh https://your-public-hostname [port]' >&2
  exit 1
fi
port=$((10#$port))

packages=()
if ! command -v node >/dev/null || ! command -v npm >/dev/null ||
   ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 18 ? 1 : 0)'; then
  packages+=(nodejs npm)
fi
for dependency in git curl openssl; do
  if ! command -v "$dependency" >/dev/null; then
    packages+=("$dependency")
  fi
done
if (( ${#packages[@]} )); then
  printf 'Installing missing packages: %s\n' "${packages[*]}"
  apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 update
  apt-get -o Acquire::http::Timeout=15 -o Acquire::https::Timeout=15 install -y --no-install-recommends "${packages[@]}"
fi
command -v npm >/dev/null && node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 18 ? 1 : 0)' || {
  echo 'Install Node.js 18 or newer and rerun.' >&2
  exit 1
}

app=/opt/blue-knight-gate
config=/etc/blue-knight-gate.env
data=/var/lib/blue-knight-gate
service_user=blue-knight-gate
repo=https://github.com/BlueKnightNet/Blue-Knight-Gate-Meow.git
if [[ -e $app ]]; then
  [[ $(git -C "$app" remote get-url origin) == "$repo" ]] || {
    echo "Unexpected repository at $app." >&2
    exit 1
  }
else
  git clone --depth 1 --branch blue-knight-net --single-branch "$repo" "$app"
fi
cd "$app"
npm ci --omit=dev

if [[ -z $public_url ]]; then
  sandbox_host=$(hostname -s)
  if [[ ! $sandbox_host =~ ^sbx[-_]([a-f0-9]+)$ ]]; then
    echo 'Pass the public HTTPS URL explicitly outside a Run Cloud sandbox.' >&2
    exit 1
  fi
  sandbox_id="sbx_${BASH_REMATCH[1]}"
  read -r -p 'Generate a random panel name and publish it on Run Cloud? [y/N] ' choice
  case "$choice" in
    y|Y|yes|YES|Yes) ;;
    *) echo 'Panel setup skipped.'; exit 0 ;;
  esac

  runcloud_cli=(npx --yes --package=runcloud -- runcloud)
  if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 22 ? 1 : 0)'; then
    runcloud_cli=(
      npx --yes --package=node@22 --package=runcloud --
      bash -c '
        if ! node -e "process.exit(parseInt(process.versions.node, 10) < 22 ? 1 : 0)"; then
          echo "Run Cloud CLI requires Node.js 22 or newer." >&2
          exit 1
        fi
        exec node "$(command -v runcloud)" "$@"
      ' runcloud
    )
  fi
  if [[ -z ${RUN_CLOUD_API_KEY:-} ]]; then
    "${runcloud_cli[@]}" login
  fi
  sandbox=$("${runcloud_cli[@]}" sandbox get "$sandbox_id" --json)
  panel_name=$(node -e 'const box = JSON.parse(process.argv[1]).box; if (box) process.stdout.write(box.name || "");' "$sandbox")
  if [[ -z $panel_name ]]; then
    panel_name=$(openssl rand -hex 7)
  fi
  route=$("${runcloud_cli[@]}" sandbox expose "$sandbox_id" --name "$panel_name" --port "$port" --json)
  public_url=$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).url || "");' "$route")
  if [[ ! $public_url =~ ^https://[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]]; then
    echo 'Run Cloud did not return a usable public URL.' >&2
    exit 1
  fi
fi

if ! id "$service_user" >/dev/null 2>&1; then
  useradd --system --user-group --home-dir "$data" --shell /usr/sbin/nologin "$service_user"
fi
install -d -m 700 -o "$service_user" -g "$service_user" "$data"

umask 077
if [[ ! -f $config ]]; then
  {
    printf 'PANEL_PASSWORD=%s\n' "$(openssl rand -hex 24)"
    printf 'SUB_TOKEN=%s\n' "$(openssl rand -hex 32)"
    printf 'UUID=%s\n' "$(cat /proc/sys/kernel/random/uuid)"
  } > "$config"
fi

export PORT=$port PUBLIC_URL=$public_url BK_DATA_DIR=$data
if [[ -d /run/systemd/system ]] && command -v systemctl >/dev/null; then
  cat > /etc/systemd/system/blue-knight-gate.service <<EOF
[Unit]
Description=Blue Knight Gate Meow
After=network-online.target

[Service]
WorkingDirectory=$app
User=$service_user
Group=$service_user
EnvironmentFile=$config
Environment=PORT=$port
Environment=PUBLIC_URL=$public_url
Environment=BK_DATA_DIR=$data
ExecStart=$(command -v node) $app/index.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
  chmod 644 /etc/systemd/system/blue-knight-gate.service
  systemctl daemon-reload
  systemctl enable blue-knight-gate.service
  systemctl restart blue-knight-gate.service
else
  set -a
  source "$config"
  set +a
  pid_file=/run/blue-knight-gate.pid
  if [[ -f $pid_file ]] && kill -0 "$(cat "$pid_file")" 2>/dev/null; then
    echo "Blue Knight Gate is already running. Restart it before changing the URL or port." >&2
    exit 1
  fi
  nohup runuser -u "$service_user" -- node index.js </dev/null >>/var/log/blue-knight-gate.log 2>&1 &
  printf '%s\n' "$!" > "$pid_file"
fi

for ((attempt = 0; attempt < 60; attempt++)); do
  if curl --silent --output /dev/null --max-time 2 "http://127.0.0.1:$port/"; then
    printf 'Panel URL: %s\nCredentials: %s\n' "$public_url" "$config"
    exit 0
  fi
  sleep 1
done
echo 'Panel did not respond. Check journalctl -u blue-knight-gate or /var/log/blue-knight-gate.log.' >&2
exit 1
