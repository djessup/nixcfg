# Adobe-specific access & tooling: ScaleFT/Okta ASA, Teleport, internal credentials and Homebrew tap.
{
  config,
  pkgs,
  user,
  ...
}:
{
  # Credentials for internal services, exported to shells as env vars
  local.secrets = {
    artifactory-corp-user.env = "ARTIFACTORY_USER";
    artifactory-corp-token.env = "ARTIFACTORY_TOKEN";
    jira-corp-user.env = "JIRA_USER";
    jira-corp-token.env = "JIRA_TOKEN";
    confluence-corp-user.env = "CONFLUENCE_USER";
    confluence-corp-token.env = "CONFLUENCE_TOKEN";
    amsauto-jenkins-api-user.env = "AMSAUTO_JENKINS_API_USER";
    amsauto-jenkins-api-token.env = "AMSAUTO_JENKINS_API_TOKEN";
  };

  homebrew = {
    taps = [
      {
        name = "OneAdobe/ams-homebrew";
        clone_target = "git@github.com:OneAdobe/ams-homebrew.git";
        force_auto_update = true;
      }
    ];
    brews = [ "oneadobe/ams-homebrew/amstool" ];
    casks = [ "okta-advanced-server-access" ];
  };
  nix-homebrew.trust.taps = [ "OneAdobe/ams-homebrew" ];

  home-manager.users.${user} =
    { config, ... }:
    {
      programs.ssh.extraConfig = ''
        # ScaleFT/Okta Advanced Server Access configuration
        Match exec "/usr/local/bin/sft resolve -q %h"
          ProxyCommand "/usr/local/bin/sft" proxycommand %h
          UserKnownHostsFile "~/Library/Application Support/ScaleFT/proxycommand_known_hosts"

        # Teleport Vnet configuration
        Include "${config.home.homeDirectory}/.tsh/vnet_ssh_config"
      '';

      programs.zsh.initContent = ''
        function sft-connect() {
          local query=$1
          local target=$(sft list-servers -columns hostname | grep $query | head -n1)
          if [[ -z "''${target}" ]]; then
            echo "No matching server found"
            return 1
          fi
          echo "Connecting to ''${target}"
          sft ssh "''${target}"
        }
      '';
    };
}
