# PiCamIntercom - Final Deployment Guide

## ✅ Project Complete

### Architecture
- **Camera**: Raspberry Pi camera → ffmpeg → MediaMTX → iPhone WebView ✅
- **Audio**: iPhone mic → Direct TCP socket (port 9999) → Pi speaker ✅
- **Simple, functional, no complex WebRTC needed**

---

## 📱 iOS App - Ready to Use

**Files:**
- `/Users/hasanabusheikh/Desktop/dev/motest/PiCamIntercom/`
  - `PiCamIntercomApp.swift` ✅
  - `ContentView.swift` ✅
  - `WebView.swift` ✅
  - `AudioStreamer.swift` ✅
  - `Info.plist` ✅

**Features:**
- ✅ Two buttons: Camera (blue) and Mic (red)
- ✅ Camera: Full-screen video, no UI controls
- ✅ Mic: Direct audio streaming, shows "Speaking" indicator
- ✅ Clean, simple interface

**To Run:**
1. Open `PiCamIntercom.xcodeproj` in Xcode
2. Build and run (Cmd+R)
3. Allow camera and microphone permissions when prompted

---

## 🥧 Raspberry Pi - Files to Copy

### 1. Camera Startup Script
**File:** `/Users/hasanabusheikh/Desktop/dev/motest/start_all.sh`

**What it does:**
- Starts MediaMTX server
- Starts camera feed streaming to `/cam`
- Displays status and URLs

**To deploy:**
```bash
scp ~/Desktop/dev/motest/start_all.sh hasanabusheikh2@192.168.1.10:~/
ssh hasanabusheikh2@192.168.1.10
chmod +x ~/start_all.sh
```

### 2. Audio Receiver Script
**File:** `/Users/hasanabusheikh/Desktop/dev/motest/audio_receiver.py`

**What it does:**
- Listens on port 9999 for iPhone audio
- Plays audio to speaker `hw:1,0`
- Shows connection status and byte counts

**To deploy:**
```bash
scp ~/Desktop/dev/motest/audio_receiver.py hasanabusheikh2@192.168.1.10:~/
```

---

## 🚀 How to Run on Pi

### Start Camera Service:
```bash
ssh hasanabusheikh2@192.168.1.10
bash ~/start_all.sh
```

**You'll see:**
```
╔════════════════════════════════════════════╗
║     PiCamIntercom Startup Script           ║
╚════════════════════════════════════════════╝

[*] Starting MediaMTX server...
    ✓ MediaMTX started (PID: XXXX)
[*] Starting camera feed → /cam ...
    ✓ Camera feed started (PID: XXXX)

📹 Camera feed:  http://192.168.1.10:8889/cam
🎤 Audio:        Direct TCP streaming (port 9999)

🎙️  Enable audio receiver:
   python3 ~/audio_receiver.py
```

### Start Audio Receiver (in another terminal):
```bash
ssh hasanabusheikh2@192.168.1.10
python3 ~/audio_receiver.py
```

**You'll see:**
```
🔊 Starting audio receiver...
📡 Listening on port 9999
🔉 Playing to speaker: hw:1,0
✅ Ready - waiting for iPhone connection...
```

---

## 📱 How to Use the iPhone App

1. **Open the app** on your iPhone
2. **Tap camera button** (blue) → See live video
3. **Tap mic button** (red) → Speak, voice plays from Pi speaker
4. **Tap again** to turn off

**That's it!** ✅

---

## 🔧 Configuration

### Change IP Address (for Tailscale):
**File:** `PiCamIntercom/PiCamIntercom/ContentView.swift`
```swift
// Line 4: Change this
fileprivate let baseURL = "http://192.168.1.10:8889"
// To your Tailscale IP:
fileprivate let baseURL = "http://100.x.x.x:8889"
```

**File:** `PiCamIntercom/PiCamIntercom/AudioStreamer.swift`
```swift
// Line 8: Change this
private let piAddress = "192.168.1.10"
// To your Tailscale IP:
private let piAddress = "100.x.x.x"
```

Rebuild the iOS app after changes.

### Change Speaker Device:
**File:** `audio_receiver.py`
```python
# Line 10: Currently set to "default" (most reliable)
SPEAKER_DEV = "default"

# If you need a specific device, change to hw:X,Y format:
# SPEAKER_DEV = "hw:1,0"
```

Find your speaker devices with:
```bash
aplay -l
```

**Note:** "default" uses your system's default audio output (most reliable)

---

## 🛑 Stop Services

### Stop camera:
```bash
sudo pkill -f mediamtx && sudo pkill -f ffmpeg
```

### Stop audio receiver:
```bash
# Press Ctrl+C in the python3 terminal
```

---

## ✨ Next Steps / Future Enhancements

### 1. Object Detection (You mentioned wanting this)
- Add Vision framework to detect dangerous objects
- Show bounding boxes on camera feed
- Alert when knife/weapon detected

### 2. Tailscale Setup (Remote Access)
```bash
# On Pi:
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --ssh --hostname camerapi
tailscale ip -4  # Get your Tailscale IP
```

Then update iOS app with the Tailscale IP.

### 3. Auto-start on Boot
Create systemd service for camera and audio receiver.

---

## 📊 Current Status

| Component | Status | Notes |
|-----------|--------|-------|
| iOS App | ✅ Complete | Clean build, no errors |
| Camera Stream | ✅ Working | MediaMTX → WebView |
| Audio Stream | ✅ Fixed | Direct TCP, proper buffer handling |
| UI | ✅ Polished | Two-button phone interface |
| Error Handling | ✅ Added | Console logs for debugging |
| Pi Scripts | ✅ Ready | start_all.sh + audio_receiver.py |
| Documentation | ✅ Complete | This file |

---

## 🎉 Project Complete!

**You now have:**
- ✅ Working camera streaming
- ✅ Working audio intercom
- ✅ Clean iOS interface
- ✅ Simple Pi setup
- ✅ Easy to deploy and use

**Ready for the next step: Object Detection!** 🚀

