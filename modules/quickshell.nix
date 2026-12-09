{ pkgs, ... }:

{
  # Shell packages moved to ~/.dots (cier-env); fonts stay system-wide for SDDM.
  fonts.packages = with pkgs; [
    # (material-symbols, nerd-fonts.jetbrains-mono already in modules/theme.nix)
    rubik # UI font
    readexpro # reading font
    # NOTE: space-grotesk not in nixpkgs 26.05 (only hanken-grotesk);
    # clock falls back to rubik until then
  ];
}
