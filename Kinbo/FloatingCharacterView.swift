//
//  FloatingCharacterView.swift
//  Kinbo
//
//  Created by muge on 2026/4/23.
//

import SwiftUI
import Combine

class FloatingCharacterViewModel: ObservableObject {
    @Published var character: String = ""
    @Published var isVisible: Bool = false
    @Published var isHiding: Bool = false
    @Published var scale: CGFloat = 1.0
    @Published var isMouseDown: Bool = false
    @Published var position: CGPoint = CGPoint(x: 100, y: 30)
    @Published var isDragging: Bool = false
    
    private let hideDelay: TimeInterval = 1.5
    var hideTimer: Timer?
    
    func showCharacter(_ char: String, at location: CGPoint) {

        
        character = char
        position = location
        isVisible = true
        
        // 动画显示
        withAnimation(.easeOut(duration: 0.15)) {
            scale = 1.382
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeIn(duration: 0.1)) {
                self.scale = 1.0
            }
        }
        
        // 启动隐藏定时器
        startHideTimer()
    }
    
    func startDragging() {
        isDragging = true
    }
    
    func stopDragging() {
        isDragging = false
    }
    
    func startHideTimer() {
        // 取消之前的定时器
        hideTimer?.invalidate()
        
        // 设置新的隐藏定时器
        hideTimer = Timer.scheduledTimer(withTimeInterval: hideDelay, repeats: false) { _ in
            self.hide()
        }
    }
    
    func hide() {
        guard !isMouseDown else { 
            print("[FloatingCharacterView] Not hiding - mouse is down")
            return 
        }
        
        isHiding = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.isVisible = false
            self.isHiding = false
        }
    }
}

struct FloatingCharacterView: View {
    
    @ObservedObject var viewModel: FloatingCharacterViewModel
    
    var body: some View {
        if viewModel.isVisible {
            ZStack {
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.black.opacity(0.85))
                    .frame(minWidth: 120, maxWidth: .infinity)
                    .frame(height: 60)
                
                Text(viewModel.character)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .scaleEffect(viewModel.isDragging ? 1.0 : viewModel.scale)
                    .frame(minWidth: 88) // 确保文本有最小宽度
            }
            .frame(minWidth: 120, maxWidth: .infinity)
            .frame(height: 60)
//            .padding(.horizontal, 80)
            .overlay(
                RoundedRectangle(cornerRadius: 30)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
                    .shadow(color: Color.black.opacity(0.2), radius: 5, x: 0, y: 2)
            )
            .opacity(viewModel.isHiding ? 0 : 1)
            .scaleEffect(viewModel.isHiding ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.3), value: viewModel.isHiding)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        viewModel.startDragging()
                        viewModel.position = value.location
                        viewModel.isVisible = true
                    }
                    .onEnded { _ in
                        viewModel.stopDragging()
                        viewModel.startHideTimer()
                    }
            )
            .onHover { isHovered in
                if isHovered {
                    viewModel.isVisible = true
                } else {
                    viewModel.startHideTimer()
                }
            }
        }
    }
}

class FloatingCharacterViewController: NSViewController {
    
    private var hostingView: NSHostingView<FloatingCharacterView>?
    private let viewModel = FloatingCharacterViewModel()
    
    override func loadView() {
        let floatingView = FloatingCharacterView(viewModel: viewModel)
        hostingView = NSHostingView(rootView: floatingView)
        view = hostingView!
        view.autoresizingMask = [.width, .height]
        view.setContentCompressionResistancePriority(.required, for: .horizontal)
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
    }
    
    func showCharacter(_ character: String, at location: CGPoint) {
        viewModel.showCharacter(character, at: location)
        // 强制更新布局以适应新内容
        view.needsLayout = true
        view.layoutSubtreeIfNeeded()
    }
    
    func hideCharacter() {
        viewModel.hide()
    }
}
