{ config, pkgs, inputs, ... }:

# ============================================================================
# 0. АРГУМЕНТЫ ИЗ FLAKE
# unstable и happ-nix приходят из flake.nix через specialArgs.
# В самом configuration.nix больше нет import <nixos-unstable> и fetchTarball.
# ============================================================================

{
  imports = [
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # 1. ЗАГРУЗЧИК И ЯДРО
  # ============================================================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelModules = [ "tun" ];

  # ============================================================================
  # 2. СЕТЬ И ЛОКАЛИЗАЦИЯ
  # ============================================================================
  networking.hostName = "nixos-desktop";    #Имя хоста
  networking.networkmanager.enable = true;  #Включает NetworkManager-стандартный демон управления сетью
  time.timeZone = "Europe/Moscow";          #Часовой пояс
  i18n.defaultLocale = "ru_RU.UTF-8";       #Системная локаль(язык сообщений,формат дат,кодировка)

  # ============================================================================
  # 3. UDEV И ПИТАНИЕ
  # ============================================================================
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", ATTR{idProduct}=="0608", ATTR{authorized}="0"
    ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:04:00.0", ATTR{power/control}="on"
  ''; #Отключение встроенного Bluetooth-адаптера 
  
  services.power-profiles-daemon.enable = true; #Демон профилей питания
  services.upower.enable = true;                #Демон UPower — даёт информацию о батарее/питании через D-Bus(Для виджетов батарей)
  
  # ============================================================================
  # 4. ДРАЙВЕРА (NVIDIA / BLUETOOTH)
  # ============================================================================
  hardware.graphics.enable = true;              #Включает поддержку графики(Mesa,OpenGL,Vulkan,VAAPI)
  services.xserver.videoDrivers = [ "nvidia" ]; #Указывает Xorg использовать проприетарный драйвер NVIDIA
  fonts.packages = with pkgs; [                 #Включаеn поддержку шрифтов  
    nerd-fonts.jetbrains-mono
  ];

  hardware.nvidia = {
    modesetting.enable = true;                                   #Без этого Hyprland не запустится
    powerManagement.enable = false;                              #Не включать «сон» GPU(для ноутов)
    powerManagement.finegrained = false;                         #Тонкое управление питанием(для ноутов)
    open = false;                                                #Закрытый проприетарный модуль
    nvidiaSettings = false;                                      #Не ставить nvidia-settings(GUI-утилиту).Экономит место
    package = config.boot.kernelPackages.nvidiaPackages.stable;  #Версия драйвера-stable из ядра
  };
  hardware.bluetooth.enable = true;                              #Включает BlueZ (Bluetooth-стек)
  hardware.bluetooth.powerOnBoot = true;                         #Включает адаптер при загрузке
  services.blueman.enable = true;                                #Ставит Blueman:GUI-менеджер Bluetooth
  
  # ============================================================================
  # 5. ДИСПЛЕЙНЫЙ МЕНЕДЖЕР И HYPRLAND
  # ============================================================================
  services.displayManager.sddm = {                               #SDDM-графический логин-менеджер(экран входа)
    enable = true;
    wayland.enable = true;				 	 #Запускать SDDM в Wayland-режиме
    settings = {
      Autologin = {                                              #Автоматический вход пользователя userA в сессию hyprland.desktop без ввода пароля.
        Session = "hyprland.desktop";
        User = "dedaus";
      };
    };
  };

  programs.hyprland = {
    enable = true;                                              
    xwayland.enable = true;                                      #xwayland-слой совместимости для X11-приложений
  };

  xdg.portal = {                                                 #XDG-порталы:D-Bus-интерфейсы для скриншотов,файловых диалогов,screen sharing 
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };

  # ============================================================================
  # 6. ЗВУК
  # ============================================================================
  security.rtkit.enable = true;  #rtkit—демон,дающий аудио-демонам realtime-приоритет(без задержек/треска).Нужен PipeWire
  services.pipewire = {
    enable = true;
    alsa.enable = true;          #Поддержка ALSA-приложений
    alsa.support32Bit = true;    #32-битные приложения(Steam,Wine) могут играть звук
    pulse.enable = true;         #Эмуляция PulseAudio-сокета(совместимость со старым софтом)
  };

  # ============================================================================
  # 7. ПОЛЬЗОВАТЕЛЬ И ОБОЛОЧКА
  # ============================================================================
  users.users.dedaus = {
    isNormalUser = true;
    description = "dedaus";
    extraGroups = [ "networkmanager" "wheel" "docker" ];  #Управлять сетью без sudo,запускать docker без sudo
    shell = pkgs.fish;                                    #Логин-шелл fish(путь фиксируется в /etc/passwd при активации)
  };

  programs.fish.enable = true;                            #Регистрирует fish в /etc/shells-без этого chsh/смена шелла не сработает
  programs.dconf.enable = true;                           #Включает dconf-backend для GSettings(настройки GTK-приложений).Нужен для тем,иконок,Nautilus и тд

  # ============================================================================
  # 8. NIX, DOCKER, DIREVN
  # ============================================================================
  nixpkgs.config.allowUnfree = true;                      					   #Разрешает несвободные пакеты(Steam,NVIDIA,VSCode,Chrome и тд)
    nix.settings = {
    	experimental-features = [ "nix-command" "flakes" ];   					   #Включает flakes и новые команды nix
    	substituters = ["https://cache.nixos.org" ];                                               #Откуда скачивать готовые бинарники
    	trusted-public-keys = ["cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" ]; #Ключи доверия
  };

  virtualisation.docker.enable = true;                                                             #Включает Docker (демон + CLI)

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.nix-ld.enable = true;

  # ============================================================================
  # 9. СИСТЕМНЫЕ СЕРВИСЫ
  # ============================================================================
  services.flatpak.enable = true;                                                       #Поддержка Flatpak(репозиторий приложений вне nixpkgs)
  services.journald.extraConfig = "Storage=persistent";                                 #Журнал systemd хранится на диске (/var/log/journal),а не в ОЗУ.Переживает перезагрузку-можно читать journalctl -b -1
  services.fstrim.enable = true;                                                        #Раз в неделю fstrim.timer-TRIM для SSD.Продлевает жизнь SSD и сохраняет скорость
  #services.happ.enable = true;                                                          

  systemd.user.services.polkit-gnome-authentication-agent-1 = {                         #Ваще хуй знает что тут происходит
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
    };
  };

  # ============================================================================
  # 10. ПЕРЕМЕННЫЕ ОКРУЖЕНИЯ
  # ============================================================================
  environment.sessionVariables = {        
    NIXOS_OZONE_WL = "1";                 #Electron-приложения используют Wayland-нативно
    LIBVA_DRIVER_NAME = "nvidia";         #Аппаратное видео-декодирование через NVIDIA (VAAPI)
    XDG_SESSION_TYPE = "wayland";         #Cообщает приложениям что "мы" в Wayland
    GBM_BACKEND = "nvidia-drm";           #GBM-бэкенд NVIDIA (нужен для Wayland-композиторов)
    __GLX_VENDOR_LIBRARY_NAME = "nvidia"; #GLX использует NVIDIA (для Xwayland/X11)
    XCURSOR_THEME = "capitaine-cursors";  #Тема
    XCURSOR_SIZE = "24";                  #Размер курсора(Иначе Xwayland-приложения показывают дефолт)
  };

  # ============================================================================
  # 11. ПРОГРАММЫ С НАСТРОЙКАМИ
  # ============================================================================
  programs.steam = {     
    enable = true;
    remotePlay.openFirewall = false;
    dedicatedServer.openFirewall = true;
  };
  
  programs.nano.nanorc = ''
    set linenumbers
    set numbercolor grey    
    include "${pkgs.nano}/share/nano/*.nanorc"
    include "${pkgs.nano}/share/nano/extra/*.nanorc"
  '';
  

  programs.gamemode.enable = true;  #Feral GameMode-при запуске игры(gamemoderun %command% в Steam)временно повышает CPU governor,отключает энергосбережение.Прибавка к ФПС

  # ============================================================================
  # 12. ПАКЕТЫ
  # ============================================================================
  environment.systemPackages =
    with pkgs; [     
      ripgrep  
      lazygit 
      git
      vscodium 
      dunst 
      nodejs
      go
      inputs.happ-nix.packages.${pkgs.system}.default
      inputs.prismlauncher-cracked.packages.${pkgs.system}.default 
    ];

  # ============================================================================
  # 13. ВЕРСИЯ СИСТЕМЫ
  # ============================================================================
  system.stateVersion = "26.05";
 
  environment.variables = {
  GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";
};

}
