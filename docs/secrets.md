# Secrets (sops-nix)

Secrets live encrypted in `secrets/<name>.yaml` (committed, safe in a public
repo only as far as the age keys stay private). Who can read what is set in
`.sops.yaml`. Fresh deployment order: `docs/bootstrap.md`.

| File | Readable by | Holds |
|---|---|---|
| `secrets/david.yaml` | admin key + daedalus | `ssh/hephaestus`, `ssh/github` (david's SSH private keys) |
| `secrets/smith.yaml` | admin key + hephaestus | `ssh/daedalus` (smith's login key for daedalus) |

One file per user or host that needs different readers (sops lists recipients
per file, not per secret). Add `secrets/<host>.yaml` when a host gets system
secrets of its own.

## Keys
- **Admin key** (`~/.config/sops/age/keys.txt` on daedalus, classic X25519:
  `age-keygen -pq=false`). Edits every file. Back it up OFFLINE; losing it
  loses access to every secret. Never commit it, never copy it to servers.
- **Host keys.** Each machine decrypts its files with its own SSH host key
  (`/etc/ssh/ssh_host_ed25519_key`, converted by sops-nix). The recipient in
  `.sops.yaml` is that key's age form: `ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub`.
  A machine can read only the files it is a recipient of, so a stolen server
  exposes only its own file. Reinstalling creates a new host key: update
  `.sops.yaml` and run `sops updatekeys` (or keep the old host key).
- If a key leaks, rotate the CREDENTIALS too, not just the age key: old
  ciphertext stays in git history.

## Add a machine
1. Read its key: `ssh <host> cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age`
   (check the SSH fingerprint against the machine's console first).
2. Add it under `keys:` in `.sops.yaml` and to the right `creation_rules`.
3. `sops updatekeys secrets/<file>.yaml` for each file it should read.

## Add or change a secret
Everything runs in `nix develop` (provides sops, age, ssh-to-age, jq). Values
are set without an editor, so multi-line keys survive:

```sh
# first time, a new empty encrypted file:
printf 'ssh: {}\n' > /tmp/init.yaml
sops encrypt --filename-override secrets/<name>.yaml --input-type yaml \
  --output-type yaml /tmp/init.yaml > secrets/<name>.yaml
# set / replace one value from a file (JSON-encoded so newlines are kept):
jq -Rs . < path/to/keyfile > /tmp/v.json
sops set --value-file secrets/<name>.yaml '["ssh"]["thing"]' /tmp/v.json
# read it back:
sops decrypt --extract '["ssh"]["thing"]' secrets/<name>.yaml
shred -u /tmp/v.json /tmp/init.yaml
```
`sops secrets/<name>.yaml` opens the file in `$EDITOR` for small values.
After editing, check no plaintext slipped in (`grep -c "BEGIN OPENSSH" secrets/*.yaml`
must print 0), then `git add secrets` (flakes only see tracked files).

## Declare and use a secret (NixOS side)
Declare it next to its consumer, naming its file; a machine must never declare
a file it cannot decrypt:

```nix
sops.secrets."ssh/github" = {
  sopsFile = inputs.self + "/secrets/david.yaml";
  owner = "david";
  mode = "0400";
};
```
It appears at `/run/secrets/ssh/github` (tmpfs, written at boot/activation).
Point programs at that path; never `builtins.readFile` it (leaks into the
store). `ls /run/secrets/ssh/` is denied for normal users, but the file itself
is readable by its owner. To embed a secret in a generated config use
`sops.templates` and `config.sops.placeholder."a/b"`.

## Not done yet
- A sops-backed password for david/smith (`hashedPasswordFile` with
  `neededForUsers`); today the passwords were set with `passwd`.
- A check that every `secrets/*.yaml` carries `sops:` metadata, so a plaintext
  file cannot be committed.
- Pre-seeding a new host's SSH host key at install (nixos-anywhere
  `--extra-files`), so its secrets work from the first boot.
- Home-manager sops (`homeManager.sops`, user age key) exists but no secret
  uses it.
