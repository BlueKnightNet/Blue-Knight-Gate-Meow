# Blue-Knight-Gate-Meow

## Website watchdog

Set the GitHub Actions repository variable `WATCHDOG_BASE_URL` to the deployed
site's public HTTPS base URL. The Website watchdog workflow requests
`/healthz` from outside the hosting platform on a five-minute schedule.
Run it manually from the Actions tab to verify a deployment.

Use the hosting platform's always-on setting when uptime is required.
Scheduled Actions can be delayed, and hosting platforms may enforce their
own sleep rules.
