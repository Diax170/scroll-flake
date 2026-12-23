<p align="center"><img src="logo.png" height=256></p>
<h1 align="center">scroll-flake</h1>

<p align="center">
  <img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/Diax170/scroll-flake?style=flat">
  <img alt="GitHub last commit (branch)" src="https://img.shields.io/github/last-commit/Diax170/scroll-flake/master?style=flat&label=last%20update">
</p>

> [!NOTE]
> Shoutout to [@AsahiRocks](https://github.com/AsahiRocks) for maintaining
> [the original repo](https://github.com/AsahiRocks/scroll-flake). More info
> [here](https://github.com/dawsers/scroll/discussions/236).

This flake contains NixOS packages & modules for
[scroll](https://github.com/dawsers/scroll), which is a fork of Sway (an
i3-compatible Wayland compositor) with a scrolling tiling layout.

This concept should be already familiar to users of PaperWM, Karousel, niri and
other projects. If not, however, you can watch this great video by Brodie
Robertson explaining it [here](https://www.youtube.com/watch?v=r0JUm77inIA).

## Installation

To get started, simply add the repository to your flake inputs:

```nix
{
  inputs = {
    # ... other inputs

    scroll-flake = {
      url = "github:Diax170/scroll-flake";
      inputs.nixpkgs.follows = "nixpkgs"; # this assumes nixos unstable
    };
  };
  
  # ... rest of your flake
}
```

> [!NOTE]
> In case of a GitHub outage / privacy concerns / etc. a Codeberg mirror can be
> found [here](https://codeberg.org/OliMoli/scroll-flake).

## NixOS Module

A NixOS module is available that provides an easy way to enable scroll, and
additionally configure some basic options.

If you wish to use it, you need to first import the scroll-flake module in your
NixOS configuration's flake:

```nix
{
  # ... rest of your flake

  outputs = inputs @ { self, nixpkgs, ... }: {
    # example host, replace with your own!
    nixosConfigurations.example = nixpkgs.lib.nixosSystem {
      modules = [
        inputs.scroll-flake.nixosModules.default

        # ... other modules
      ];

      specialArgs = {
        # Allows the configuration to import inputs
        inherit inputs;
      }
    };
  };
}
```

Now, you can use the scroll module anywhere in your configuration! Here's an
example config that enables the git version of scroll alongside some other
options:

```nix
{
  pkgs,
  inputs,
  ...
}:
{
  programs.scroll = {
    enable = true;
    package = inputs.scroll-flake.packages.${pkgs.stdenv.hostPlatform.system}.scroll-git; # read more below

    # Commands executed before scroll gets launched, see more examples here:
    # https://github.com/dawsers/scroll#environment-variables
    extraSessionCommands = ''
      # Tell QT, GDK and others to use the Wayland backend by default, X11 if not available
      export QT_QPA_PLATFORM="wayland;xcb"
      export GDK_BACKEND="wayland,x11"
      export SDL_VIDEODRIVER=wayland
      export CLUTTER_BACKEND=wayland

      # XDG desktop variables to set scroll as the desktop
      export XDG_CURRENT_DESKTOP=scroll
      export XDG_SESSION_TYPE=wayland
      export XDG_SESSION_DESKTOP=scroll

      # Configure Electron to use Wayland instead of X11
      export ELECTRON_OZONE_PLATFORM_HINT=wayland
    '';
  };

  # Enable Pipewire for screencasting and audio server
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };

  # Enable XDG for screencasting
  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk]
    wlr = {
      enable = true;
      # don't set these if using an advanced picker (read more below)
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f 'Monitor: %o' -or";
      };
    };
  };
}
```

> [!NOTE]
> The NixOS module automatically installs
> [some packages](modules/nixos.nix#L127), such as portals, but also programs
> like kitty or pulseaudio. If you don't want to use them, override the
> `programs.scroll.extraPackages` option with whatever packages you'd like to be
> installed instead.

All available options are listed [here](docs/OS-OPTIONS.md).

## Home Manager module

> [!NOTE]
> The Home Manager is a work in progress. Please report any bugs or feature
> requests on the Issues page.

A Home Manager module is available. Enable it by adding it to your flake:

```nix
{
  # ... rest of your flake

  outputs = inputs @ { self, nixpkgs, ... }: {
    # example host, replace with your own!
    nixosConfigurations.example = nixpkgs.lib.nixosSystem {
      modules = [
        home-manager.nixosModules.default

        {
          home-manager = {
            extraSpecialArgs = { inherit inputs; };

            # Replace with your own user!
            users.alice = {
              imports = [
                inputs.scroll-flake.homeModules.default
              ];

              # ... your HM config
            };
          };
        }

        # ... other modules
      ];

      specialArgs = {
        # Allows the configuration to import inputs
        inherit inputs;
      }
    };
  };
}
```

All available options are listed [here](docs/HM-OPTIONS.md).

## UWSM

Add the following snippet to your configuration to integrate scroll with the
Universal Wayland Session Manager:

```nix
{
  # ...

  programs.uwsm = {
    enable = true;
    waylandCompositors = {
      scroll = {
        prettyName = "Scroll";
        comment = "Scroll compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/scroll";
      };
    };
  };

  # ...
}
```

This will install UWSM and create a desktop entry accessible by your display
manager.

To start scroll with UWSM manually:

```sh
# the -F is important!
$ uwsm start -F scroll
```

## Package

The input also exposes 5 package names, if you wish to install them manually:

- 📦 `default` — same as "scroll-stable"
- 📦 `scroll-stable` — the latest tagged release of scroll (currently "1.12.22")
- 📦 `scroll-git` — the git (master branch) version of scroll
- 📦 `scroll-stable-unwrapped` — same as `scroll-stable` but
  [unwrapped](https://github.com/NixOS/nixpkgs/blob/master/nixos/modules/programs/wayland/sway.nix#L51)
- 📦 `scroll-git-unwrapped` — same as `scroll-git` but
  [unwrapped](https://github.com/NixOS/nixpkgs/blob/master/nixos/modules/programs/wayland/sway.nix#L51)

Using them is as simple as adding a normal package:

```nix
{
  pkgs,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  environment.systemPackages = with pkgs; [
    # scroll package (replace `default` with whatever package name above)
    inputs.scroll-flake.packages.${system}.default
  ];
}
```

All of the packages get automatically rebased daily at 0:00 UTC.

## Advanced screencast picker

If you need to screencast individual windows, use this overlay:

```nix
{ lib, ... }: {
  nixpkgs.overlays = [
    (
      final: prev: {
        xdg-desktop-portal-wlr = final.symlinkJoin {
          inherit (prev.xdg-desktop-portal-wlr) name;
          paths = [prev.xdg-desktop-portal-wlr];
          buildInputs = [final.makeWrapper];
          # replace `final.rofi` with a different package as you wish
          postBuild = ''
            wrapProgram $out/libexec/xdg-desktop-portal-wlr --prefix PATH ":" ${lib.makeBinPath [final.rofi]}
          '';
        };
      }
    )
  ];
}
```

## Troubleshooting

### Apps (especially Waybar) launching slowly or failing entirely

Add the following line to your Scroll configuration:

```
include /etc/scroll/config.d/*
```

This configures your environment properly. Read more
[here](https://github.com/Alexays/Waybar/issues/2675#issuecomment-3288118070).

### Other

If you encounter any other problems, let me know by opening a discussion.

## TODO

- [x] Create a workflow (action) to automatically fetch and update version of
      stable
- [x] Figure out how to set up per-window screen casting
- [x] Generate documentation from the NixOS module
- [x] Create a Home Manager module
- [ ] Add formatter script

## License

This project is licensed under the [MIT License](./LICENSE)
