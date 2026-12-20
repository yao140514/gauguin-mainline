#!/bin/sh
echo "=== wrapper ==="
cat > /usr/local/bin/thorium <<'EOS'
#!/bin/sh
# Thorium Browser (AppImage) launcher
exec /opt/thorium/Thorium.AppImage --no-sandbox --ozone-platform-hint=auto "$@"
EOS
chmod 755 /usr/local/bin/thorium
echo "=== icon extract ==="
cd /opt/thorium
./Thorium.AppImage --appimage-extract '.DirIcon' >/dev/null 2>&1
if [ -f squashfs-root/.DirIcon ]; then cp -L squashfs-root/.DirIcon /opt/thorium/thorium.png; fi
ls -la /opt/thorium/thorium.png 2>&1
rm -rf /opt/thorium/squashfs-root
echo "=== desktop file ==="
cat > /usr/share/applications/thorium-browser.desktop <<'EOS'
[Desktop Entry]
Type=Application
Name=Thorium Browser
Comment=Thorium web browser
Exec=/usr/local/bin/thorium %U
Icon=/opt/thorium/thorium.png
Terminal=false
Categories=Network;WebBrowser;
StartupNotify=true
EOS
chmod 644 /usr/share/applications/thorium-browser.desktop
echo "=== xwayland check ==="; ls -l /usr/bin/Xwayland 2>&1
echo "=== smoke: headless as gauguin ==="
su gauguin -s /bin/sh -c "HOME=/home/gauguin timeout 45 /usr/local/bin/thorium --headless --disable-gpu --dump-dom about:blank 2>/tmp/thorium_smoke.log | head -3"
echo "smoke_pipe_rc=$?"
tail -6 /tmp/thorium_smoke.log 2>/dev/null
echo "=== files ==="; ls -la /opt/thorium/ /usr/share/applications/thorium-browser.desktop /usr/local/bin/thorium
df -h / | tail -1
echo THORIUM_DONE
