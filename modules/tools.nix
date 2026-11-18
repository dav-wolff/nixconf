{ pkgs, ... }:

{
	environment.systemPackages = with pkgs; [
		rbw
		backy
		ndent
		journal
		ncdu
		xh
		dysk
		rclone
		btop
		sshfs
		bindfs
		flac
	];
}
