//
//  SoundLayer.swift
//  Kinbo
//
//  Created by muge on 2026/4/15.
//

import Foundation
import AVFoundation

struct SoundLayer {
    
    enum LayerType {
        case attack
        case body
        case resonance
        case release
    }
    
    let type: LayerType
    let samples: [AVAudioPCMBuffer]
    let volumeRange: ClosedRange<Float> = 0.9...1.1 // ±10%
    let pitchRange: ClosedRange<Float> = 0.97...1.03 // ±3%
    let delayRange: ClosedRange<TimeInterval> = 0...0.01 // 0-10ms
    
    init(type: LayerType, sampleFiles: [String]) {
        self.type = type
        self.samples = sampleFiles.compactMap { SoundLayer.loadSample(named: $0) }
    }
    
    // 静态方法，根据样本对创建 attack 和 release 层
    static func createLayers(from samplePairs: [(attack: String, release: String)]) -> [SoundLayer] {
        var layers: [SoundLayer] = []
        
        // 收集所有 attack 样本文件
        let attackFiles = samplePairs.map { $0.attack }
        if !attackFiles.isEmpty {
            layers.append(SoundLayer(type: .attack, sampleFiles: attackFiles))
        }
        
        // 收集所有 release 样本文件
        let releaseFiles = samplePairs.map { $0.release }.filter { !$0.isEmpty }
        if !releaseFiles.isEmpty {
            layers.append(SoundLayer(type: .release, sampleFiles: releaseFiles))
        }
        
        return layers
    }
    
    // 静态方法，根据完整的层配置创建所有类型的层
    static func createLayers(attackFiles: [String], bodyFiles: [String] = [], resonanceFiles: [String] = [], releaseFiles: [String] = []) -> [SoundLayer] {
        var layers: [SoundLayer] = []
        
        // 创建 attack 层
        if !attackFiles.isEmpty {
            layers.append(SoundLayer(type: .attack, sampleFiles: attackFiles))
        }
        
        // 创建 body 层
        if !bodyFiles.isEmpty {
            layers.append(SoundLayer(type: .body, sampleFiles: bodyFiles))
        }
        
        // 创建 resonance 层
        if !resonanceFiles.isEmpty {
            layers.append(SoundLayer(type: .resonance, sampleFiles: resonanceFiles))
        }
        
        // 创建 release 层
        if !releaseFiles.isEmpty {
            layers.append(SoundLayer(type: .release, sampleFiles: releaseFiles))
        }
        
        return layers
    }
    
    private static func loadSample(named fileName: String) -> AVAudioPCMBuffer? {
        // 尝试分解路径，分别指定目录和文件名
        let components = fileName.components(separatedBy: "/")
        if components.count > 1 {
            let directory = components[0..<components.count-1].joined(separator: "/")
            let fileNameOnly = components.last ?? ""
            
            // 尝试不同的扩展名
            let extensions = ["", "wav", "mp3"]
            for ext in extensions {
                if let url = Bundle.main.url(forResource: fileNameOnly, withExtension: ext.isEmpty ? nil : ext, subdirectory: directory) {
                    do {
                        let audioFile = try AVAudioFile(forReading: url)
                        let format = audioFile.processingFormat
                        let frameCount = UInt32(audioFile.length)
                        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
                            print("Failed to create buffer")
                            continue
                        }
                        try audioFile.read(into: buffer)
                        return buffer
                    } catch {
                        print("Failed to load sample: \(error)")
                        continue
                    }
                }
            }
        }
        
        // 尝试从 Bundle 加载文件，支持不同扩展名
        if let url = Bundle.main.url(forResource: fileName, withExtension: nil) {
            do {
                let audioFile = try AVAudioFile(forReading: url)
                let format = audioFile.processingFormat
                let frameCount = UInt32(audioFile.length)
                guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
                    print("Failed to create buffer")
                    return nil
                }
                try audioFile.read(into: buffer)
                return buffer
            } catch {
                print("Failed to load sample: \(error)")
                return nil
            }
        }
        
        // 尝试从 Resources 目录加载文件（兼容旧路径）
        let resourcePath = Bundle.main.resourcePath ?? ""
        let audioPath = "\(resourcePath)/\(fileName)"
        
        // 尝试不同的扩展名
        let extensions = ["", "wav", "mp3"]
        for ext in extensions {
            let fullPath = ext.isEmpty ? audioPath : "\(audioPath).\(ext)"
            if FileManager.default.fileExists(atPath: fullPath) {
                let url = URL(fileURLWithPath: fullPath)
                do {
                    let audioFile = try AVAudioFile(forReading: url)
                    let format = audioFile.processingFormat
                    let frameCount = UInt32(audioFile.length)
                    guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
                        print("Failed to create buffer")
                        continue
                    }
                    try audioFile.read(into: buffer)
                    return buffer
                } catch {
                    print("Failed to load sample: \(error)")
                    continue
                }
            }
        }
        
        print("Failed to find sample: \(fileName)")
        return nil
    }
    
    func getSample(forKeyCode keyCode: CGKeyCode) -> AVAudioPCMBuffer? {
        guard !samples.isEmpty else { return nil }
        // 使用随机索引而不是基于keyCode的索引，确保不会越界
        let index = Int.random(in: 0..<samples.count)
        return samples[index]
    }
    
    func getRandomSample() -> AVAudioPCMBuffer? {
        guard !samples.isEmpty else { return nil }
        let index = Int.random(in: 0..<samples.count)
        return samples[index]
    }
    
    func getRandomVolume() -> Float {
        return Float.random(in: volumeRange)
    }
    
    func getRandomPitch() -> Float {
        return Float.random(in: pitchRange)
    }
    
    func getRandomDelay() -> TimeInterval {
        return TimeInterval.random(in: delayRange)
    }
}
