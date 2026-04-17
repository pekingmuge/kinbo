//
//  AudioPlayerPool.swift
//  SuperKeyboard
//
//  Created by muge on 2026/4/15.
//

import AVFoundation

class AudioPlayerPool {
    
    private let engine = AVAudioEngine()
    private var availablePlayers: [AVAudioPlayerNode] = []
    private var inUsePlayers: Set<AVAudioPlayerNode> = []
    private let maxPlayers = 10
    private let queue = DispatchQueue(label: "com.superkeyboard.audiopool")
    private var standardFormat: AVAudioFormat?
    
    init() {
        setupEngine()
    }
    
    private func setupEngine() {
        // 获取标准格式（立体声，44.1kHz）
        standardFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)
        
        let mainMixer = engine.mainMixerNode
        engine.connect(
            mainMixer,
            to: engine.outputNode,
            format: mainMixer.outputFormat(forBus: 0)
        )
        
        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    func getPlayer() -> AVAudioPlayerNode? {
        var player: AVAudioPlayerNode?
        
        queue.sync {
            if !availablePlayers.isEmpty {
                player = availablePlayers.removeFirst()
            } else if inUsePlayers.count < maxPlayers, let standardFormat = standardFormat {
                let newPlayer = AVAudioPlayerNode()
                engine.attach(newPlayer)
                
                // 连接到主混音器，使用标准格式
                engine.connect(
                    newPlayer,
                    to: engine.mainMixerNode,
                    format: standardFormat
                )
                
                player = newPlayer
            }
            
            if let player = player {
                inUsePlayers.insert(player)
            }
        }
        
        return player
    }
    
    func returnPlayer(_ player: AVAudioPlayerNode) {
        queue.async {
            self.inUsePlayers.remove(player)
            self.availablePlayers.append(player)
        }
    }
    
    func play(buffer: AVAudioPCMBuffer, volume: Float, pitch: Float, delay: TimeInterval) {
        guard let player = getPlayer() else {
            return
        }
        
        DispatchQueue.global(qos: .userInteractive).asyncAfter(deadline: .now() + delay) {
            player.stop()
            player.volume = volume
            
            // 如果音频格式不匹配，转换为标准格式
            let bufferToPlay: AVAudioPCMBuffer
            if let standardFormat = self.standardFormat, buffer.format != standardFormat {
                do {
                    bufferToPlay = try self.convertBuffer(buffer, to: standardFormat)
                } catch {
                    print("Failed to convert audio format: \(error)")
                    self.returnPlayer(player)
                    return
                }
            } else {
                bufferToPlay = buffer
            }
            
            player.scheduleBuffer(bufferToPlay) {
                self.returnPlayer(player)
            }
            player.play()
        }
    }
    
    private func convertBuffer(_ buffer: AVAudioPCMBuffer, to targetFormat: AVAudioFormat) throws -> AVAudioPCMBuffer {
        let converter = AVAudioConverter(from: buffer.format, to: targetFormat)
        guard let converter = converter else {
            throw NSError(domain: "AudioConverter", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unable to create audio converter"])
        }
        
        let capacity = UInt32(targetFormat.sampleRate) * buffer.frameLength / UInt32(buffer.format.sampleRate)
        guard let convertedBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else {
            throw NSError(domain: "AudioConverter", code: -2, userInfo: [NSLocalizedDescriptionKey: "Unable to create converted buffer"])
        }
        
        var error: NSError?
        let inputBlock: AVAudioConverterInputBlock = { inNumPackets, outStatus in
            outStatus.pointee = .haveData
            return buffer
        }
        
        converter.convert(to: convertedBuffer, error: &error, withInputFrom: inputBlock)
        
        if let error = error {
            throw error
        }
        
        return convertedBuffer
    }
    
    deinit {
        engine.stop()
        for player in availablePlayers {
            engine.detach(player)
        }
        for player in inUsePlayers {
            engine.detach(player)
        }
    }
}
