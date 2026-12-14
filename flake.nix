{
  description = "obsidian-to-blog — Generate static HTML sites from Obsidian vaults using the Obsidian CLI";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        pkgs:
        let
          inherit (pkgs) lib;
          pnpm = pkgs.pnpm_10;

          pnpmDepsSrc = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./package.json
              ./pnpm-lock.yaml
            ];
          };

          src = lib.fileset.toSource {
            root = ./.;
            fileset = lib.fileset.unions [
              ./package.json
              ./pnpm-lock.yaml
              ./tsconfig.json
              ./tsup.config.ts
              ./src
            ];
          };

          pnpmDeps = pkgs.fetchPnpmDeps {
            pname = "obsidian-to-blog";
            version = "1.0.0";
            src = pnpmDepsSrc;
            inherit pnpm;
            fetcherVersion = 5;
            hash = "sha256-pxplumBDFsT85FIdo5lBOGAKlLrLSbwxWxhL8+KllrY=";
          };

          obsidian-to-blog = pkgs.stdenvNoCC.mkDerivation {
            pname = "obsidian-to-blog";
            version = "1.0.0";

            inherit src pnpmDeps;

            nativeBuildInputs = [
              pkgs.nodejs_24
              pnpm
              pkgs.pnpmConfigHook
              pkgs.makeBinaryWrapper
            ];

            buildPhase = ''
              runHook preBuild
              pnpm build
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              pnpm prune --prod --ignore-scripts

              mkdir -p "$out/lib/obsidian-to-blog" "$out/bin"
              cp -r dist package.json node_modules "$out/lib/obsidian-to-blog/"

              makeBinaryWrapper "${lib.getExe pkgs.nodejs_24}" "$out/bin/obsidian-to-blog" \
                --add-flags "$out/lib/obsidian-to-blog/dist/index.js"

              runHook postInstall
            '';

            meta = {
              description = "Generate static HTML sites from Obsidian vaults using the Obsidian CLI";
              mainProgram = "obsidian-to-blog";
              platforms = lib.platforms.unix;
            };
          };
        in
        {
          inherit obsidian-to-blog;
          default = obsidian-to-blog;
        }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nodejs_24
            pkgs.pnpm_10
          ];
        };
      });
    };
}
