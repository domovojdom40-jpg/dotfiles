{ config, pkgs, inputs, ... }:

{
  imports = [
  inputs.noctalia.homeModules.default
  
  ];
  
  home.username = "dedaus"; 
  home.homeDirectory = "/home/dedaus";
  home.stateVersion = "26.05"; 

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
  	fastfetch
	ripgrep
  	btop
	cava
	lsd
	fd
	wget
	nvme-cli 
	cbonsai 
	corefonts
	vista-fonts
	google-fonts
	noto-fonts 
	noto-fonts-cjk-sans
	speedcrunch
	liberation_ttf 
	dejavu_fonts
	telegram-desktop
	obsidian
	vesktop
	onlyoffice-desktopeditors
	nautilus
	dialect
	grim 
	slurp
	wl-clipboard
	nwg-look
	papirus-icon-theme
	capitaine-cursors
	pamixer
	awww
	polkit_gnome
	jdk 
	tailscale
	godot_4 
	docker-compose 
	openssl
	opencode
	appimage-run
	gh
	bat
  ];
 
  programs.git = {
	enable = true;
	settings = {
	   user = {
	     name = "dedaus";
    	     email = "239140920+domovojdom40-jpg@users.noreply.github.com";
	   };
           credential.helper = "!gh auth git-credential";
        };
  };
  
  programs.noctalia = {
	enable = true;
	settings = builtins.fromTOML (builtins.readFile ./noctalia/settings.toml);
  };

  programs.zoxide = {
  	enable = true;
  	enableFishIntegration = true;
  };
  
  programs.kitty = {
	enable = true;

	font = { 
	  name = "JetBrainsMono Nerd Font";
	  size = 11;
        };
	
	settings = {
    	  bold_font = "auto";
    	  italic_font = "auto";
   	  bold_italic_font = "auto";
    	  disable_ligatures = "never";
    	  font_size = 11.0;
    	  background_opacity = "0.9";
	  cursor_shape = "beam";
    	  cursor_trail = 1;
  	  window_margin_width = 4;
  	  confirm_os_window_close = 0;
  	  shell = "fish";
  	  copy_on_select = "yes";
  	  shell_integration = "enabled"; 
          include = "themes/noctalia.conf";
          extraConfig = ''
             mouse_map left press ungrabbed mouse_selection normal
             mouse_map left release ungrabbed mouse_click_url_or_select_toggle copy_to_clipboard
             map ctrl+v paste_from_clipboard
             map ctrl+m paste_from_clipboard
          '';
        };
  };

  programs.fish = {
  	enable = true;
  	
       	interactiveShellInit = ''
       	  set -g fish_greeting ""
          fastfetch
        '';  
       	
  	shellAliases = {
       	  code = "codium";
       	  ls = "lsd";
       	  l = "lsd -l";
       	  la = "lsd -a";
       	  lla = "lsd -la";
       	  lt = "lsd --tree";
       	  cat = "bat";
        };
  };
   
  programs.bat = {
    	enable = true;
        config = {
      	  theme = "TwoDark";
          style = "numbers,changes";
          squeeze-blank = true;
          paging = "never"; 
        };
    };

  programs.fzf = {
  	enable = true;
  	enableFishIntegration = true; #Включает горячие клавиши (Ctrl+T, Ctrl+R) для Fish
  	defaultOptions = [
     	  "--height 40%"        #Занимает 40% экрана снизу
      	  "--layout=reverse"    #Список идет сверху вниз
    	  "--border"            #Рисует рамку
    ];	
  }; 
  
  programs.firefox = {
    enable = true;
    languagePacks = [ "ru" "en-US" ];
    
    profiles.default = {
      settings = {
      	"browser.startup.page" = 3;
        "browser.startup.homepage" = "https://google.com";
        "toolkit.telemetry.enabled" = false;
        "toolkit.telemetry.unified" = false;
        "datareporting.healthreport.uploadEnabled" = false;
        "app.shield.optoutstudies.enabled" = false;
        "gfx.webrender.all" = true;
        "media.ffmpeg.vaapi.enabled" = true;
	"extensions.autoDisableScopes" = 0;
        
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
       
        "extensions.pocket.enabled" = false;
        
        "app.normandy.enabled" = false;
        "app.normandy.api_url" = "";
         
        #Отключить Геолакацию
        #"geo.enabled" = false;
        
        "network.http.pipelining" = true;
        "network.http.proxy.pipelining" = true;
        "network.http.pipelining.maxrequests" = 8;
      };
      
      extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
        ublock-origin
        sponsorblock
        darkreader
      ];

      search = {
        default = "ddg";
        engines = {
          "Nix Packages" = {
            urls = [{ template = "https://search.nixos.org/packages?query={searchTerms}"; }];
            icon = "https://nixos.org/favicon.png";
          };
        };
      };
    };
  };
    
  programs.ripgrep = {
    enable = true;
    arguments = [
      "--hidden"                 
      "--glob=!.git/*" #Игнорировать папку .git
      "--line-number"            
      "--no-ignore"              
      #"--binary"             
    ];
  };

}




