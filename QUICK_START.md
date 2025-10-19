# PiCamIntercom - Quick Start (Remote Access)

## 🎯 Your Setup

**✅ Configured for remote access from anywhere!**

- 🥧 Pi Tailscale IP: `100.88.101.56`
- 📱 iPhone Tailscale IP: `100.85.7.4`
- 🌍 Works from **anywhere in the world**

---

## 🚀 3-Step Startup

### 1️⃣ On Raspberry Pi

```bash
# SSH to Pi
ssh hasanabusheikh2@192.168.1.10

# Terminal 1 - Start camera
bash ~/start_all.sh

# Terminal 2 - Start audio (new SSH session)
python3 ~/audio_receiver.py
```

### 2️⃣ On iPhone

1. **Rebuild app in Xcode** (first time only after updates)
   - Press **Cmd+R**
   
2. **Turn on Tailscale**
   - Open Tailscale app
   - Enable VPN (you'll see VPN icon)

### 3️⃣ Use the App

1. Open **PiCamIntercom**
2. Tap **camera** (blue) → See live video 📹
3. Tap **mic** (red) → Speak into iPhone 🎤
4. Hear your voice from Pi speaker! 🔊

---

## ✨ That's It!

**Works from:**
- ✅ Home WiFi
- ✅ Cellular data
- ✅ Any other WiFi
- ✅ Traveling anywhere

**Just keep Tailscale on!**

---

## 📂 Pi Files

If you need to copy updated files to your Pi:

```bash
scp ~/Desktop/dev/motest/start_all.sh hasanabusheikh2@192.168.1.10:~/
scp ~/Desktop/dev/motest/audio_receiver.py hasanabusheikh2@192.168.1.10:~/
```

---

## 📖 More Info

- **Full guide:** `REMOTE_ACCESS_GUIDE.md`
- **Deployment:** `DEPLOYMENT_GUIDE.md`
- **Pi setup:** `RASPBERRY_PI_SETUP.md`

---

## 🎉 Enjoy Your Remote Intercom!

