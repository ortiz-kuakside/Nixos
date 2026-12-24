{ config, pkgs, ... }:
{
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."kike" = {
    isNormalUser = true;
    description = "kike";
    shell = pkgs.zsh;
    linger = true;
    extraGroups = [ "networkmanager" "wheel" "podman" "media"];
    hashedPassword = "$y$j9T$u2aEzKbBjSllY4nysQH5g0$O9wpP6fNfqtK1JB6qtzFURuYBvVICvtGEDPUvBCse32";
    packages = with pkgs; [
    #  thunderbird
      jellyfin-desktop
      obsidian
      dbeaver-bin
      spotify
      bitwarden-desktop
      feishin
      spotify
      yacreader
      gnome-mahjongg
      handbrake
      rclone
      meslo-lgs-nf
      zsh-powerlevel10k
      yt-dlp
      filezilla
      beets
    ];
  };


  # enable zsh and oh my zsh
  programs = {
    zsh = {
      enable = true;
      autosuggestions.enable = true;
      zsh-autoenv.enable = true;
      syntaxHighlighting.enable = true;
      ohMyZsh = {
         enable = true;
         theme = "powerlevel10k/powerlevel10k";
         custom = "$HOME/.oh-my-zsh/custom";
         plugins = [
           "git"
           "history"
         ];
      };
   };
  };

}
