{ self, wrappers, ... } @ inputs:

let
	lib = inputs.nixpkgs.lib;
	
	# nixpkgs-pinned = [pinned-packages];
	pinnedPackages = {
		# update immich less often to avoid expensive rebuild
		nixpkgs-immich = ["immich" "immich-ml" "immich-machine-learning" "immich-cli"];
		# security update for nginx
		nixpkgs-nginx = ["nginx" "nginxMainline" "nginxStable"];
		# debug postgresql crashes
		nixpkgs-postgresql = [
			"postgresql"
			"postgresql_15"
			"postgresql_16"
			"postgresql_17"
			"postgresql_18"
			"postgresql_19"
			"postgresql_jit"
			"postgresql_15_jit"
			"postgresql_16_jit"
			"postgresql_17_jit"
			"postgresql_18_jit"
			"postgresql_19_jit"
			"postgresqlPackages"
			"postgresql15Packages"
			"postgresql16Packages"
			"postgresql17Packages"
			"postgresql18Packages"
			"postgresql19Packages"
		];
	};
in {
	pinnedPackages = final: prev: lib.concatMapAttrs (input: packages:
		builtins.listToAttrs (map (package: (
			lib.nameValuePair package inputs.${input}.legacyPackages.${final.stdenv.hostPlatform.system}.${package}
		)) packages)
	) pinnedPackages;
	
	utils = final: prev: let
		inherit (prev) callPackage;
	in {
		unindent = assert !(prev ? unindent); callPackage ./utils/unindent.nix {};
		writeNuScript = assert !(prev ? writeNuScript); callPackage ./utils/writeNuScript.nix {};
		wrapPackage = callPackage ./utils/wrap-package.nix {};
	};
	
	extraPackages = final: prev: let
		system = final.stdenv.hostPlatform.system;
	in {
		psysonic = inputs.psysonic.packages.${system}.psysonic;
		# make sure not to override existing packages, which others might depend on
		ndent = assert !(prev ? ndent); inputs.ndent.packages.${system}.ndent;
		journal = assert !(prev ? journal); inputs.journal.packages.${system}.journal;
		yamtrack = inputs.nixpkgs-yamtrack.legacyPackages.${system}.yamtrack;
		# TODO: remove if acmed is available on nixpkgs
		acmed = prev.callPackage ./packages/acmed.nix {
			acceptLetsencryptTerms = true;
		};
		# TODO: remove if overlay works again
		solitaire = assert !(prev ? solitaire); prev.lib.makeScope prev.newScope (self: {
			cards = inputs.solitaire.packages.${system}.cards;
			native = inputs.solitaire.packages.${system}.native;
			web = inputs.solitaire.packages.${system}.web;
		});
		# TODO: remove if overlay works again
		vault-rs = assert !(prev ? vault-rs); inputs.vault.packages.${system}.default;
	};
	
	configuredPackages = final: prev: let
		inherit (prev) callPackage;
		lib = final.lib;
		wlib = wrappers.lib;
		wrapperModules = wrappers.wrapperModules // {
			zellij = (import ./extraWrappers/zellij.nix) {
				inherit lib wlib;
			};
		};
		wrapper = path: let
			makeWrapper = args: (import path ({
				inherit wrapperModules;
				pkgs = final;
			} // args)).wrapper;
			makeOverridable = args: (makeWrapper args) // {
				override = newArgs: makeOverridable (args // newArgs);
			};
		in makeOverridable;
	in {
		configured = assert !(prev ? configured); {
			helix = wrapper ./wrappedPackages/helix.nix {};
			alacritty = wrapper ./wrappedPackages/alacritty.nix {
				shell = final.configured.nushell;
			};
			nushell = wrapper ./wrappedPackages/nushell.nix {};
			fuzzel = wrapper ./wrappedPackages/fuzzel.nix {};
			zellij = wrapper ./wrappedPackages/zellij.nix {};
			jujutsu = wrapper ./wrappedPackages/jujutsu.nix {};
			
			zsh = callPackage ./wrappedPackages/zsh.nix {
				inherit (wlib) wrapPackage;
			};
		};
	};
	
	packages = final: prev: {
		owntracks-recorder = prev.callPackage ./packages/owntracks-recorder.nix {};
		owntracks-frontend = prev.callPackage ./packages/owntracks-frontend.nix {};
	};
	
	overrides = final: prev: {
		authing = prev.authing.override {
			env = {
				RUST_BACKTRACE = "1";
				AUTHING_LOG = "DEBUG";
			};
		};
		immich = prev.immich.overrideAttrs (prevAttrs: {
			src = inputs.immich;
			version = (lib.importJSON "${inputs.immich}/server/package.json").version;
			# pnpmDeps = prevAttrs.pnpmDeps.override {
			# 	src = inputs.immich;
			# 	hash = "";
			# };
		});
		immich-cli = prev.immich-cli.override {
			inherit (prev) immich;
		};
	};
	
	default = inputs.nixpkgs.lib.composeManyExtensions [
		self.overlays.pinnedPackages
		inputs.agenix.overlays.default
		inputs.nix-minecraft.overlays.default
		# TODO: enable if it works again
		# inputs.vault.overlays.default
		# TODO: enable if it works again
		# inputs.solitaire.overlays.default
		inputs.simplewall.overlays.default
		inputs.backy.overlays.default
		inputs.linky.overlays.default
		inputs.authing.overlays.authing-pinned
		self.overlays.utils
		self.overlays.extraPackages
		self.overlays.configuredPackages
		self.overlays.packages
		self.overlays.overrides
	];
}
