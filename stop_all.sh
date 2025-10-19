#!/bin/bash

echo "🛑 Stopping PiCamIntercom services..."

sudo pkill -f mediamtx 2>/dev/null || true
sudo pkill -f ffmpeg 2>/dev/null || true

# Clean up PID file
rm -f ~/picam_pids.txt

echo "✅ All services stopped."

