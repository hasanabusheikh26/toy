# PiCamIntercom iOS App

A SwiftUI iOS app for viewing live video and talkback from a Raspberry Pi camera/intercom system via WebRTC.

## Features

- **Three viewing modes:**
  - **Video**: Full-screen live video feed from `/cam`
  - **Talk**: Full-screen talkback interface via `/talk`
  - **Both**: Split-screen view showing video and talk simultaneously

- **WebRTC Support**: Full camera and microphone permissions for WebRTC
- **Autoplay**: Media plays inline without user interaction required
- **HTTP Access**: Configured to allow connections to local/Tailscale IPs

## Getting Started

### Opening the Project

1. Navigate to the `PiCamIntercom` folder
2. Double-click `PiCamIntercom.xcodeproj` to open in Xcode
3. Wait for Xcode to index the project

### Running on Device or Simulator

1. Select your target device from the device menu in Xcode (top bar)
   - For simulator: Choose any iPhone model (iOS 15.0+)
   - For physical device: Connect your iPhone/iPad via USB and select it
2. Press **Cmd+R** or click the Play button to build and run
3. If running on a physical device for the first time:
   - Go to **Settings > General > VPN & Device Management**
   - Trust the developer certificate

### First Run

When you first open the app, iOS will prompt you for:
- **Microphone access**: Required for the talkback feature
- **Camera access**: Required if you want to publish your camera feed

Grant both permissions for full functionality.

## Usage

### Switching Modes

Use the segmented picker at the top of the screen to switch between:
- **Video**: Watch the live camera feed
- **Talk**: Use the talkback feature (tap "Publish" on the web interface)
- **Both**: See both at the same time

### Current Configuration

- Base URL: `http://192.168.1.10:8889`
- Video endpoint: `/cam`
- Talk endpoint: `/talk`

## Updating to Tailscale IP

To access your Raspberry Pi remotely via Tailscale:

1. On your Raspberry Pi, install and configure Tailscale:
   ```bash
   curl -fsSL https://tailscale.com/install.sh | sh
   sudo tailscale up --ssh --hostname camerapi
   ```

2. Find your Pi's Tailscale IP:
   ```bash
   tailscale ip -4
   ```
   (Example: `100.x.x.x`)

3. In Xcode, open `ContentView.swift`

4. Update line 4 (the `baseURL` constant):
   ```swift
   // Before:
   fileprivate let baseURL = "http://192.168.1.10:8889"
   
   // After:
   fileprivate let baseURL = "http://100.x.x.x:8889"
   ```

5. Build and run again (Cmd+R)

Now you can access your Pi camera from anywhere!

## Troubleshooting

### Video Not Loading
- Ensure your Raspberry Pi is running MediaMTX and ffmpeg
- Check that the URL is correct and accessible from your device
- Try opening the URL in Safari on your device first

### No Audio in Talk Mode
- Make sure microphone permissions are granted
- Tap the "Publish" button on the `/talk` page
- Verify your Pi's speaker is configured correctly

### Connection Issues
- For local network: Ensure your iPhone and Pi are on the same network
- For Tailscale: Verify Tailscale is running on both devices
- Check that port 8889 is accessible (not blocked by firewall)

## Project Structure

```
PiCamIntercom/
├── PiCamIntercom.xcodeproj/     # Xcode project file
│   └── project.pbxproj
└── PiCamIntercom/
    ├── PiCamIntercomApp.swift   # App entry point
    ├── ContentView.swift         # Main view with mode picker
    ├── WebView.swift             # WKWebView wrapper with WebRTC config
    ├── Info.plist                # Permissions and ATS settings
    ├── Assets.xcassets/          # App assets
    └── Preview Content/          # Preview assets
```

## Requirements

- Xcode 14.0+
- iOS 15.0+
- Swift 5.0+

## License

Free to use and modify for your intercom needs!

