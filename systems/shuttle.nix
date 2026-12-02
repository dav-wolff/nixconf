{ nixos-hardware, ... }:
{ config, ... }:

{
	imports = [
		nixos-hardware.nixosModules.common-gpu-nvidia-disable
	];
	
	age.secrets = {
		porkbunApiKey = {
			file = ../secrets/shuttlePorkbunApiKey.age;
			owner = "acmed";
		};
		porkbunApiSecret = {
			file = ../secrets/shuttlePorkbunApiSecret.age;
			owner = "acmed";
		};
	};
	
	boot.loader.grub = {
		enable = true;
		device = "/dev/disk/by-id/usb-WDC_WD50_00LPVX-22V0TT0_012345678994-0:0";
		extraGrubInstallArgs = ["--disk-module=native"];
	};
	
	modules = {
		networking = {
			enable = true;
			useNetworkd = true;
		};
		
		ssh.server = {
			enable = true;
			openPort = true;
		};
		waypipe.enable = true;
		hotspot.enable = true;
		opticalDrive.enable = true;
		
		email = {
			domain = "dav.dev";
			cert = "dav.dev";
		};
		
		webServer = {
			enable = true;
			baseDomain = "dav.dev";
			defaultCert = "dav.dev";
			auth.replicaDomain = "min.dav.dev";
		};
		
		acme = {
			porkbunApiKey = config.age.secrets.porkbunApiKey.path;
			porkbunApiSecret = config.age.secrets.porkbunApiSecret.path;
			certs."dav.dev".provider = "porkbun";
		};
		
		immich = {
			enable = true;
			remoteMachineLearningHost = "max";
		};
		
		speedtest = {
			enable = true;
			extraServers = ["min.dav.dev"];
		};
		
		# solitaire.web = true;
		vault.enable = true;
		vaultwarden.enable = true;
		navidrome.enable = true;
		owntracks.enable = true;
		changedetection.enable = true;
		mealie.enable = true;
		filebrowser.enable = true;
		torrent.enable = true;
		yamtrack.enable = true;
		homeAssistant.enable = true;
		
		# shuttle's cpu doesn't support x86_64-v2
		nix.overlays = [(final: prev: {
			immich-ml = prev.immich-ml.override {
				python3 = final.python3.override {
					packageOverrides = finalPy: prevPy: {
						numpy = prevPy.numpy.overrideAttrs (prevAttrs: {
							mesonFlags = (prevAttrs.mesonFlags or []) ++ [ "-Dcpu-baseline=none" ];
						});
					};
				};
			};
			# make sure alias doesn't point to old version, not sure if this is necessary
			immich-machine-learning = final.immich-ml;
		})];
	};
}
