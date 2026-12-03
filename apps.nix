{ pkgs, ... }:
let
  ### --- Custom Scripts as Nix Packages ---
  rif = pkgs.writeShellScriptBin "rif" ''
    FIND=$1; REPLACE=$2
    echo "Replacing $FIND with $REPLACE in:"
    ${pkgs.silver-searcher}/bin/ag --hidden -lQ "$FIND"
    ${pkgs.silver-searcher}/bin/ag --hidden -lQ "$FIND" | xargs ${pkgs.gnused}/bin/sed -i '.bak' "s/$FIND/$REPLACE/g"
  '';

  fsb = pkgs.writeShellScriptBin "fsb" ''
    pattern=$*
    branches=$(git branch --all | ${pkgs.gawk}/bin/awk 'tolower($0) ~ /'"$pattern"'/') &&
    branch=$(echo "$branches" | ${pkgs.fzf}/bin/fzf --reverse -1 -0 +m) &&
    git checkout $(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")
  '';

  fshow = pkgs.writeShellScriptBin "fshow" ''
    git log --graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" | ${pkgs.fzf}/bin/fzf --ansi --no-sort --reverse --tiebreak=index \
      --preview 'git show --color=always $(echo {} | grep -o "[a-f0-9]{7}" | head -1 )' \
      --bind "ctrl-o:become:(echo {} | grep -o '[a-f0-9]{7}' | head -1 | xargs git checkout)" \
      --bind "ctrl-m:execute:(echo {} | grep -o '[a-f0-9]{7}' | head -1 | xargs -I % sh -c 'git show --color=always % | less -R')"
  '';

  git-fuzzy-pkg = pkgs.stdenv.mkDerivation {
    pname = "git-fuzzy";
    version = "94994df";
    src = pkgs.fetchFromGitHub {
      owner = "bigH";
      repo = "git-fuzzy";
      rev = "94994df792eb16638aea9a9726eac321bb6da2ca";
      sha256 = "sha256-T2jbMMNckTLN7ejH+Fl2T4wAALGExiE3+DohZjxa1y4=";
    };
    nativeBuildInputs = [ pkgs.makeWrapper ];
    installPhase = ''
      mkdir -p $out/bin $out/share/git-fuzzy
      cp -r * $out/share/git-fuzzy/
      makeWrapper $out/share/git-fuzzy/bin/git-fuzzy $out/bin/git-fuzzy \
        --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.bc pkgs.git pkgs.fzf pkgs.coreutils ]}
    '';
  };
in
{
  home.packages = with pkgs; [
    # --- Custom Scripts ---
    rif
    fsb
    fshow
    git-fuzzy-pkg

    # --- Scala ---
    sbt
    scala-cli
    coursier
    scalafmt

    # --- Language Servers (LSPs) for Neovim ---
    pyright
    typescript-language-server
    gopls
    rust-analyzer
    jdt-language-server
    metals
    nixpkgs-fmt

    # --- Core Shell & Navigation ---
    blesh
    bash-completion
    fzf
    fzf-git-sh
    zoxide
    direnv
    eza
    bat
    fd
    jq
    yq
    silver-searcher
    gnused
    gawk

    # --- Dev & DevOps Tools ---
    krew
    kubectl
    kubectx
    kubelogin
    kubernetes-helm
    k9s
    lazydocker
    azure-cli
    gh
    colima
    docker
    docker-compose
    docker-buildx
    git

    ldns
    cowsay
    lolcat
    microsocks

    # --- Editors & System ---
    vim
    helix
    btop
    fastfetch
    httpie
    wget
    watch
    wrk
    yazi
    delta
    glow
    gitu
    tree

    # --- AI ---
    ollama
    github-copilot-cli

    (google-cloud-sdk.withExtraComponents [
      google-cloud-sdk.components.gke-gcloud-auth-plugin
    ])
  ];
}
