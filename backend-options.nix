{
  lib,
  config,
  ...
}:
with lib; let
  cfg = config;
  serverConfigOptions = {
    ServerName = mkOption {
      type = types.str;
      default = "MyServer";
    };
    ServerMessage = mkOption {
      type = types.str;
      default = "Welcome!\nHave fun!";
    };
    Password = mkOption {
      type = types.str;
      default = "";
    };
    MaxPlayers = mkOption {
      type = types.ints.positive;
      default = 10;
    };
    MaxVehiclePerPlayer = mkOption {
      type = types.ints.positive;
      default = 5;
    };
    bAllowPlayerToJoinWithCompanyVehicles = mkOption {
      type = types.bool;
      default = true;
    };
    bAllowAdminToRemoveAdmin = mkOption {
      type = types.bool;
      default = true;
    };
    bAllowPoliceVehicleByPlayerRole = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Set 'true' to restrict police vehicles by player role; 'false' allows
        any player. Only PoliceRolePlayers entries get police-role permissions
        when true.
      '';
    };
    PoliceRolePlayers = mkOption {
      type = types.listOf (types.submodule {
        options = {
          UniqueNetId = mkOption {
            type = types.str;
            description = "The steam id of the player";
          };
          Nickname = mkOption {
            type = types.str;
            description = "The in-game nickname of the player";
          };
        };
      });
      default = [];
      description = ''
        Players who receive the police role permissions. Only used when
        bAllowPoliceVehicleByPlayerRole is true.
      '';
    };
    bAllowCorporation = mkOption {
      type = types.bool;
      default = true;
    };
    bAllowCompanyAIDriver = mkOption {
      type = types.bool;
      default = true;
    };
    MaxHousingPlotRentalPerPlayer = mkOption {
      type = types.ints.unsigned;
      default = 1;
    };
    MaxHousingPlotRentalDays = mkOption {
      type = types.ints.positive;
      default = 7;
    };
    HousingPlotRentalPriceRatio = mkOption {
      type = types.numbers.nonnegative;
      default = 0.1;
    };
    bAllowModdedVehicle = mkOption {
      type = types.bool;
      default = false;
      description = "Set this to 'false' to despawn vehicles altered by an external program";
    };
    NPCVehicleDensity = mkOption {
      type = types.numbers.nonnegative;
      default = 0.5;
    };
    NPCPoliceDensity = mkOption {
      type = types.numbers.nonnegative;
      default = 0.0;
    };
    bEnableHostWebAPIServer = mkOption {
      type = types.bool;
      default = true;
    };
    bSendCrashReports = mkOption {
      type = types.bool;
      default = false;
    };
    HostWebAPIServerPassword = mkOption {
      type = types.str;
      default = "hackme";
    };
    HostWebAPIServerPort = mkOption {
      type = types.port;
      default = 8080;
    };
    Admins = mkOption {
      type = types.listOf (types.submodule {
        options = {
          UniqueNetId = mkOption {
            type = types.str;
            description = "The steam id of the player";
          };
          Nickname = mkOption {
            type = types.str;
            description = "The in-game nickname of the player";
          };
        };
      });
      default = [];
    };
  };
  backendOptions = {
    enable = mkEnableOption "motortown server";
    enableMods = mkEnableOption "mods";
    mapName = mkOption {
      type = types.str;
      default = "Jeju_World";
      description = "Map to load at launch. Stock maps use the short name (\"Jeju_World\"); mod maps use the package path (e.g. \"/Game/Mods/C1/Maps/C1\"). The \"?listen?\" suffix is appended automatically.";
    };
    modVersion = mkOption {
      type = types.str;
      default = "v0.7.5";
    };
    enableLogStreaming = mkEnableOption "log streaming";
    logsTag = mkOption {
      type = types.str;
      default = "mt-server";
    };
    enableExternalMods = mkOption {
      type = types.attrsOf types.bool;
      default = {};
    };
    engineIni = mkOption {
      type = types.str;
      default = "";
    };
    maxFps = mkOption {
      type = types.ints.positive;
      default = 120;
      description = "Maximum server FPS (t.MaxFPS in Engine.ini)";
    };
    postInstallScript = mkOption {
      type = types.str;
      default = "";
    };
    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Open the require ports for the game server";
    };
    port = mkOption {
      type = types.int;
      default = 7777;
    };
    queryPort = mkOption {
      type = types.int;
      default = 27015;
    };
    user = mkOption {
      type = types.str;
      default = "steam";
      description = "The OS user that the process will run under";
    };
    stateDirectory = mkOption {
      type = types.str;
      default = "motortown-server";
      description = "The path where the server will be installed (inside /var/lib)";
    };
    betaBranch = mkOption {
      type = types.str;
      default = "beta";
    };
    betaBranchPassword = mkOption {
      type = types.str;
      default = "motortowndedi";
    };
    restartSchedule = mkOption {
      type = types.str;
      default = "Mon,Thu *-*-* 08:30:00";
      description = "The scheduled restart time(s), in systemd OnCalendar format: https://man.archlinux.org/man/systemd.time.7#CALENDAR_EVENTS";
    };
    keepServerLogs = mkOption {
      type = types.int;
      default = 10;
      description = "Number of most-recent ServerLog/*.log files to keep before archiving older ones on each server start. Caps rsyslog imfile's fopen count so it can't hit the fd soft-limit and silently stop tailing the live game log (which breaks game-chat -> Discord forwarding).";
    };
    keepUe4ssLogBackups = mkOption {
      type = types.int;
      default = 7;
      description = "Number of most-recent UE4SS.<timestamp>.log backups to keep in MotorTown/Binaries/Win64; older ones are deleted on each server start. The preStart backs up UE4SS.log on every start and previously never cleaned up — the pile grew to 64G and filled the root disk, which fails the preStart cp and strands the service in a failed state.";
    };
    restartAnnouncementSchedule = mkOption {
      type = types.str;
      default = "Mon,Thu *-*-* 08:15,25,29";
      description = "The scheduled restart announcement time(s), in systemd OnCalendar format: https://man.archlinux.org/man/systemd.time.7#CALENDAR_EVENTS";
    };
    restartMessage = mkOption {
      type = types.str;
      default = "The server will restart in $minutes minutes. You can rejoin 5 minutes after that";
    };
    dedicatedServerConfig = mkOption {
      type = types.submodule {options = serverConfigOptions;};
      description = "DedicatedServerConfig.json. See the README in the dedi files.";
      default = null;
    };
    environment = mkOption {
      type = types.attrsOf types.str;
      description = "The runtime environment";
      default = {};
    };
    credentialsFile = mkOption {
      type = types.path;
      description = "An environment file containing STEAM_USERNAME and STEAM_PASSWORD";
    };
    relpServerHost = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "The RELP server host to send logs to";
    };
    relpServerPort = mkOption {
      type = types.int;
      default = 2514;
      description = "The RELP server port to send logs to";
    };
    discordWebhookEnvironmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Path to env file containing DISCORD_ERRORS_WEBHOOK for crash notifications";
    };
  };
in {
  options = backendOptions;
}
