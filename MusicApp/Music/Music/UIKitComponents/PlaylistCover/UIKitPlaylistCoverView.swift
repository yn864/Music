import UIKit
import SwiftUI

// MARK: - UIKit Component (СТАБИЛЬНЫЙ И ПРИГЛУШЕННЫЙ)
class UIKitPlaylistCoverView: UIView {
    private let titleLabel = UILabel()
    private let gradientLayer = CAGradientLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        // Градиентный фон
        gradientLayer.cornerRadius = 12
        gradientLayer.masksToBounds = true
        layer.addSublayer(gradientLayer)
        
        // Настройка label для первой буквы
        titleLabel.textAlignment = .center
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        addSubview(titleLabel)
        
        // Тень как в дизайн-системе
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 3)
        layer.shadowRadius = 6
        layer.shadowOpacity = 0.15
        
        // Обводка
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        titleLabel.frame = bounds
    }
    
    func configure(with playlistName: String) {
        // Первая буква названия
        let firstLetter = String(playlistName.prefix(1)).uppercased()
        titleLabel.text = firstLetter
        
        // Стабильный приглушенный цвет на основе хеша
        let baseColor = generateSubtleColor(from: playlistName)
        let darkerColor = baseColor.adjusted(brightness: -0.1) // Меньше контраста
        
        gradientLayer.colors = [baseColor.cgColor, darkerColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    }
    
    private func generateSubtleColor(from text: String) -> UIColor {
        // Стабильный хеш на основе строки
        let hash = stableHash(text)
        
        // Приглушенные цвета как в изначальной версии
        let hue = CGFloat(hash % 360) / 360.0
        
        return UIColor(
            hue: hue,
            saturation: 0.4, // Более приглушенный
            brightness: 0.6, // Темнее
            alpha: 1.0
        )
    }
    
    private func stableHash(_ string: String) -> Int {
        var hash = 0
        for character in string.utf8 {
            hash = Int(character) &+ (hash << 6) &+ (hash << 16) &- hash
        }
        return abs(hash)
    }
}

// MARK: - UIColor Extension для тонкой настройки
extension UIColor {
    func adjusted(brightness delta: CGFloat) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if self.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
            return UIColor(
                hue: hue,
                saturation: saturation,
                brightness: max(0.3, min(0.8, brightness + delta)), // Ограничиваем диапазон
                alpha: alpha
            )
        }
        return self
    }
}

// MARK: - SwiftUI Wrapper
struct UIKitPlaylistCoverWrapper: UIViewRepresentable {
    let playlistName: String
    
    func makeUIView(context: Context) -> UIKitPlaylistCoverView {
        let view = UIKitPlaylistCoverView()
        view.configure(with: playlistName)
        return view
    }
    
    func updateUIView(_ uiView: UIKitPlaylistCoverView, context: Context) {
        uiView.configure(with: playlistName)
    }
}
