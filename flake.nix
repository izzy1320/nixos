{
  description = "My NixOS Configuration";
  inputs = {
	nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
	umbriel.url = "github:noctalia-dev/umbriel";
	luciole.url = "github:noctalia-dev/luciole";
  };

  outputs = { self, nixpkgs, umbriel, ... }@inputs: {
	nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
		system = "x86_64-linux";
		specialArgs = { inherit inputs; };

		modules = [
			./configuration.nix
		];
		};
	};
}
