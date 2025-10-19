# PiCamIntercom 🎥🔊

A real-time video intercom system with two-way audio, powered by Raspberry Pi and iOS. Works from anywhere in the world via Tailscale VPN.

[![iOS](https://img.shields.io/badge/iOS-15.0+-blue.svg)](https://www.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![Raspberry Pi](https://img.shields.io/badge/Raspberry%20Pi-OS-red.svg)](https://www.raspberrypi.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

## ✨ Features

- 📹 **Live Video Streaming** - Real-time camera feed from Raspberry Pi to iPhone
- 🎤 **Two-Way Audio** - Speak from iPhone, hear from Pi speaker (stereo audio)
- 🌍 **Remote Access** - Works anywhere via Tailscale VPN (cellular, WiFi, traveling)
- 🎨 **Clean UI** - Simple two-button interface (camera and microphone)
- 🚀 **Low Latency** - Direct TCP audio streaming, optimized for real-time
- 🔒 **Secure** - All traffic encrypted via Tailscale VPN

## 📱 Screenshots

```
┌─────────────────────────┐
│                         │
│     Live Video Feed     │
│     (Full Screen)       │
│                         │
│                         │
├─────────────────────────┤
│   [📹]        [🎤]      │
│  Camera        Mic      │
└─────────────────────────┘
```

## 🏗️ System Architecture

```
📱 iPhone App ←→ Tailscale VPN ←→ 🥧 Raspberry Pi

Video:  iPhone ← HTTP (Port 8889) ← MediaMTX ← Pi Camera
Audio:  iPhone → TCP (Port 9999)  → aplay → Pi Speaker
```

## 🚀 Quick Start

### Prerequisites

**Raspberry Pi:**
- Raspberry Pi 4/5 with camera module
- USB speaker
- Raspberry Pi OS (Bookworm)
- Tailscale installed

**iPhone:**
- iOS 15.0 or later
- Xcode 14+ (for building)
- Tailscale app installed

### Setup in 3 Steps

#### 1. Setup Raspberry Pi

```bash
# Install Tailscale
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --ssh --hostname camerapi

# Copy files
scp start_all.sh audio_receiver.py hasanabusheikh2@YOUR_PI_IP:~/

# Start services
bash ~/start_all.sh

# In another terminal:
python3 ~/audio_receiver.py
```

#### 2. Configure iOS App

Update IP addresses in:
- `ContentView.swift` line 6: Set to your Pi's Tailscale IP
- `AudioStreamer.swift` line 8: Set to your Pi's Tailscale IP

#### 3. Build & Run

```bash
# Open project
open PiCamIntercom/PiCamIntercom.xcodeproj

# Build and run in Xcode (Cmd+R)
```

## 📂 Project Structure

```
PiCamIntercom/
├── README.md                          # This file
├── QUICK_START.md                     # Quick reference guide
├── DEPLOYMENT_GUIDE.md                # Detailed setup instructions
├── start_all.sh                       # Pi camera/MediaMTX startup script
├── audio_receiver.py                  # Pi audio receiver (TCP → speaker)
└── PiCamIntercom/                     # iOS App
    ├── PiCamIntercomApp.swift         # App entry point
    ├── ContentView.swift              # Main UI (camera/mic buttons)
    ├── WebView.swift                  # Video display (WKWebView)
    ├── AudioStreamer.swift            # Audio streaming (mic → TCP)
    └── Info.plist                     # Permissions (camera, mic, HTTP)
```

## 🔧 Configuration

### Raspberry Pi

**Edit these files if needed:**

`start_all.sh` - Camera and server settings:
```bash
CAM_DEV="/dev/video4"       # Your camera device
SPEAKER_DEV="default"       # Speaker device
WEB_PORT="8889"             # MediaMTX web port
```

`audio_receiver.py` - Audio settings:
```python
SPEAKER_DEV = "default"     # Speaker device
PORT = 9999                 # TCP port for audio
```

### iOS App

**Change Tailscale IPs:**

`ContentView.swift`:
```swift
fileprivate let baseURL = "http://100.88.101.56:8889"
```

`AudioStreamer.swift`:
```swift
private let piAddress = "100.88.101.56"
```

## 🌐 Remote Access Setup

This project uses **Tailscale** for secure remote access:

1. Install Tailscale on Pi: `curl -fsSL https://tailscale.com/install.sh | sh`
2. Connect Pi: `sudo tailscale up --hostname camerapi`
3. Install Tailscale app on iPhone
4. Sign in with same account
5. Update iOS app with Pi's Tailscale IP
6. Works from anywhere! 🌍

## 📝 Usage

1. **Start Pi services** (camera and audio receiver)
2. **Open PiCamIntercom** on iPhone
3. **Turn on Tailscale** VPN on iPhone
4. **Tap camera button** (blue) → See live video
5. **Tap mic button** (red) → Speak, hear from Pi speaker

## 🛠️ Technical Details

### Video Streaming
- **Server:** MediaMTX (RTSP/WebRTC server)
- **Camera:** FFmpeg → RTSP stream
- **Client:** WKWebView loading MediaMTX web interface
- **Format:** H.264, 1500kbps, 640x480@30fps

### Audio Streaming
- **Method:** Direct TCP socket streaming
- **Format:** 16-bit PCM, 44100Hz, stereo
- **Latency:** ~200-300ms total
- **iOS:** AVAudioEngine → TCP socket
- **Pi:** TCP socket → aplay (ALSA)

## 🔮 Future Enhancements

- [ ] Auto-start services on Pi boot (systemd)
- [ ] Object detection with danger alerts
- [ ] GPS tracking integration
- [ ] Two-way video (Pi sees iPhone camera)
- [ ] Recording/snapshots
- [ ] Push notifications
- [ ] Multiple camera support

## 🤝 Contributing

Contributions welcome! Please open an issue or submit a pull request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [MediaMTX](https://github.com/bluenviron/mediamtx) - RTSP/WebRTC server
- [Tailscale](https://tailscale.com/) - Secure VPN mesh network
- [FFmpeg](https://ffmpeg.org/) - Video/audio processing

## 📞 Support

For issues, questions, or suggestions:
- Open an [Issue](../../issues)
- Check [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) for detailed setup

---

**Made with ❤️ for real-time communication**

