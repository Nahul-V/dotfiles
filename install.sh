
#!/bin/bash

set -e

echo "Installing global virtual GUI environment..."

# Install GUI dependencies
sudo apt-get update

sudo apt-get install -y \
    python3-tk \
    xvfb \
    fluxbox \
    x11vnc \
    novnc \
    websockify

# Create personal executable directory
mkdir -p "$HOME/.local/bin"

# Create reusable GUI startup command
cat > "$HOME/.local/bin/start-gui" <<'EOF'
#!/bin/bash

set -e

export DISPLAY=:1

# Start virtual display if not already running
if ! pgrep -f '^Xvfb :1 ' >/dev/null; then
    Xvfb :1 -screen 0 1280x800x24 \
        >/tmp/xvfb.log 2>&1 &
    sleep 2
fi

# Start window manager
if ! pgrep -x fluxbox >/dev/null; then
    fluxbox >/tmp/fluxbox.log 2>&1 &
fi

# Start VNC server
if ! pgrep -f 'x11vnc.*5900' >/dev/null; then
    x11vnc -display :1 -localhost -nopw \
        -forever -shared -rfbport 5900 \
        >/tmp/x11vnc.log 2>&1 &
fi

# Start browser-based VNC connection
if ! pgrep -f 'websockify.*6080' >/dev/null; then
    websockify --web=/usr/share/novnc \
        6080 localhost:5900 \
        >/tmp/websockify.log 2>&1 &
fi

echo "Virtual GUI is running!"
echo "Open forwarded port 6080."
EOF

chmod +x "$HOME/.local/bin/start-gui"

# Configure PATH without duplicates
touch "$HOME/.bashrc"

if ! grep -qF '.local/bin' "$HOME/.bashrc"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "Installation completed successfully!"
