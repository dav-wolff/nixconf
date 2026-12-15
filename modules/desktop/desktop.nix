{ config, lib, pkgs, ... }:

let
	cfg = config.modules.desktop;
in {
	options.modules.desktop.enable = lib.mkEnableOption "desktop";
	
	config = lib.mkIf cfg.enable {
		modules.fonts.enable = true;
		modules.waypipe.enable = true;
		modules.niri.enable = true;
		services.displayManager.defaultSession = "niri";
		
		services.displayManager.sddm.enable = true;
		services.displayManager.sddm.wayland.enable = true;
		
		# Keep plasma as an option for now
		services.desktopManager.plasma6.enable = true;
		
		services.xserver.xkb = {
			layout = "us";
			variant = "altgr-intl";
		};
		
		services.pulseaudio.enable = false;
		security.rtkit.enable = true;
		services.pipewire = {
			enable = true;
			alsa.enable = true;
			alsa.support32Bit = true;
			pulse.enable = true;
			# If you want to use JACK applications, uncomment this
			#jack.enable = true;
		};
		
		programs.kdeconnect.enable = true;
		programs.localsend.enable = true;
		
		environment.systemPackages = with pkgs; [
			luciole
		];
		
		xdg.portal = {
			extraPortals = [
				pkgs.luciole
				pkgs.xdg-desktop-portal-gtk
			];
			config = {
				common = {
					default = ["gtk"];
					"org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
				};
				niri = {
					"org.freedesktop.impl.portal.FileChooser" = lib.mkForce ["luciole" "gtk"];
				};
			};
		};
		
		users.users.dav.packages = with pkgs; [
			firefox
			kdePackages.kate
			discord
			telegram-desktop
			feishin
			# TODO: reenable
			# https://github.com/NixOS/nixpkgs/issues/526914
			# bitwarden-desktop
			thunderbird
			protonmail-desktop
			configured.alacritty
			mpv
			beets
			gocryptfs
		];
		
		virtualisation.waydroid = {
			enable = true;
			package = pkgs.waydroid-nftables;
		};
		
		services.earlyoom = {
			enable = true;
			# TODO: doesn't seem to be working right now
			enableNotifications = true;
			freeMemThreshold = 8;
			freeMemKillThreshold = 3;
			extraArgs = [
				"--ignore-root-user"
				"--ignore"
				"^niri$"
			];
		};
	};
}
