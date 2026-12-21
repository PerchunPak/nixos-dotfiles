{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.k9s = {
    enable = true;
  };

  age.secrets.kube-config = {
    file = lib.my.toSecretFile "kube-config";
    path = "${config.home.homeDirectory}/.kube/config";
  };
  age.secrets.homelab-certificate = {
    file = lib.my.toSecretFile "homelab-certificate";
    path = "${config.home.homeDirectory}/.kube/homelab-cluster-ca.crt";
  };

  home.packages = with pkgs; [
    kubectl
    kubelogin
    kubelogin-oidc
  ];
}
