# General-purpose developer tooling that doesn't belong to a language or cloud.
{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    asciinema # Terminal recorder
    bashly # Bash CLI framework
    bats # Bash test harness
    circleci-cli
    doxygen
    graphviz
    makerpm # Simple rpm builder
    nfpm # deb/rpm builder
    openssl
    plantuml
    prek # Rust pre-commit alternative
    rlwrap
    shellcheck
    shfmt
    sonar-scanner-cli
    trunk-io # Polyglot linter/formatter
  ];

  homebrew.brews = [
    "act" # Run GitHub Actions locally
    "tombi" # TOML toolkit
  ];
}
