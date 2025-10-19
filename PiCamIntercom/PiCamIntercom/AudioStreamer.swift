import Foundation
import AVFoundation

class AudioStreamer: NSObject {
    private var audioEngine: AVAudioEngine?
    private var socketFD: Int32 = -1
    private var isStreaming = false
    private let piAddress = "100.88.101.56"  // Tailscale IP for remote access
    private let piPort: UInt16 = 9999
    
    func startStreaming() async throws {
        guard !isStreaming else { return }
        
        print("🎤 Requesting microphone permission...")
        
        // Request microphone permission (non-async)
        let hasPermission = await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        
        guard hasPermission else {
            throw NSError(domain: "AudioStreamer", code: 1, 
                         userInfo: [NSLocalizedDescriptionKey: "Microphone permission denied"])
        }
        
        print("✅ Microphone permission granted")
        print("📡 Connecting to Pi at \(piAddress):\(piPort)...")
        
        // Connect to Pi
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = piPort.bigEndian
        inet_pton(AF_INET, piAddress, &addr.sin_addr)
        
        socketFD = Darwin.socket(AF_INET, SOCK_STREAM, 0)
        guard socketFD >= 0 else {
            throw NSError(domain: "AudioStreamer", code: 2,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create socket"])
        }
        
        let connectResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                connect(socketFD, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        
        guard connectResult == 0 else {
            close(socketFD)
            socketFD = -1
            throw NSError(domain: "AudioStreamer", code: 3,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to connect to Pi at \(piAddress):\(piPort)"])
        }
        
        print("✅ Connected to Pi")
        
        // Setup audio session
        try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .voiceChat)
        try AVAudioSession.sharedInstance().setActive(true)
        
        // Setup audio engine
        audioEngine = AVAudioEngine()
        let inputNode = audioEngine!.inputNode
        
        // Use input node's native format (usually 48kHz float)
        let inputFormat = inputNode.outputFormat(forBus: 0)
        
        // Target format for Pi (16-bit PCM, 44100Hz, stereo)
        let outputFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                        sampleRate: 44100,
                                        channels: 2,
                                        interleaved: true)!
        
        // Create converter
        guard let converter = AVAudioConverter(from: inputFormat, to: outputFormat) else {
            throw NSError(domain: "AudioStreamer", code: 4,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to create audio converter"])
        }
        
        print("🎙️ Input: \(inputFormat.sampleRate)Hz, Output: 44100Hz stereo")
        
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: inputFormat) { [weak self] buffer, time in
            guard let self = self else { return }
            
            // Calculate proper output buffer size
            let ratio = 44100.0 / inputFormat.sampleRate
            let outputFrames = AVAudioFrameCount(ceil(Double(buffer.frameLength) * ratio))
            
            guard let convertedBuffer = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: outputFrames) else {
                print("❌ Failed to create output buffer")
                return
            }
            
            var error: NSError?
            let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
                outStatus.pointee = .haveData
                return buffer
            }
            
            converter.convert(to: convertedBuffer, error: &error, withInputFrom: inputBlock)
            
            if let error = error {
                print("❌ Conversion error: \(error)")
                return
            }
            
            // Send converted audio to Pi
            guard convertedBuffer.frameLength > 0,
                  let channelData = convertedBuffer.int16ChannelData else { return }
            
            // Stereo: 2 bytes per sample * 2 channels * frameLength
            let dataSize = Int(convertedBuffer.frameLength) * 2 * 2
            let data = Data(bytes: channelData[0], count: dataSize)
            
            let _ = data.withUnsafeBytes { bytes in
                send(self.socketFD, bytes.baseAddress, data.count, 0)
            }
        }
        
        try audioEngine!.start()
        isStreaming = true
        
        print("🎙️ Streaming audio to Pi...")
        
        // Store socket for cleanup (keep connection alive)
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }
            var buffer = [UInt8](repeating: 0, count: 1)
            while self.isStreaming && recv(self.socketFD, &buffer, 1, 0) > 0 {
                // Keep connection alive
            }
        }
    }
    
    func stopStreaming() {
        guard isStreaming else { return }
        
        print("⏹️ Stopping audio stream...")
        
        isStreaming = false
        
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        audioEngine = nil
        
        if socketFD >= 0 {
            close(socketFD)
            socketFD = -1
        }
        
        try? AVAudioSession.sharedInstance().setActive(false)
        
        print("✅ Audio streaming stopped")
    }
}

