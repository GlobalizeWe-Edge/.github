# Nginx Proxy Manager Settings

## CRITICAL: NPM runs inside Docker, so upstreams use container names on gw-net, NOT 127.0.0.1

---

## Proxy Host 1: globalizewe.io -> console-io

| Field               | Value                        |
|---------------------|------------------------------|
| Domain Names        | globalizewe.io               |
| Scheme              | http                         |
| Forward Hostname    | console-io                   |
| Forward Port        | 3001                         |
| Cache Assets        | OFF                          |
| Block Common Exploits | ON                         |
| Websockets Support  | ON                           |
| SSL                 | Request new SSL cert         |
| Force SSL           | ON                           |
| HTTP/2 Support      | ON                           |

### Custom Nginx Config (Advanced tab):

```nginx
proxy_buffer_size 128k;
proxy_buffers 4 256k;
proxy_busy_buffers_size 256k;
large_client_header_buffers 4 16k;
```

> The buffer fix above is required for Entra/SSO - large auth headers will 502 without it.

---

## Proxy Host 2: api.globalizewe.io -> gw-slate-core

| Field               | Value                        |
|---------------------|------------------------------|
| Domain Names        | api.globalizewe.io           |
| Scheme              | http                         |
| Forward Hostname    | gw-slate-core                |
| Forward Port        | 8000                         |
| Cache Assets        | OFF                          |
| Block Common Exploits | ON                         |
| Websockets Support  | ON                           |
| SSL                 | Request new SSL cert         |
| Force SSL           | ON                           |
| HTTP/2 Support      | ON                           |

### Custom Nginx Config (Advanced tab):

```nginx
proxy_buffer_size 128k;
proxy_buffers 4 256k;
proxy_busy_buffers_size 256k;
```

---

## Network Requirement

NPM container MUST be on the `gw-net` network:

```bash
docker network connect gw-net <npm-container-name>
```

Find the NPM container name:
```bash
docker ps --filter "name=npm" --format "{{.Names}}"
```

Then connect it:
```bash
docker network connect gw-net <npm-container-name>
```

Verify:
```bash
docker network inspect gw-net --format '{{range .Containers}}{{.Name}} {{end}}'
```

All of these should be on gw-net: gw-slate-core, iris-runtime, console-io, marketing-com, and the NPM container.
