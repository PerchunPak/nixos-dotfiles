{ ... }:
final: prev: {
  # The SMBus host is sometimes busy for a few milliseconds, and the kernel
  # then fails the transfer with EBUSY ("i2c i2c-2: Failed! (01)" in dmesg).
  # OpenRGB took that as "no device here", so a RAM stick could be missing
  # until the next restart: it froze on its last colors and stayed lit
  # during sleep. With this patch OpenRGB retries the transfer.
  openrgb = prev.openrgb.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./smbus-busy-retry.patch ];
  });
}
