# Blue-Knight-Gate-Meow

## Install on Run Cloud

Create a [persistent Run Cloud sandbox](https://docs.run.cloud/compute/boxes)
with port 8080 exposed. Use the `runcloud/agent-base` image to start with Node.js
and npm already installed. Persistence disables the five-minute idle pause.

```bash
runcloud sandbox create --name blue-knight-gate --image runcloud/agent-base --persistent --expose 8080 --cpu 1 --memory 1024
runcloud sandbox ssh blue-knight-gate
```

In the sandbox's root shell, download and run the installer. Replace the
example URL with the HTTPS URL assigned to your sandbox.

```bash
curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh &&
bash /tmp/blue-knight-gate-install.sh https://blue-knight-gate-box.run.cloud
```

On a non-root shell with `sudo` installed, use `sudo bash` on the second line.
If you exposed a different port, pass it after the URL.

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
