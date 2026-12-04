# Adobe-specific access & tooling: ScaleFT/Okta ASA, Teleport, internal credentials and Homebrew tap.
{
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
        trusted = true;
      }
      {
        name = "AdobeManagedServices-Innovation/tap";
        clone_target = "git@github.com:AdobeManagedServices-Innovation/homebrew-tap.git";
        force_auto_update = true;
        trusted = true;
      }
    ];
    brews = [ 
      "oneadobe/ams-homebrew/amstool" 
      "AdobeManagedServices-Innovation/tap/amstool-rs"
    ];
    casks = [ "okta-advanced-server-access" ];
  };

  nix-homebrew.trust.taps = [ 
    "OneAdobe/ams-homebrew"
    "AdobeManagedServices-Innovation/tap"
  ];

  home-manager.users.${user} =
    { config, ... }:
    {
      programs.ssh.extraConfig = builtins.replaceStrings [ "@home@" ] [ config.home.homeDirectory ] (
        builtins.readFile ./ssh-config
      );

      programs.zsh.initContent = builtins.readFile ./sft-connect.zsh;
    };
}
