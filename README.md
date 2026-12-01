# Blue-Knight-Gate-Meow

## Install on Run Cloud

Create a [persistent Run Cloud sandbox](https://docs.run.cloud/compute/boxes)
with port 8080 exposed. Use the `runcloud/agent-base` image to start with Node.js
and npm already installed. Persistence disables the five-minute idle pause.

### 1. Create the sandbox in Run Cloud

In the Run Cloud dashboard, create a persistent sandbox with the `runcloud/agent-base` image. Give it a unique name so it gets its own public hostname.

### 2. Expose port 8080

Publish port `8080` for that sandbox and copy the public HTTPS URL Run Cloud assigns. Open the sandbox?s web shell from the dashboard.

### 3. Run the installer in the Run Cloud web shell

Paste this block into the sandbox?s Bash shell. When prompted, paste the public HTTPS URL from step 2.

```bash
read -r -p 'Public HTTPS URL from Run Cloud: ' panel_url &&
curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh &&
bash /tmp/blue-knight-gate-install.sh "$panel_url"
```

Each fresh installation generates its own panel password, subscription token, and proxy UUID.

### 4. Open the panel

Open the HTTPS URL printed by the installer and use the `PANEL_PASSWORD` entry in
`/etc/blue-knight-gate.env` to sign in. Only root can read that file. The
installer starts a systemd service when available. On sandboxes without
systemd it starts a background process and writes to
`/var/log/blue-knight-gate.log`. Rerun the installer if the sandbox reboots
and the background process needs to be started again.

The public HTTPS endpoint serves the panel. WebSocket transports require
WebSocket forwarding from the HTTPS endpoint.

# Youtube : https://www.youtube.com/@BlueKnight-Net
# Telegram : https://t.me/BlueKnight_Net
