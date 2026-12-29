{ ... }:
final: prev: {
  kdePackages = prev.kdePackages.overrideScope (
    kdeFinal: kdePrev: {
      dolphin = kdePrev.dolphin.overrideAttrs (old: {
        # From https://github.com/throughere/.dotfiles, ported to 26.12
        patches = (old.patches or [ ]) ++ [ ./glass.patch ];
      });
    }
  );
}
