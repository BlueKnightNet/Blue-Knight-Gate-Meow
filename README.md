# Blue-Knight-Gate-Meow

## Install on Run Cloud

Create a [persistent Run Cloud sandbox](https://docs.run.cloud/compute/boxes),
expose port 8080, and copy the HTTPS URL Run Cloud assigns. Connect to the sandbox
and run the following, replacing the example URL with yours.

```bash
curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh &&
sudo bash /tmp/blue-knight-gate-install.sh https://blue-knight-gate-box.run.cloud
```

If your shell is already root and has no `sudo`, run the second line with
`bash`. To use another exposed port, pass it after the URL.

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
