{ pkgs, user, ... }:
{
  home-manager.users.${user} = {
    home.packages = with pkgs; [
      colima # Container runtime VM
      docker-compose
    ];

    home.shellAliases.docker-clean = "docker rmi $(docker images -f 'dangling=true' -q)";
  };

  homebrew = {
    brews = [ "skopeo" ];
    casks = [ "docker-desktop" ];
  };
}
