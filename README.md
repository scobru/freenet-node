# freenet-node

One Freenet node for a CapRover VPS, shared by the apps that need it (Radica attester, FreeTunes bot, Viso, ...).
Each app keeps its own job and talks to this node over CapRover's private network, instead of running a node of its own.

## Deploy on CapRover

1. CapRover → Apps → create `freenet`, tick **Has Persistent Data**.
2. App Configs → Persistent Directories:
   - `/root/.local/share/freenet` (node data: contracts, identity)
   - `/root/.config/freenet` (node config)
3. Do **not** add a port mapping, and leave HTTP off (no domain): the node needs no inbound port, and the client API
   must stay private (see Security).
4. Deployment: this repository (Method 3, GitHub repo + branch `main`), or `caprover deploy` from a clone.

The node updates itself: at every start, and when it exits with code 42 (new version out).

## Use it from another app

Other apps on the same CapRover reach the node at `srv-captain--freenet:7509`. For the Radica attester:

```
FREENET_WS=ws://srv-captain--freenet:7509/v1/contract/command
```

## Security

The client API (port 7509) has **no authentication**: whoever reaches it can read and change this node's contract
state, identities and keys. The image sets `FREENET_WS_API_ADDRESS=0.0.0.0` so other containers can connect, and the
node accepts only loopback and private (RFC1918) sources by default, which covers CapRover's overlay network.

- Never map port 7509 to the host, and never enable HTTP / a domain for this app.
- Only apps you trust should run on the same CapRover.

Browsers are not meant to connect here: a WebSocket with an `Origin` header is refused unless it matches an allowed
host. Server-side clients (Node.js) send no `Origin` and are accepted.

## Run without CapRover

```bash
docker build -t freenet-node .
```

```bash
docker run -d --name freenet --restart unless-stopped -v freenet-data:/root/.local/share/freenet -v freenet-config:/root/.config/freenet freenet-node
```

Other containers join it with `--network container:freenet` (the API is then also on their `127.0.0.1:7509`), or on a
shared user-defined network at `freenet:7509`.
