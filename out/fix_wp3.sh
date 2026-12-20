#!/bin/sh
mkdir -p /etc/pipewire/pipewire.conf.d
cat > /etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf <<'EOS'
context.objects = [
    { factory = adapter
        args = {
            factory.name     = api.alsa.pcm.sink
            node.name        = "alsa_out"
            node.description = "Gauguin Speaker (ALSA hw:0,0)"
            media.class      = "Audio/Sink"
            api.alsa.path    = "hw:0,0"
            audio.format     = "S16LE"
            audio.rate       = 48000
            audio.channels   = 2
            api.alsa.headroom = 0
        }
    }
]
EOS
ls -la /etc/pipewire/pipewire.conf.d/
su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 systemctl --user restart pipewire pipewire-pulse wireplumber' 2>&1 | tail -2
sleep 5
echo "=== wpctl status ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | sed -n '10,32p'
echo "=== journal pipewire ==="
journalctl --user-unit pipewire -b -n 10 --no-pager 2>/dev/null | tail -8
journalctl -u user@1000 -b -n 30 --no-pager 2>/dev/null | grep -iE "pipewire|alsa" | tail -8
echo FIXWP3_DONE
