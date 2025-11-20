import UIKit
import SwiftUI

// MARK: - UIKit Custom Slider (ИСПРАВЛЕННЫЙ)
class CustomProgressSlider: UISlider {
    
    // MARK: - Properties
    private let progressLayer = CALayer()
    private let backgroundLayer = CALayer()
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupSlider()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSlider()
    }
    
    // MARK: - Setup
    private func setupSlider() {
        // Убираем стандартные треки
        setMaximumTrackImage(UIImage(), for: .normal)
        setMinimumTrackImage(UIImage(), for: .normal)
        
        // Создаем кастомный thumb (ползунок)
        let thumbSize = CGSize(width: 16, height: 16)
        let thumbImage = createThumbImage(size: thumbSize)
        setThumbImage(thumbImage, for: .normal)
        setThumbImage(thumbImage, for: .highlighted)
        
        // Настраиваем фон трека (непрогретая часть)
        backgroundLayer.backgroundColor = UIColor.white.withAlphaComponent(0.2).cgColor
        backgroundLayer.cornerRadius = 2
        layer.insertSublayer(backgroundLayer, at: 0)
        
        // Настраиваем прогресс трека (прогретая часть)
        progressLayer.backgroundColor = UIColor.white.cgColor
        progressLayer.cornerRadius = 2
        layer.insertSublayer(progressLayer, above: backgroundLayer)
        
        addTarget(self, action: #selector(sliderValueChanged), for: .valueChanged)
    }
    
    // MARK: - Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        updateProgressLayers()
    }
    
    override func trackRect(forBounds bounds: CGRect) -> CGRect {
        var rect = super.trackRect(forBounds: bounds)
        rect.size.height = 4  // Высота трека
        rect.origin.y = (bounds.height - 4) / 2
        return rect
    }
    
    // MARK: - Private Methods
    private func updateProgressLayers() {
        let trackRect = self.trackRect(forBounds: bounds)
        
        // Фон трека (полная длина)
        backgroundLayer.frame = CGRect(
            x: trackRect.minX,
            y: trackRect.midY - 2,
            width: trackRect.width,
            height: 4
        )
        
        // Прогресс трека (текущее значение)
        let progressPercentage = CGFloat((value - minimumValue) / (maximumValue - minimumValue))
        let progressWidth = trackRect.width * progressPercentage
        
        progressLayer.frame = CGRect(
            x: trackRect.minX,
            y: trackRect.midY - 2,
            width: progressWidth,
            height: 4
        )
    }
    
    private func createThumbImage(size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let rect = CGRect(origin: .zero, size: size)
            
            // Очищаем фон
            UIColor.clear.setFill()
            context.cgContext.fill(rect)
            
            // Рисуем внешний белый круг
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: rect)
            
            // Рисуем внутренний градиентный круг
            let innerRect = CGRect(
                x: 3,
                y: 3,
                width: size.width - 6,
                height: size.height - 6
            )
            
            // Простой сплошной цвет вместо градиента
            UIColor(red: 0.25, green: 0.25, blue: 0.30, alpha: 1.0).setFill()
            context.cgContext.fillEllipse(in: innerRect)
        }
    }
    
    @objc private func sliderValueChanged() {
        updateProgressLayers()
    }
}

// MARK: - SwiftUI Wrapper (ИСПРАВЛЕННЫЙ)
struct ProgressSliderWrapper: UIViewRepresentable {
    @Binding var value: Double
    let duration: Double
    let onEditingChanged: (Bool) -> Void
    
    func makeUIView(context: Context) -> CustomProgressSlider {
        let slider = CustomProgressSlider()
        slider.minimumValue = 0
        slider.maximumValue = Float(duration > 0 ? duration : 1)
        slider.value = Float(value)
        
        slider.addTarget(
            context.coordinator,
            action: #selector(Coordinator.sliderValueChanged(_:)),
            for: .valueChanged
        )
        
        return slider
    }
    
    func updateUIView(_ uiView: CustomProgressSlider, context: Context) {
        // Обновляем значение только если пользователь не взаимодействует со слайдером
        if !uiView.isTracking {
            uiView.value = Float(value)
            // Принудительно обновляем слои
            uiView.setNeedsLayout()
        }
        uiView.maximumValue = Float(duration > 0 ? duration : 1)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject {
        let parent: ProgressSliderWrapper
        
        init(_ parent: ProgressSliderWrapper) {
            self.parent = parent
        }
        
        @objc func sliderValueChanged(_ sender: CustomProgressSlider) {
            let isEditing = sender.isTracking
            parent.value = Double(sender.value)
            parent.onEditingChanged(isEditing)
            
            // Принудительно обновляем слои при изменении значения
            sender.setNeedsLayout()
        }
    }
}
