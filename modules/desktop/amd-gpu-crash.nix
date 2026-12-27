{ pkgs, ... }:

{
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="devcoredump", TAG+="systemd", ENV{SYSTEMD_WANTS}+="amdgpu-coredump-capture.service"
  '';

  systemd.services.amdgpu-coredump-capture = {
    description = "Copy amdgpu devcoredump before it expires";
    serviceConfig = {
      Type = "oneshot";
      LogLevelMax = "notice";
    };
    path = [
      pkgs.coreutils
      pkgs.gnugrep
    ];
    script = ''
      dst=/var/log/amdgpu-dumps
      mkdir -p "$dst"
      for src in /sys/class/drm/card*/device/devcoredump/data; do
        [ -r "$src" ] || continue
        tmp=$(mktemp)
        cat "$src" > "$tmp" || { rm -f "$tmp"; continue; }
        sum=$(sha256sum "$tmp" | cut -d' ' -f1)
        if ls "$dst" | grep -q "$sum"; then
          rm -f "$tmp"
        else
          out="$dst/$(date +%Y%m%d-%H%M%S)-$sum.txt"
          mv "$tmp" "$out"
          sync "$out" "$dst"
        fi
      done
    '';
  };

  systemd.timers.amdgpu-coredump-capture = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitActiveSec = "10s";
      AccuracySec = "1s";
    };
  };
}
