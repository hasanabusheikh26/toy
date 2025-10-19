#!/usr/bin/env python3
"""
Simple audio receiver for Pi
Receives audio from iPhone and plays to speaker
"""
import socket
import subprocess
import sys

SPEAKER_DEV = "default"  # Use default ALSA device (most reliable)
PORT = 9999

def main():
    print("🔊 Starting audio receiver...")
    print(f"📡 Listening on port {PORT}")
    print(f"🔉 Playing to speaker: {SPEAKER_DEV} (stereo)")
    
    # Create socket
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    sock.bind(('0.0.0.0', PORT))
    sock.listen(1)
    
    print("✅ Ready - waiting for iPhone connection...")
    
    while True:
        conn, addr = sock.accept()
        print(f"📱 iPhone connected from {addr[0]}")
        
        # Play audio using aplay (stereo for "default" device)
        aplay = subprocess.Popen(
            ['aplay', '-D', SPEAKER_DEV, '-f', 'S16_LE', '-r', '44100', '-c', '2'],
            stdin=subprocess.PIPE
        )
        
        bytes_received = 0
        try:
            print("🎧 Receiving audio data...")
            while True:
                data = conn.recv(4096)
                if not data:
                    break
                bytes_received += len(data)
                if bytes_received % 100000 == 0:  # Log every ~100KB
                    print(f"📊 Received {bytes_received} bytes")
                aplay.stdin.write(data)
                aplay.stdin.flush()
        except Exception as e:
            print(f"❌ Error: {e}")
            import traceback
            traceback.print_exc()
        finally:
            print(f"📴 iPhone disconnected (received {bytes_received} bytes total)")
            aplay.stdin.close()
            aplay.terminate()
            aplay.wait()
            conn.close()

if __name__ == '__main__':
    try:
        main()
    except KeyboardInterrupt:
        print("\n👋 Stopped")
        sys.exit(0)

