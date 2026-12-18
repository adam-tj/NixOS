{ pkgs, ... }:

{
  systemd.services.amdgpu-coredump-capture = {
    description = "Copy amdgpu devcoredump before it expires";
    serviceConfig.Type = "oneshot";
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
          mv "$tmp" "$dst/$(date +%Y%m%d-%H%M%S)-$sum.txt"
        fi
      done
    '';
  };

  systemd.timers.amdgpu-coredump-capture = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "1min";
    };
  };
}
