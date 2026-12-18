{ config, lib, ... }:

let
	cfg = config.modules.navidrome;
	inherit (config) ports;
in {
	options.modules.navidrome = {
		enable = lib.mkEnableOption "navidrome";
		volume = lib.mkOption {
			type = lib.types.str;
		};
	};
	
	config = lib.mkIf cfg.enable {
		modules.webServer.hosts.navidrome = {
			subdomain = "music";
			proxyPort = ports.navidrome;
			
			locations."/".extraConfig = ''
				proxy_set_header Sec-Fetch-Site "";
				proxy_set_header Referer "";
			'';
			
			locations."= /auth/login" = {
				extraConfig = ''
					# need to use try_files instead of return so the auth request can run first
					try_files "" @dummy_login;
				'';
			};
			
			locations."@dummy_login" = {
				auth = false;
				extraConfig = "internal;";
				# return 200 so clients don't think that login faile
				# add dummy data so clients don't fail parsing the response
				# https://github.com/navidrome/navidrome/blob/cc3cca607749dc086480f1af078fbbeb3fac2bdb/server/auth.go#L66-L95
				headers.content-type = "application/json";
				staticTextExpandVariables = true;
				staticText = builtins.toJSON {
					id = "-";
					name = "$authing_name";
					username = "$authing_user";
					isAdmin = false;
					subsonicSalt = "-";
					subsonicToken = "-";
					token = "-";
				};
			};
			
			authing = {
				intercept_user = "u";
				intercept_password = "p";
				intercept_separator = ":";
				share_link = {
					check_regex = "^/share/[a-zA-Z0-9]+$";
					allow_regex = "^/share/";
					redirect = "http://127.0.0.1:${toString ports.navidrome}";
				};
			};
		};
		
		services.navidrome = {
			enable = true;
			settings = {
				Port = ports.navidrome;
				MusicFolder = "${cfg.volume}/music";
				DataFolder = "${cfg.volume}/data";
				CacheFolder = "${cfg.volume}/cache";
				ReverseProxyWhitelist = "127.0.0.1/32";
				BaseUrl = "https://${config.modules.webServer.hosts.navidrome.domain}";
				EnableSharing = true;
				EnableUserEditing = false;
				AutoImportPlaylists = false;
				DefaultTheme = "Nord";
				Inspect.Enabled = false;
				Scanner.PurgeMissing = "always";
				Plugins.Enabled = false;
			};
		};
		
		# access to music library
		users.groups.music = {
			members = ["dav" "navidrome"];
		};
		systemd.services.navidrome.serviceConfig.BindReadOnlyPaths = [
			"/vol/navidrome/soundtracks"
			"/vol/filebrowser"
		];
	};
}
