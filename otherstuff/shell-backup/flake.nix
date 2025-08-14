{
	description = "Acheron quickshell configuration flake";

	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

		quickshell = {
			url = "github:quickshell-mirror/quickshell/v0.2.0";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { self, nixpkgs, quickshell, ... } @ inputs: let
		system = "x86_64-linux";
		pkgs = nixpkgs.legacyPackages.x86_64-linux;
	in {
		packages.${system} = {
			default = pkgs.writeShellScriptBin "quickshell" ''${quickshell.packages.${system}.default}/bin/quickshell -p .'';
		};

		apps.${system}.default = {
			type = "app";
			program = "${self.packages.${system}.default}/bin/quickshell";
		};
	};
}
