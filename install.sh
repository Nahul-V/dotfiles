
#!/bin/bash

set -e

echo "Installing virtual GUI environment..."

sudo apt-get update

sudo apt-get install -y \
    python3-tk \
    xvfb \
    fluxbox \
    x11vnc \
    novnc \
    websockify

mkdir -p "$HOME/.local/bin"

cat > "$HOME/.local/bin/start-gui" <<'EOF'
#!/bin/bash

set -e

export DISPLAY=:1

if ! pgrep -f "Xvfb :1 " >/dev/null; then
    Xvfb :1 -screen 0 1280x800x24 &
    sleep 2
fi

if ! pgrep -x fluxbox >/dev/null; then
    fluxbox >/tmp/fluxbox.log 2>&1 &
fi

if ! pgrep -f "x11vnc.*5900" >/dev/null; then
    x11vnc -display :1 -localhost -nopw \
        -forever -shared -rfbport 5900 \
        >/tmp/x11vnc.log 2>&1 &
fi

if ! pgrep -f "websockify.*6080" >/dev/null; then
    websockify --web=/usr/share/novnc \
        6080 localhost:5900 \
        >/tmp/websockify.log 2>&1 &
fi

echo "Virtual GUI is running."
echo "Open forwarded port 6080 in your browser."
EOF

chmod +x "$HOME/.local/bin/start-gui"

echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
echo 'export DISPLAY=:1' >> "$HOME/.bashrc"

echo "Installation completed!"
