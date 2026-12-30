{ ... }:
final: prev: {
  # The key `metrics_pid_file` of a process names a file with the PID of
  # another process. process-compose then shows the CPU and memory (PSS) of
  # that process instead of the launched one. The services of telelens are
  # forked from one master, so process-compose launches only a small stub.
  process-compose = prev.process-compose.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./metrics-pid-file.patch ];

    # nixpkgs does not run the tests. Run those of the patch, so that an update
    # of process-compose cannot break it unnoticed.
    doCheck = true;
    checkPhase = ''
      runHook preCheck
      go test ./src/app -run MetricsPidFile -timeout 60s
      runHook postCheck
    '';
  });
}
