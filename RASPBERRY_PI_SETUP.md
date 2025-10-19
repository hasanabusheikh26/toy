# Raspberry Pi Setup for PiCamIntercom

## Quick Start

### 1. Copy scripts to your Raspberry Pi

Transfer `start_all.sh` and `stop_all.sh` to your Raspberry Pi home directory:

```bash
scp start_all.sh stop_all.sh hasanabusheikh2@192.168.1.10:~/
```

### 2. Make scripts executable

```bash
ssh hasanabusheikh2@192.168.1.10
chmod +x ~/start_all.sh ~/stop_all.sh
```

### 3. Start all services

```bash
bash ~/start_all.sh
```

This will:
- ✅ Stop any old instances
- ✅ Start MediaMTX on port 8554 (RTSP) and 8889 (Web)
- ✅ Start camera feed publishing to `/cam`
- ✅ Start talkback listener on `/talk` → speaker output

### 4. Stop all services

```bash
bash ~/stop_all.sh
```

## Configuration

Edit these variables in `start_all.sh` if needed:

```bash
CFG="/home/hasanabusheikh2/mediamtx.yml"
CAM_DEV="/dev/video4"           # Your RealSense RGB node
SPEAKER_DEV="hw:1,0"            # From `aplay -l`
LOCAL_IP="192.168.1.10"         # Your Pi's local IP
```

## Finding Your Devices

### Camera device:
```bash
v4l2-ctl --list-devices
```

### Speaker device:
```bash
aplay -l
# Look for card X, device Y → use hw:X,Y
```

## Tailscale Setup (Remote Access)

### Install Tailscale on Raspberry Pi:
```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --ssh --hostname camerapi
```

### Get your Tailscale IP:
```bash
tailscale ip -4
# Example output: 100.x.x.x
```

### Update iOS app:
In `ContentView.swift`, change:
```swift
fileprivate let baseURL = "http://100.x.x.x:8889"
```

## Troubleshooting

### View logs:
```bash
tail -f ~/mediamtx.log ~/cam.log ~/talkback.log
```

### Check running processes:
```bash
ps aux | grep -E 'mediamtx|ffmpeg'
```

### Test camera directly:
```bash
ffplay -f v4l2 -framerate 30 -video_size 640x480 /dev/video4
```

### Test speaker:
```bash
speaker-test -D hw:1,0 -c 2
```

### Access web interface:
```bash
# Local network:
http://192.168.1.10:8889/

# Video feed:
http://192.168.1.10:8889/cam

# Talkback:
http://192.168.1.10:8889/talk
```

## Auto-start on boot (optional)

Create a systemd service:

```bash
sudo nano /etc/systemd/system/picamintercom.service
```

Add:
```ini
[Unit]
Description=PiCamIntercom Service
After=network.target

[Service]
Type=forking
User=hasanabusheikh2
WorkingDirectory=/home/hasanabusheikh2
ExecStart=/bin/bash /home/hasanabusheikh2/start_all.sh
ExecStop=/bin/bash /home/hasanabusheikh2/stop_all.sh
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable picamintercom
sudo systemctl start picamintercom
sudo systemctl status picamintercom
```

## Architecture

```
┌─────────────────┐
│  Raspberry Pi   │
│                 │
│  Camera         │──▶ FFmpeg ──▶ MediaMTX ──▶ /cam (RTSP/WebRTC)
│  /dev/video4    │                   ▲
│                 │                   │
│  Speaker        │◀── FFmpeg ◀───────┘──── /talk (WebRTC)
│  hw:1,0         │
└─────────────────┘
         ▲
         │ HTTP/WebRTC
         │
    ┌────▼─────┐
    │  iPhone  │
    │   App    │
    └──────────┘
```

## Performance Tips

- **Lower latency**: Reduce `-g 60` to `-g 30` in camera ffmpeg command
- **Lower bandwidth**: Reduce `-b:v 1500k` to `-b:v 1000k`
- **Better quality**: Change `-preset veryfast` to `-preset fast`
- **Lower resolution**: Change `-video_size 640x480` to `-video_size 320x240`

