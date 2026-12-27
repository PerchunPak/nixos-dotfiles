{
  programs.btop = {
    enable = true;
    settings = {
      vim_keys = true;
      base_10_sizes = true;
      swap_disk = false;
      net_iface = "enp9s0";
      # Autodetection may pick a motherboard sensor that always reads 0
      cpu_sensor = "k10temp/Tctl";
      disks_filter = "/ /boot";
    };
  };
}
