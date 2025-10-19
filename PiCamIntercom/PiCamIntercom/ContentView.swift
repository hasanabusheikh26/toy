import SwiftUI

// Camera URL - Now using Tailscale for worldwide access!
// Local IP:     "http://192.168.1.10:8889" (home network only)
// Tailscale IP: "http://100.88.101.56:8889" (anywhere with VPN)
fileprivate let baseURL = "http://100.88.101.56:8889"

struct ContentView: View {
    @State private var isCameraOn = false
    @State private var isMicOn = false
    private let audioStreamer = AudioStreamer()
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()
            
            // Content area - always show video if camera is on, regardless of mic state
            if isCameraOn {
                // Camera feed - full screen, auto-play
                WebView(url: URL(string: "\(baseURL)/cam")!)
                    .ignoresSafeArea()
            } else {
                // Idle state
                VStack(spacing: 20) {
                    Spacer()
                    Image(systemName: "video.circle")
                        .font(.system(size: 80))
                        .foregroundColor(.gray.opacity(0.3))
                    Text("PiCam Intercom")
                        .font(.title)
                        .foregroundColor(.gray)
                    Text("Tap camera below to view")
                        .font(.subheadline)
                        .foregroundColor(.gray.opacity(0.7))
                    Spacer()
                }
            }
            
            // Mic overlay - simple audio streaming
            if isMicOn {
                // Top indicator
                VStack {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                        Image(systemName: "mic.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 14))
                        Text("Speaking")
                            .font(.caption)
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.8))
                            .shadow(color: Color.red.opacity(0.3), radius: 8)
                    )
                    .padding(.top, 60)
                    Spacer()
                }
            }
            
            // Bottom navigation bar (always visible)
            VStack {
                Spacer()
                HStack(spacing: 80) {
                    // Camera button
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            isCameraOn.toggle()
                        }
                    }) {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(isCameraOn ? Color.blue : Color.gray.opacity(0.3))
                                    .frame(width: 70, height: 70)
                                    .shadow(color: isCameraOn ? Color.blue.opacity(0.6) : Color.clear, radius: 10)
                                Image(systemName: isCameraOn ? "video.fill" : "video.slash.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    
                    // Mic button
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            isMicOn.toggle()
                            if isMicOn {
                                Task {
                                    do {
                                        try await audioStreamer.startStreaming()
                                    } catch {
                                        print("❌ Audio streaming error: \(error)")
                                        // Turn mic back off if connection fails
                                        DispatchQueue.main.async {
                                            isMicOn = false
                                        }
                                    }
                                }
                            } else {
                                audioStreamer.stopStreaming()
                            }
                        }
                    }) {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(isMicOn ? Color.red : Color.gray.opacity(0.3))
                                    .frame(width: 70, height: 70)
                                    .shadow(color: isMicOn ? Color.red.opacity(0.6) : Color.clear, radius: 10)
                                Image(systemName: isMicOn ? "mic.fill" : "mic.slash.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                .padding(.bottom, 50)
                .background(
                    Rectangle()
                        .fill(Color.black.opacity(0.7))
                        .frame(height: 120)
                        .blur(radius: 20)
                )
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

