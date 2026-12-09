{
  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };

  users.users.perchun.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICBAYRpKyd+XVaQB766vBWxZHEB34RoLpFFWJKcxo4Ze"
  ];
}
