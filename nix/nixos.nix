# Shared system settings for our penumbra machines. Import it next to
# penumbra's nixosModules.default; it does nothing unless penumbra is enabled.
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.programs.penumbra.enable {
  # Everything a theme may reference: fonts (fonts/*.toml), icon and cursor
  # themes, and adw-gtk3 (which Noctalia recolors for GTK apps). Themes only
  # use what is installed here, so switching never needs a rebuild.
  fonts.packages = with pkgs; [
    inter
    geist-font
    lexend
    ibm-plex
    maple-mono.truetype
    (iosevka-bin.override { variant = "Aile"; })
    (google-fonts.override {
      fonts = [
        "Manrope"
        "Outfit"
        "SpaceGrotesk"
      ];
    })
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
  ];

  environment.systemPackages = with pkgs; [
    adw-gtk3
    adwaita-icon-theme
    papirus-icon-theme
    whitesur-icon-theme
    bibata-cursors
    wl-clipboard
  ];

  # Luciole file manager (Mod+E), themed by Noctalia's luciole template.
  # gvfs gives it trash and network locations.
  programs.luciole.enable = lib.mkDefault true;
  services.gvfs.enable = lib.mkDefault true;
}
