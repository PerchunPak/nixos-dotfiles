let
  perchun = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICBAYRpKyd+XVaQB766vBWxZHEB34RoLpFFWJKcxo4Ze";
in
{
  "actual-api-key.age".publicKeys = [ perchun ];
  "actual-encryption-password.age".publicKeys = [ perchun ];
  "claude-cookie.age".publicKeys = [ perchun ];
  "gpg-key.age".publicKeys = [ perchun ];
  "homelab-certificate.age".publicKeys = [ perchun ];
  "kube-config.age".publicKeys = [ perchun ];
  "ssh-config.age".publicKeys = [ perchun ];
}
