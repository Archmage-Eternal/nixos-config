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
- hephaestus: install with nixos-anywhere (see "Pre-seed the host key" below).
  Its key and `smith`'s password hash come from sops, so nothing is set by hand.
- Per host: add its age public key to `.sops.yaml`, then
  `sops updatekeys secrets/secrets.yaml` (secrets.md, "System secrets").
### Pre-seed the host key
sops decrypts with the host's SSH key, so a fresh install can read its secrets
(password included) on first boot only if that key exists before it. Make the
key on the laptop and ship it with the install via `--extra-files`:
```sh
d=$(mktemp -d); install -d -m 755 $d/etc/ssh
ssh-keygen -t ed25519 -N '' -C '' -f $d/etc/ssh/ssh_host_ed25519_key
ssh-to-age < $d/etc/ssh/ssh_host_ed25519_key.pub      # age recipient
ssh-keygen -lf $d/etc/ssh/ssh_host_ed25519_key.pub    # for known-hosts
```
Put the age key in `.sops.yaml`, run `sops updatekeys secrets/<host>.yaml`, put
the public key in the `known-hosts` aspect, commit and push, then:
```sh
nixos-anywhere --extra-files $d --flake .#<host> root@<ip>
shred -u $d/etc/ssh/ssh_host_ed25519_key; rm -r $d
```
To keep an existing host's identity across a reinstall, copy its current key
instead of generating one: `ssh <host> sudo cat /etc/ssh/ssh_host_ed25519_key
> $d/etc/ssh/ssh_host_ed25519_key; chmod 600 $d/etc/ssh/ssh_host_ed25519_key`
(and fetch the `.pub` the same way). Then `.sops.yaml` and clients' known
hosts need no change. The private key never enters git; if it is lost, the
host just gets a new key and `updatekeys`.
## 3. NetBird (hosted service)
The machines are clients of NetBird's hosted service (`https://api.netbird.io`,
the `netbird.managementUrl` default). Home is behind CGNAT (the router's WAN
IPv4 is private, see the home network notes), so a server at home is reachable
over IPv6 only and not from IPv4-only networks. Nothing needs forwarding.
1. Sign up at `https://app.netbird.io` (free tier) and note the admin login.
2. In the dashboard, create a setup key (one-off, shortest expiry, not
   ephemeral) per machine, or skip keys and use the browser login in step 4.
## 4. Enrol nodes
On each machine (daedalus, hephaestus):
```sh
sudo netbird up                         # prints a login URL, open it in a browser
# or with a key:  sudo netbird up --setup-key <KEY>
netbird status
```
The login is saved in `/var/lib/netbird`, so it survives reboots. Unattended
enrolment (`netbird.autoAuth`, key in sops `netbird/<hostname>`) comes with the
sops secrets. Check access with `ssh smith@<hephaestus NetBird name or IP>`
from daedalus; the dashboard lists each peer's address.
### Self-hosting later
The `netbird-server` aspect (combined server with embedded IdP, behind Caddy)
is kept but not imported. It needs a public IPv4 address, e.g. a small VPS,
plus DNS, TCP 80/443 and UDP 3478. To switch: import it on that host, set
`netbird-server.domain`, add its three sops secrets, and set
`netbird.managementUrl` on the clients.
## 5. Recreate the rest
Mint new values for anything the old config held and re-add it as a secret next
to its consumer: git/forge tokens, SSH keys, service logins. Revoke the old
ones at the provider if they are not already dead. TODO 24 (ssh/git port) is
blocked on step 1.
