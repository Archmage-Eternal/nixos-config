# Bootstrap (deployment)
Fresh start: nothing from the legacy config is reused. The old secrets file and
every credential in it are dead, so create everything new. This is deployment
work, not flake development (that lives in TODO.md).
Mechanics of sops: `docs/secrets.md`. Order matters; each step needs the one
before it.
## 1. Admin age key (laptop)
Generate `~/.config/sops/age/keys.txt` and create `.sops.yaml` + a new
`secrets/secrets.yaml` (secrets.md, "Bootstrap"). Back the key up offline.
## 2. Install hosts
- daedalus: install, activate once so `/var/lib/sops-nix/key.txt` exists.
- hephaestus: replace the placeholder disk in `_disk-config.nix`, install,
  authorise your SSH key for `smith`, set its sudo password (`passwd smith`).
- Per host: add its age public key to `.sops.yaml`, then
  `sops updatekeys secrets/secrets.yaml` (secrets.md, "System secrets").
## 3. NetBird server (hephaestus)
Clients must reach the server by a public HTTPS name; Caddy needs it to get a
certificate. No domain of your own? Use a free dynamic-DNS name.
1. Check you are not behind CGNAT: the router's WAN IP must equal your public IP
   (compare with a "what is my IP" site). If not, port forwarding cannot work;
   host the server on a small VPS instead.
2. Get a free name, e.g. `<you>.duckdns.org` (DuckDNS). Home IPs change, so
   something on hephaestus must update the record (not wired in the config,
   TODO 26).
3. Router: forward TCP 80 and 443 and UDP 3478 (STUN) to hephaestus. 80 is
   needed for the certificate challenge. Do NOT forward 22.
4. Add three secrets (`sops secrets/secrets.yaml`), each `openssl rand -base64 32`:
   `netbird: { auth-secret: ..., store-key: ..., cookie-key: ... }`.
   Losing `store-key` makes the server database unreadable: back it up.
5. Set the name in `netbird-server.domain` and `netbird.managementUrl`
   (hephaestus) and `netbird.managementUrl` (daedalus). Rebuild hephaestus.
6. Open `https://<name>/`: the dashboard shows a one-time setup page; create
   the admin account there. It lives in the server's embedded identity
   provider, nothing external.
### Using NetBird
- Admin is the dashboard in a browser (peers, setup keys, groups, access
  policies). The server has no CLI.
- Every machine, phones included, runs the NetBird client pointed at your
  server (`netbird up --management-url https://<name>`, or the custom server
  field in the mobile app) and logs in with the browser flow. Peers get a
  `100.x.x.x` address and a `<peer>.netbird.selfhosted` name (the default
  domain on a fresh install).
- After enrolment use those names: `ssh smith@hephaestus.netbird.selfhosted`.
  Only the first login needs the public name.
## 4. Enrol nodes
Interactive: `sudo netbird up --management-url https://<name>` on the machine.
Unattended: dashboard -> Setup Keys -> Create: type one-off, shortest expiry,
not ephemeral. Put it in the secrets file as `netbird: { <hostname>: <key> }`,
set `netbird.autoAuth = true` in that host, rebuild before it expires. Revoke
the key after enrolment. Do hephaestus first (it hosts the server), then the
rest. Rationale: comment in `modules/system/netbird [N]/netbird.nix`.
## 5. Recreate the rest
Mint new values for anything the old config held and re-add it as a secret next
to its consumer: git/forge tokens, SSH keys, service logins. Revoke the old
ones at the provider if they are not already dead. TODO 24 (ssh/git port) is
blocked on step 1.
