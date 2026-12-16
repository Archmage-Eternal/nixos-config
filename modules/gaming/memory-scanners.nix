# Memory scanners / game trainers: scanmem and med (home-manager).
{
  flake.modules.homeManager.memory-scanners = {pkgs, ...}: {
    home.packages = with pkgs; [
      scanmem
      # ponytail: med 3.10.1 fails to build on current gcc (MedTypes.hpp uses
      # uint8_t without <cstdint>). Drop this override once nixpkgs fixes it.
      (med.overrideAttrs (old: {
        postPatch =
          old.postPatch
          + ''
            sed -i '1i #include <cstdint>' include/med/MedTypes.hpp
          '';
      }))
    ];
  };
}
