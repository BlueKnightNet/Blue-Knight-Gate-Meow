# Blue-Knight-Gate-Meow

## Install on Run Cloud

Create a [persistent Run Cloud sandbox](https://docs.run.cloud/compute/boxes)
with port 8080 exposed. Use the `runcloud/agent-base` image to start with Node.js
and npm already installed. Persistence disables the five-minute idle pause.

### 1. Sign in from your local terminal

Use Bash on your computer with Node.js, npm, and OpenSSL available.
Sign in to the Run Cloud account where you want the panel to live.

```bash
npx --yes runcloud login
```

### 2. Create and expose a separate sandbox

Run this in the same local terminal. The random suffix gives each panel its own
public hostname. Keep this terminal open for the next step.

```bash
panel_name="blue-knight-gate-$(openssl rand -hex 8)"
panel_url="https://${panel_name}-box.run.cloud"
npx --yes runcloud sandbox create --name "$panel_name" --image runcloud/agent-base --persistent --expose 8080 --cpu 1 --memory 1024
```

### 3. Install and start the panel

After Run Cloud reports that the route is ready, run this from the same
local terminal. It runs the installer inside the new sandbox and passes its
public URL automatically.

```bash
npx --yes runcloud sandbox ssh "$panel_name" -- "curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh && bash /tmp/blue-knight-gate-install.sh '$panel_url'"
```

For an existing sandbox, pass its own assigned HTTPS URL to `install.sh`.
The installer generates a separate panel password, subscription token, and
proxy UUID on each fresh installation.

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
