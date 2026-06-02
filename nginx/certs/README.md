# TLS Certificates

Put the TLS certificate pair used by `root-proxy` in this directory before
starting the container.

Expected files:

```text
nginx/certs/
  README.md
  tls.crt
  tls.key
```

Nginx reads these files inside the container at:

```text
/etc/nginx/certs/tls.crt
/etc/nginx/certs/tls.key
```

Route configs in `nginx/conf.d/*.conf` should reference those container paths:

```nginx
ssl_certificate     /etc/nginx/certs/tls.crt;
ssl_certificate_key /etc/nginx/certs/tls.key;
```

Requirements:

- `tls.crt` must cover every hostname routed by `root-proxy`, such as `app.example.com`
- `tls.key` must be the private key that matches `tls.crt`
- The files must be readable by the Nginx container
- Replace both files when the certificate is renewed

This repository includes this README so the directory exists in a fresh
checkout. The actual certificate files are created on the server.
