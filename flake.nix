{
  description = "brittfred: our shared penumbra desktop (themes, components, wallpapers, and the Nix settings both machines share)";

  # The themes, components and wallpapers are data that penumbra reads at
  # runtime from a git checkout, so changing them needs only a push. The
  # modules here are the part that does need a rebuild: the shared keybinds
  # and window rules, and the fonts and icon themes themes may use.
  # Use them next to penumbra's modules (which provide the options).
  outputs =
    { self }:
    {
      nixosModules.default = ./nix/nixos.nix;
      homeModules.default = ./nix/home.nix;
    };
}
