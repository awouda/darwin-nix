{ pkgs, ... }:
let
  ### --- Custom Scripts as Nix Packages ---

  fshow = pkgs.writeShellScriptBin "fshow" ''
    ${pkgs.git}/bin/git log --graph --color=always --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" | ${pkgs.fzf}/bin/fzf --ansi --no-sort --reverse --tiebreak=index \
      --preview '${pkgs.git}/bin/git show --color=always $(echo {} | ${pkgs.gnugrep}/bin/grep -oE "[a-f0-9]{7,}" | head -1)' \
      --bind "ctrl-o:become:(echo {} | ${pkgs.gnugrep}/bin/grep -oE '[a-f0-9]{7,}' | head -1 | xargs ${pkgs.git}/bin/git checkout)" \
      --bind "ctrl-m:execute:(echo {} | ${pkgs.gnugrep}/bin/grep -oE '[a-f0-9]{7,}' | head -1 | xargs -I % sh -c '${pkgs.git}/bin/git show --color=always % | less -R')"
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
    ripgrep

    # --- AI ---
    ollama
    github-copilot-cli

    (google-cloud-sdk.withExtraComponents [
      google-cloud-sdk.components.gke-gcloud-auth-plugin
    ])
  ];
}
