# Blue-Knight-Gate-Meow

## Install on Run Cloud

Open the Run Cloud web shell for a persistent sandbox. The `runcloud/agent-base` image includes Node.js and npm.

```bash
curl -fsSL https://raw.githubusercontent.com/BlueKnightNet/Blue-Knight-Gate-Meow/blue-knight-net/install.sh -o /tmp/blue-knight-gate-install.sh &&
bash /tmp/blue-knight-gate-install.sh
```

1. Wait for the packages to finish installing.
2. Enter `Y` to let the installer generate a 14-character name and publish port `8080`. It reuses the existing route if the sandbox already has one.
3. Follow the Run Cloud sign-in prompt if `RUN_CLOUD_API_KEY` is unset. Run Cloud requires a persistent sandbox to publish a route.
4. Open the HTTPS URL the installer prints. The panel password is the `PANEL_PASSWORD` entry in `/etc/blue-knight-gate.env`.

If you already have a public HTTPS URL, you can pass it directly with `bash /tmp/blue-knight-gate-install.sh "$panel_url"`.

The public HTTPS endpoint serves the panel. WebSocket transports require
WebSocket forwarding from the HTTPS endpoint.

# Youtube : https://www.youtube.com/@BlueKnight-Net
# Telegram : https://t.me/BlueKnight_Net
