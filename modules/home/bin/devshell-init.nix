{ ... }:
{
  flake.homeManagerModules.devshell-init =
    { pkgs, flakePath, ... }:
    let
      devshell-init = pkgs.writeShellApplication {
        name = "devshell-init";

        runtimeInputs = with pkgs; [
          direnv
          nix
          git
        ];

        text = ''
          template=false
          git=false
          name=""

          for arg in "$@"; do
            case "$arg" in
              template|--template|--temp|-t) template=true ;;
              git|--use-git|--git|-g) git=true ;;
              *) name="$arg" ;;
            esac
          done

          if $template && $git; then
            echo "Please choose between local template or remote"
            exit 1
          fi

          if [ -f "./flake.nix" ]; then
            flake=".#$name"
          elif [ -z "$name" ]; then
            echo "No flake defined"
            exit 1
          elif $git; then
            flake="github:the-nix-way/dev-templates#$name"
          else
            flake="${flakePath}#$name"
          fi

          if $git; then
            nix flake init --template "$flake"
          elif $template; then
            nix flake init --template "$flake"
            echo "use flake" > .envrc
          else
            echo "use flake \"$flake\"" > .envrc
          fi
          direnv allow
        '';
      };
    in
    {
      home.packages = [ devshell-init ];
    };
}
