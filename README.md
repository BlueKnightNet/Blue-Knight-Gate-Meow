# Blue-Knight-Gate-Meow

## Install on Run Cloud

Create a [persistent Run Cloud sandbox](https://docs.run.cloud/compute/boxes)
with port 8080 exposed. Use the `runcloud/agent-base` image to start with Node.js
and npm already installed. Persistence disables the five-minute idle pause.

Run this from a local Bash terminal signed in to the intended Run Cloud account.
The random suffix gives each installation its own sandbox name and HTTPS URL.

```bash
panel_name="blue-knight-gate-$(openssl rand -hex 8)"
panel_url="https://${panel_name}-box.run.cloud"
runcloud sandbox create --name "$panel_name" --image runcloud/agent-base --persistent --expose 8080 --cpu 1 --memory 1024 &&
runcloud sandbox ssh "$panel_name" -- "curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh && bash /tmp/blue-knight-gate-install.sh '$panel_url'"
```

For an existing sandbox, pass its own assigned HTTPS URL to `install.sh`.
The installer generates a separate panel password, subscription token, and
proxy UUID on each fresh installation.

Open the assigned URL and use the `PANEL_PASSWORD` entry in
`/etc/blue-knight-gate.env` to sign in. Only root can read that file. The
installer starts a systemd service when available. On sandboxes without
systemd it starts a background process and writes to
`/var/log/blue-knight-gate.log`. Rerun the installer if the sandbox reboots
and the background process needs to be started again.

The public HTTPS endpoint serves the panel. WebSocket transports require
WebSocket forwarding from the HTTPS endpoint.

# Youtube : https://www.youtube.com/@BlueKnight-Net
# Telegram : https://t.me/BlueKnight_Net
