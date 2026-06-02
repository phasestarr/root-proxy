# Route Configs

Create one Nginx route file per public hostname in this directory.

Example file name:

```text
nginx/conf.d/app.example.com.conf
```

## Basic HTTPS Route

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

Change these values for each service:

- `app.example.com`: public hostname
- `app-web`: container name reachable on `edge-net`
- `8080`: internal container port

A second service would use a separate file, for example:

```text
nginx/conf.d/docs.example.com.conf
```

with `server_name docs.example.com` and an upstream such as
`http://docs-web:8080`.

## Long-Lived Event Route

Use this only when an application has a long-lived endpoint such as
server-sent events.

```nginx
location /events {
    proxy_pass $app_upstream/events;
    include /etc/nginx/conf.d/snippets/proxy-common.conf;
    proxy_cache off;
    proxy_connect_timeout 60s;
    proxy_buffering off;
    proxy_read_timeout 86400s;
    proxy_send_timeout 86400s;
    proxy_set_header Connection '';
    chunked_transfer_encoding off;
}
```

## Validation

After adding or changing a route on a running container:

```bash
cd ~/root-proxy/deploy
docker compose --env-file ../.env -f docker-compose.yml exec root-proxy nginx -t
docker compose --env-file ../.env -f docker-compose.yml exec root-proxy nginx -s reload
```
