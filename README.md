# root-proxy

Public edge reverse proxy for Docker services.

Use this repository when one Docker host should expose only ports `80` and
`443`, terminate TLS in one place, and route hostnames to private application
containers over a shared Docker network.

## Architecture

```text
Internet
  |
  | 80 / 443
  v
root-proxy
  |
  | edge-net, by container name
  +-- app.example.com  -> app-web:8080
  +-- docs.example.com -> docs-web:8080
```

Rules:

- `root-proxy` is the only public HTTP/HTTPS entrypoint
- Application containers stay private and do not publish host HTTP ports
- Public-facing app containers join the external Docker network `edge-net`
- Routes use Docker container names, for example `http://app-web:8080`
- TLS certificates are mounted into `root-proxy` from `nginx/certs`

## Repository Layout

```text
root-proxy/
  .env.example
  README.md
  README_ROOT.md
  deploy/
    docker-compose.yml
    deploy.sh
    README.md
  nginx/
    nginx.conf
    certs/
      README.md
    conf.d/
      README.md
      snippets/
        proxy-common.conf
```

Files you create on the server:

- `.env`
- `nginx/certs/tls.crt`
- `nginx/certs/tls.key`
- `nginx/conf.d/<hostname>.conf`

## Setup Flow

From a fresh server checkout:

```bash
git clone <repo-url> ~/root-proxy
cd ~/root-proxy
```

Then follow these steps in order:

1. Read `nginx/certs/README.md` and place the TLS files.
2. Read `nginx/conf.d/README.md` and create one route file per hostname.
3. Read `deploy/README.md` and run the first-time setup command.
4. Use one of the four `Commands` in `deploy/README.md` to start, stop, restart, or view logs.

The first-time setup prepares local files and Docker network state. It does not
start the container.

## Adding A Public Service

In the application Compose project, give the public-facing container a stable
container name and attach it to `edge-net`.

```yaml
services:
  web:
    image: example/app:latest
    container_name: app-web
    expose:
      - "8080"
    networks:
      - default
      - edge-net

networks:
  edge-net:
    external: true
```

Do not publish the app port on the host for normal HTTP services behind
`root-proxy`.

```yaml
# Avoid this when root-proxy should be the only public entrypoint.
ports:
  - "8080:8080"
```

Then create a route file such as `nginx/conf.d/app.example.com.conf`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name app.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;
    server_name app.example.com;

    ssl_certificate     /etc/nginx/certs/tls.crt;
    ssl_certificate_key /etc/nginx/certs/tls.key;
    set $app_upstream http://app-web:8080;

    location / {
        proxy_pass $app_upstream;
        include /etc/nginx/conf.d/snippets/proxy-common.conf;
        proxy_read_timeout 300s;
        proxy_connect_timeout 60s;
        proxy_send_timeout 300s;
        proxy_buffering off;
    }
}
```

## Private Admin Services

Keep admin UIs private by default.

Preferred pattern:

- Do not register private admin UIs in `root-proxy`
- Publish admin ports on loopback only, for example `127.0.0.1:18081:8080`
- Access them through SSH port forwarding
- Attach them to app-internal networks only when required

Example:

```bash
ssh -L 18081:127.0.0.1:18081 user@example.com
```

Then open `http://localhost:18081` locally.

## Operational Notes

- `nginx/nginx.conf` defines global Nginx behavior and the default health endpoint
- `nginx/conf.d/*.conf` defines per-host routing
- `nginx/conf.d/snippets/proxy-common.conf` contains common reverse proxy headers
- `nginx/certs` contains the server TLS files used by route configs
- `deploy/docker-compose.yml` owns the `root-proxy` container and joins `edge-net`

When adding a hostname, update DNS and make sure `tls.crt` covers that hostname.
