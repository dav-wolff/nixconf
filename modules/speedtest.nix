{ config, lib, ... }:

let
	cfg = config.modules.speedtest;
	inherit (config) ports;
in {
	options.modules.speedtest = {
		enable = lib.mkEnableOption "speedtest";
		extraServers = lib.mkOption {
			type = lib.types.listOf lib.types.str;
			default = [];
		};
	};
	
	config = lib.mkIf cfg.enable {
		modules.webServer.hosts.speedtest = {
			subdomain = "speed";
			headers = {
				content-security-policy = "frame-ancestors 'none'; default-src 'self' 'unsafe-inline' 'wasm-unsafe-eval' data: blob:"
					+ lib.concatMapStrings (baseDomain: " speed.${baseDomain}") cfg.extraServers;
				# TODO: should this one be used?
				access-control-allow-origin = "*";
			};
			locations = {
				"/" = {
					files = config.services.librespeed.settings.assets_path;
					immutable = false;
				};
				"= /servers.json" = {
					staticText = builtins.toJSON config.services.librespeed.frontend.servers;
				};
				"/backend/" = {
					proxyPort = ports.librespeed;
					extraConfig = ''
						# client_max_body_size 10000M;
						client_max_body_size 0;
						proxy_buffering off;
						proxy_request_buffering off;
						gzip off;
						brotli off;
						# zstd is not enabled, will produce an error
						# zstd off;
					'';
				};
			};
			extraConfig = ''
				# necessary for auth_requests
				client_max_body_size 0;
			'';
		};
		
		services.librespeed = {
			enable = true;
			settings = {
				listen_port = ports.librespeed;
				database_type = "none";
				ipinfo_api_key = "";
				stats_password = "";
			};
			frontend = {
				enable = true;
				useNginx = false;
				contactEmail = "david@dav.dev";
				servers = let
					servers = [config.modules.webServer.baseDomain] ++ cfg.extraServers;
				in lib.map (baseDomain: {
					name = baseDomain;
					server = "https://speed.${baseDomain}";
				}) servers;
			};
		};
	};
}
