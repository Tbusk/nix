{ config, pkgs, ... }:

let
  home-manager = builtins.fetchTarball "https://github.com/nix-community/home-manager/archive/release-26.11.tar.gz";
in
{
  imports = [
    ./hardware-configuration.nix
    "${home-manager}/nixos"
  ];

  system.stateVersion = "26.11";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices."luks-dc3cfebc-0fa3-43fa-a58a-14a118a4f7ff".device =
    "/dev/disk/by-uuid/dc3cfebc-0fa3-43fa-a58a-14a118a4f7ff";
  networking.hostName = "nixos";

  networking.networkmanager.enable = true;

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";

  programs.nix-ld.enable = true;

  environment.profileRelativeEnvVars.PKG_CONFIG_PATH = [
    "/lib/pkgconfig"
    "/share/pkgconfig"
  ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = [

    # languages
    pkgs.clang
    pkgs.go_1_26
    pkgs.nodejs_24
    pkgs.vala
    pkgs.python314

    # language servers
    pkgs.vala-language-server

    # linters/formatters
    pkgs.nixfmt
    pkgs.vala-lint

    # build tools
    pkgs.autoconf
    pkgs.autoconf-archive
    pkgs.automake
    pkgs.gnumake
    pkgs.meson

    # compilers
    pkgs.gcc

    # libraries/packages
    pkgs.glib
    pkgs.glib.dev
    pkgs.glibc
    pkgs.glibc.dev
    pkgs.gobject-introspection
    pkgs.gobject-introspection.dev

    # compiler/lang/library utilities
    pkgs.bison
    pkgs.flex
    pkgs.gnum4
    pkgs.libtool
    pkgs.pkg-config
    pkgs.tree-sitter

    # langs/lsps/sdks/programming tooling
    pkgs.graphviz

    # searching
    pkgs.fd
    pkgs.fzf
    pkgs.ripgrep

    # misc system tools
    pkgs.unzip

    # docker/podman
    pkgs.docker
    pkgs.docker-buildx
    pkgs.docker-compose
    pkgs.podman
    pkgs.podman-compose

    # git
    pkgs.git
    pkgs.git-lfs
  ];

  programs.java = {
    enable = true;
    package = pkgs.openjdk21;
  };

  services.ivpn.enable = true;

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

  services.xserver.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.xserver.desktopManager.cinnamon.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users."gearv" = {
    isNormalUser = true;
    description = "gearv";
    linger = true;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      # vpn
      pkgs.ivpn
      pkgs.ivpn-ui
      pkgs.ivpn-service

      # games
      pkgs.steam

      # clipboard
      pkgs.xclip

      # software dev
      pkgs.podman-desktop
      pkgs.dbeaver-bin
      pkgs.act
      pkgs.google-cloud-sdk
      pkgs.lazygit
      pkgs.virtualbox
      pkgs.virt-manager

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

      # notes
      pkgs.helixnotes
    ];
  };

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "hm-backup";

  home-manager.users.gearv = { lib, pkgs, ... }: {
    home.stateVersion = "26.11";

    services.podman = {
      enable = true;
      autoUpdate.enable = false;
      containers.search-engine = {
        image = "docker.io/searxng/searxng:latest";
        ports = [ "127.0.0.1:8083:8080" ];
        volumes = [
          "searxng-config:/etc/searxng"
          "searxng-cache:/var/cache/searxng"
        ];
        extraConfig.Container.Pull = "missing";
      };
    };

    dconf.settings = {
      "org/gnome/terminal/legacy/keybindings" = {
        paste = "<Control>v";
      };
    };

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
        keybindings = [
          {
            key = "ctrl+v";
            command = "workbench.action.terminal.paste";
            when = "terminalFocus";
          }
        ];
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
          "workbench.editor.enablePreview" = false;
          "files.associations" = {
            "Makefile.am" = "makefile";
            "Makefile.in" = "makefile";
            "Makefile.common" = "makefile";
            "*.am" = "makefile";
            "configure.ac" = "makefile";
          };
        };
      };
    };

    programs.vscodium = {
      enable = true;
      package = null;
      profiles.default = {
        mutableUserSettings = true;
        keybindings = [
          {
            key = "ctrl+v";
            command = "workbench.action.terminal.paste";
            when = "terminalFocus";
          }
        ];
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
          "workbench.editor.enablePreview" = false;
          "files.associations" = {
            "Makefile.am" = "makefile";
            "Makefile.in" = "makefile";
            "Makefile.common" = "makefile";
            "*.am" = "makefile";
            "configure.ac" = "makefile";
          };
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

    programs.chromium = {
      enable = true;
      package = pkgs.chromium;
    };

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

      profiles.default = {
        id = 0;
        isDefault = true;
        path = "8idwhkpw.default";
        settings = {
          "browser.crashReports.unsubmittedCheck.enabled" = false;
          "browser.crashReports.unsubmittedCheck.autoSubmit2" = false;
          "browser.tabs.crashReporting.sendReport" = false;
          "browser.tabs.crashReporting.includeURL" = false;
          "browser.newtabpage.activity-stream.hideLogo" = true;
        };
      };
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  programs.chromium = {
    enable = true;
    extensions = [
      "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite
      "jnbbnacmeggbgdjgaoojpmhdlkkpblgi" # wakatime
    ];
    defaultSearchProviderEnabled = true;
    defaultSearchProviderSearchURL = "http://localhost:8083/search?q={searchTerms}";
    extraOpts = {
      DefaultSearchProviderName = "SearXNG";
      DefaultSearchProviderKeyword = "@searxng";
      RestoreOnStartup = 1;

      # reporting / Google services
      MetricsReportingEnabled = false;
      UrlKeyedAnonymizedDataCollectionEnabled = false;
      CloudReportingEnabled = false;
      DomainReliabilityAllowed = false;
      SafeBrowsingProtectionLevel = 0;
      SpellCheckServiceEnabled = false;
      TranslateEnabled = false;
      AlternateErrorPagesEnabled = false;
      NetworkPredictionOptions = 2;
      PasswordLeakDetectionEnabled = false;

      # account / sync / AI
      BrowserSignin = 0;
      SyncDisabled = true;
      GenAiDefaultSettings = 2;

      # search / new tab / shopping
      SearchSuggestEnabled = false;
      NTPCardsVisible = false;
      PromotionalTabsEnabled = false;
      ShoppingListEnabled = false;
      PaymentMethodQueryEnabled = false;
      LensDesktopNTPSearchEnabled = false;

      # privacy / background
      BlockThirdPartyCookies = true;
      BackgroundModeEnabled = false;
      DefaultBrowserSettingEnabled = false;

      AutofillSettings = [
        {
          url_pattern = "*";
          blocked_types = [ "all" ];
        }
      ];
    };
  };
}
