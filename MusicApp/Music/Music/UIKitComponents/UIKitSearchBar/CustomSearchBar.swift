import UIKit
import SwiftUI

class CustomSearchBar: UISearchBar {
    
    // MARK: - Initialization
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCustomAppearance()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCustomAppearance()
    }
    
    // MARK: - Custom Appearance
    private func setupCustomAppearance() {
        searchTextField.backgroundColor = .systemGray6
        searchTextField.layer.cornerRadius = 12
        searchTextField.layer.masksToBounds = true
        searchTextField.textColor = .label
        searchTextField.attributedPlaceholder = NSAttributedString(
            string: "Search songs, albums...",
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.systemGray]
        )
        
        if let glassIconView = searchTextField.leftView as? UIImageView {
            glassIconView.image = glassIconView.image?.withRenderingMode(.alwaysTemplate)
            glassIconView.tintColor = .systemGray
        }
        
        backgroundImage = UIImage()
        barTintColor = .clear
        tintColor = .systemBlue
        
        delegate = self
    }
    
    // MARK: - Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        
        searchTextField.layer.cornerRadius = 12
    }
}

// MARK: - UISearchBarDelegate
extension CustomSearchBar: UISearchBarDelegate {
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        UIView.animate(withDuration: 0.2) {
            self.searchTextField.backgroundColor = .systemGray5
            self.searchTextField.layer.borderWidth = 1
            self.searchTextField.layer.borderColor = UIColor.systemBlue.cgColor
        }
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        UIView.animate(withDuration: 0.2) {
            self.searchTextField.backgroundColor = .systemGray6
            self.searchTextField.layer.borderWidth = 0
        }
    }
}

struct SearchBarWrapper: UIViewRepresentable {
    @Binding var text: String
    let placeholder: String
    
    func makeUIView(context: Context) -> CustomSearchBar {
        let searchBar = CustomSearchBar()
        searchBar.placeholder = placeholder
        searchBar.delegate = context.coordinator
        return searchBar
    }
    
    func updateUIView(_ uiView: CustomSearchBar, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UISearchBarDelegate {
        let parent: SearchBarWrapper
        
        init(_ parent: SearchBarWrapper) {
            self.parent = parent
        }
        
        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            parent.text = searchText
        }
        
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
        }
        
    }
}
