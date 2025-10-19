#!/bin/bash
set -e

# ====== CONFIGURATION - EDIT THESE IF NEEDED ======
CFG="/home/hasanabusheikh2/mediamtx.yml"
CAM_DEV="/dev/video4"           # Your RealSense RGB node
SPEAKER_DEV="default"           # Use default ALSA device
LOCAL_IP="192.168.1.10"         # Your Pi's local IP
WEB_PORT="8889"                 # MediaMTX web interface port
RTSP_PORT="8554"                # MediaMTX RTSP port
# ==================================================

echo "╔════════════════════════════════════════════╗"
echo "║     PiCamIntercom Startup Script           ║"
echo "╚════════════════════════════════════════════╝"
echo

# Stop old instances
echo "[*] Stopping old instances..."
sudo pkill -f mediamtx 2>/dev/null || true
sudo pkill -f ffmpeg   2>/dev/null || true
sleep 2

# Start MediaMTX
echo "[*] Starting MediaMTX server..."
if [ ! -f "$CFG" ]; then
    echo "ERROR: MediaMTX config not found at: $CFG"
    exit 1
fi

nohup mediamtx "$CFG" > ~/mediamtx.log 2>&1 &
MEDIAMTX_PID=$!
echo "    ✓ MediaMTX started (PID: $MEDIAMTX_PID)"
sleep 3

# Verify MediaMTX is running
if ! ps -p $MEDIAMTX_PID > /dev/null; then
    echo "ERROR: MediaMTX failed to start. Check ~/mediamtx.log"
    exit 1
fi

# Start camera feed → /cam
echo "[*] Starting camera feed → /cam ..."
if [ ! -e "$CAM_DEV" ]; then
    echo "WARNING: Camera device not found at: $CAM_DEV"
    echo "         Continuing anyway..."
fi

nohup ffmpeg \
  -f v4l2 -framerate 30 -video_size 640x480 -input_format yuyv422 -i "$CAM_DEV" \
  -vf format=yuv420p \
  -c:v libx264 -preset veryfast -tune zerolatency \
  -g 60 -x264-params "scenecut=0:open_gop=0:keyint=60" \
  -b:v 1500k -maxrate 1500k -bufsize 3000k \
  -f rtsp -rtsp_transport tcp \
  rtsp://127.0.0.1:$RTSP_PORT/cam > ~/cam.log 2>&1 &

CAM_PID=$!
echo "    ✓ Camera feed started (PID: $CAM_PID)"
sleep 2

# Verify speaker device
echo "[*] Verifying speaker device: $SPEAKER_DEV ..."
aplay -l > /dev/null 2>&1 && echo "    ✓ Speaker device accessible" || echo "    ⚠ WARNING: Check speaker device"

# NOTE: Old MediaMTX talkback is DISABLED - now using direct TCP audio streaming
# To enable audio: run "python3 ~/audio_receiver.py" separately
echo "[*] Audio streaming: Use 'python3 ~/audio_receiver.py' for mic input"

TALK_PID=""

# Get Tailscale IP if available
TAILSCALE_IP=""
if command -v tailscale > /dev/null 2>&1; then
    TAILSCALE_IP=$(tailscale ip -4 2>/dev/null || echo "")
fi

echo
echo "╔════════════════════════════════════════════╗"
echo "║           🎉 ALL SERVICES RUNNING          ║"
echo "╚════════════════════════════════════════════╝"
echo
echo "📹 Camera feed:  http://$LOCAL_IP:$WEB_PORT/cam"
echo "🎤 Audio:        Direct TCP streaming (port 9999)"
echo
echo "🌐 Access URLs:"
echo "   Local:       http://$LOCAL_IP:$WEB_PORT/"
if [ -n "$TAILSCALE_IP" ]; then
echo "   Tailscale:   http://$TAILSCALE_IP:$WEB_PORT/"
echo "                (access from anywhere!)"
fi
echo
echo "🎙️  Enable audio receiver:"
echo "   python3 ~/audio_receiver.py"
echo
echo "📋 View logs:"
echo "   tail -f ~/mediamtx.log ~/cam.log"
echo
echo "🛑 Stop all services:"
echo "   sudo pkill -f mediamtx && sudo pkill -f ffmpeg"
echo
echo "Process IDs:"
echo "   MediaMTX:  $MEDIAMTX_PID"
echo "   Camera:    $CAM_PID"
echo

# Save PIDs to file for easy stopping later
echo "$MEDIAMTX_PID" > ~/picam_pids.txt
echo "$CAM_PID" >> ~/picam_pids.txt
echo "$TALK_PID" >> ~/picam_pids.txt

echo "✅ Setup complete! Your iOS app can now connect."
