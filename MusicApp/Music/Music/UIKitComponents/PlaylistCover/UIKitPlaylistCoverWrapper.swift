import SwiftUI

struct UIKitPlaylistCoverWrapper: UIViewRepresentable {
    let playlistName: String
    let size: CGFloat
    
    func makeUIView(context: Context) -> UIKitPlaylistCoverView {
        let view = UIKitPlaylistCoverView()
        view.configure(with: playlistName)
        return view
    }
    
    func updateUIView(_ uiView: UIKitPlaylistCoverView, context: Context) {
        uiView.configure(with: playlistName)
    }
    
    static func dismantleUIView(_ uiView: UIKitPlaylistCoverView, coordinator: ()) {
        // Cleanup if needed
    }
}
