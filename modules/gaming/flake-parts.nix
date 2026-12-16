# millennium input (steam client mod).
{
  # Pinned to the LAST commit that still has packages/nix (3.7.0-beta.4):
  # upstream removed the flake in 507e440 ("Millennium is packaged in
  # nixpkgs"). This is the first Nix packaging with the SteamRT3 / 64-bit
  # client support (#949); the old 3.6.3 pin only hooked the 32-bit client, so
  # Millennium never loaded. ponytail: frozen pin; switch to nixpkgs'
  # `millennium` once our nixpkgs has it (needs our own steam wrapper then).
  flake-file.inputs.millennium.url = "github:SteamClientHomebrew/Millennium/04749bdbf26a9fe64fd46973893601d47a5e8fa3?dir=packages/nix";
}
