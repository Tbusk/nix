# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

let
  home-manager = builtins.fetchTarball "https://github.com/nix-community/home-manager/archive/release-26.11.tar.gz";
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    "${home-manager}/nixos"
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-dc3cfebc-0fa3-43fa-a58a-14a118a4f7ff".device =
    "/dev/disk/by-uuid/dc3cfebc-0fa3-43fa-a58a-14a118a4f7ff";
  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  services.ivpn.enable = true;

  # home manager management
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  home-manager.users.gearv = { lib, pkgs, ... }: {
    home.stateVersion = "26.11";

    home.activation.installLazyVim = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            if [ ! -e "$HOME/.config/nvim" ]; then
              ${pkgs.git}/bin/git clone --depth 1 https://github.com/LazyVim/starter "$HOME/.config/nvim"
      	      rm -rf "$HOME/.config/nvim/.git"
            fi
    '';

    programs.cursor = {
      enable = true;
      package = null;
      profiles.default = {
        mutableUserSettings = true;
        userSettings = {
          "files.autoSave" = "afterDelay";
          "files.autoSaveDelay" = 1000;
          "window.autoDetectColorScheme" = false;
          "workbench.colorTheme" = "Cursor Dark Midnight";
          "workbench.iconTheme" = "material-icon-theme";
          "java.jdt.ls.java.home" = "${pkgs.jdk25}/lib/openjdk";
          "java.configuration.runtimes" = [
            {
              name = "JavaSE-21";
              path = "${pkgs.jdk21}/lib/openjdk";
              default = true;
            }
            {
              name = "JavaSE-25";
              path = "${pkgs.jdk25}/lib/openjdk";
            }
          ];
          "redhat.telemetry.enabled" = false;
        };
      };
    };

    programs.vscodium = {
      enable = true;
      package = null;
      profiles.default = {
        mutableUserSettings = true;
        userSettings = {
          "files.autoSave" = "afterDelay";
          "files.autoSaveDelay" = 1000;
          "window.autoDetectColorScheme" = false;
          "workbench.colorTheme" = "Nord";
          "workbench.iconTheme" = "material-icon-theme";
          "java.jdt.ls.java.home" = "${pkgs.jdk25}/lib/openjdk";
          "java.configuration.runtimes" = [
            {
              name = "JavaSE-21";
              path = "${pkgs.jdk21}/lib/openjdk";
              default = true;
            }
            {
              name = "JavaSE-25";
              path = "${pkgs.jdk25}/lib/openjdk";
            }
          ];
          "redhat.telemetry.enabled" = false;
        };
      };
    };

    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "T";
          email = "trevor@tbusk.com";
        };

        init.defaultBranch = "main";
      };
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  programs.nix-ld.enable = true;

  programs.java = {
    enable = true;
    package = pkgs.openjdk21;
  };

  virtualisation.oci-containers.backend = "podman";

  virtualisation.docker = {
    enable = false;

    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  environment.profileRelativeEnvVars.PKG_CONFIG_PATH = [
    "/lib/pkgconfig"
    "/share/pkgconfig"
  ];

  environment.systemPackages = [
    # langs/lsps/sdks/programming tooling
    pkgs.vala
    pkgs.vala-lint
    pkgs.vala-language-server
    pkgs.clang
    pkgs.meson
    pkgs.python314
    pkgs.nodejs_24
    pkgs.go_1_26
    pkgs.google-cloud-sdk
    pkgs.ripgrep
    pkgs.act
    pkgs.autoconf
    pkgs.autoconf-archive
    pkgs.automake
    pkgs.libtool
    pkgs.bison
    pkgs.flex
    pkgs.gnum4
    pkgs.pkg-config
    pkgs.glib
    pkgs.glib.dev
    pkgs.glibc
    pkgs.glibc.dev
    pkgs.gobject-introspection
    pkgs.gobject-introspection.dev
    pkgs.graphviz
    pkgs.fd
    pkgs.fzf
    pkgs.lazygit
    pkgs.tree-sitter
    pkgs.gcc
    pkgs.gnumake
    pkgs.unzip
    pkgs.xclip
    pkgs.nixfmt

    # editors
    pkgs.vim
    pkgs.neovim

    (pkgs.vscode-with-extensions.override {
      vscode = pkgs.code-cursor;
      vscodeExtensions = with pkgs.vscode-extensions; [
        redhat.java
        vscjava.vscode-java-debug
        vscjava.vscode-gradle
        vscjava.vscode-java-dependency
        vscjava.vscode-java-test
        vscjava.vscode-maven
        wakatime.vscode-wakatime
        pkief.material-icon-theme
        catppuccin.catppuccin-vsc
        arcticicestudio.nord-visual-studio-code
        github.vscode-github-actions
        jnoortheen.nix-ide
      ];
    })

    (pkgs.vscode-with-extensions.override {
      vscode = pkgs.vscodium;
      vscodeExtensions = with pkgs.vscode-extensions; [
        redhat.java
        vscjava.vscode-java-debug
        vscjava.vscode-gradle
        vscjava.vscode-java-dependency
        vscjava.vscode-java-test
        vscjava.vscode-maven
        wakatime.vscode-wakatime
        pkief.material-icon-theme
        catppuccin.catppuccin-vsc
        arcticicestudio.nord-visual-studio-code
        github.vscode-github-actions
        jnoortheen.nix-ide
      ];
    })

    pkgs.dbeaver-bin

    # notes
    pkgs.helixnotes
    # docker/podman
    pkgs.docker
    pkgs.docker-compose
    pkgs.docker-buildx
    pkgs.podman
    pkgs.podman-compose
    pkgs.podman-desktop
    # git
    pkgs.git
    pkgs.git-lfs
    # vpn
    pkgs.ivpn
    pkgs.ivpn-ui
    pkgs.ivpn-service
    # misc
    pkgs.steam

    # browsers
    pkgs.ungoogled-chromium
  ];

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the Cinnamon Desktop Environment.
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."gearv" = {
    isNormalUser = true;
    description = "gearv";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox = {
    enable = true;
    policies = {
      ExtensionSettings = {
        # password manager
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          installation_mode = "force_installed";
        };
        # ad blocker
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
        };
      };

      Homepage = {
        StartPage = "previous-session";
      };

      SearchEngines = {
        Default = "SearXNG";
        Add = [
          {
            Name = "SearXNG";
            URLTemplate = "http://localhost:8083/search?q={searchTerms}";
            Method = "GET";
            Alias = "@searxng";
          }
        ];
      };

      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisableRemoteImprovements = true;

      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      DisableFormHistory = true;

      AIControls = {
        Default = {
          Value = "blocked";
          Locked = true;
        };
      };

      VisualSearchEnabled = false;
      UserMessaging = {
        FirefoxLabs = false;
      };

      FirefoxSuggest = {
        WebSuggestions = false;
        SponsoredSuggestions = false;
        OnlineEnabled = false;
        Locked = true;
      };

      FirefoxHome = {
        Search = true;
        TopSites = false;
        SponsoredTopSites = false;
        Highlights = false;
        Stories = false;
        SponsoredStories = false;
        Weather = false;
        Widgets = {
          Enabled = false;
        };
        Locked = true;
      };
    };

    preferences = {
      "browser.crashReports.unsubmittedCheck.enabled" = false;
      "browser.crashReports.unsubmittedCheck.autoSubmit2" = false;
      "browser.tabs.crashReporting.sendReport" = false;
      "browser.tabs.crashReporting.includeURL" = false;
      "browser.newtabpage.activity-stream.hideLogo" = true;
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11";

}
