{ pkgs, wrapperModules, ... }:

wrapperModules.fuzzel.apply {
	inherit pkgs;
	
	settings = {
		main = {
			terminal = "alacritty --class '{cmd}' --title '{cmd}' -e {cmd}";
			font = "monospace:size=13";
		};
		colors = {
			background = "00000060";
			text = "a7c6dbff";
			prompt = "3bffa3ff";
			placeholder = "a7c6dbaa";
			input = "ffffffff";
			match = "ff6b97ff";
			selection = "3045b0a0";
			selection-text = "ffffffff";
			selection-match = "ff6b97ff";
			counter = "ffffffff";
			border = "ffed3388";
		};
		border = {
			width = 2;
			radius = 14;
			selection-radius = 5;
		};
	};
}
