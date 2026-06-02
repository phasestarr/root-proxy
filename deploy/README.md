# Server Deploy

Run `root-proxy` on the Docker server.

## Assumptions

- Commands are run from `root-proxy/deploy`
- Docker Engine and the Docker Compose plugin are installed
- Host ports `80` and `443` are available
- DNS records point the public hostnames to this server
- TLS files exist under `../nginx/certs/`
- Route files exist under `../nginx/conf.d/`
- Target application containers are attached to `edge-net`

## First-Time Setup

```bash
cd ~/root-proxy/deploy && sh deploy.sh
```

Expected result: setup completes and prints a message. The `root-proxy`
container is not started by this command.

## Commands

Start:

```bash
docker compose --env-file ../.env -f docker-compose.yml up -d
```

Stop:

```bash
docker compose --env-file ../.env -f docker-compose.yml down
```

Restart:

```bash
docker compose --env-file ../.env -f docker-compose.yml restart
```

Logs:

```bash
docker compose --env-file ../.env -f docker-compose.yml logs -f
```

## Notes

- `deploy.sh` prepares `.env` and the external Docker network `edge-net`
- `deploy.sh` does not start or recreate containers
- If route files or TLS files are missing, create them before running `Start`
- After editing route files on a running container, run `nginx -t` before reload
- Application containers should use `expose`, not host `ports`, unless direct access is intentional
