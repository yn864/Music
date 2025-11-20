import SwiftUI
import UIKit

// MARK: - HomeView
struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    let albumDetailViewModel: AlbumDetailViewModel
    let playerViewModel: PlayerViewModel
    let addToPlaylistViewModel: AddToPlaylistViewModel

    // MARK: - Init
    init(
        viewModel: HomeViewModel,
        albumDetailViewModel: AlbumDetailViewModel,
        playerViewModel: PlayerViewModel,
        addToPlaylistViewModel: AddToPlaylistViewModel
    ) {
        self.viewModel = viewModel
        self.albumDetailViewModel = albumDetailViewModel
        self.playerViewModel = playerViewModel
        self.addToPlaylistViewModel = addToPlaylistViewModel
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.12, green: 0.12, blue: 0.14),
                        Color(red: 0.16, green: 0.16, blue: 0.18),
                        Color(red: 0.10, green: 0.10, blue: 0.12)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                RadialGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.25, green: 0.25, blue: 0.28).opacity(0.3),
                        Color(red: 0.12, green: 0.12, blue: 0.14).opacity(0.1)
                    ]),
                    center: .topTrailing,
                    startRadius: 50,
                    endRadius: 400
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Welcome Back")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            .white,
                                            .white.opacity(0.8)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            
                            Text("Discover new artists and albums")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            .white.opacity(0.8),
                                            .white.opacity(0.6)
                                        ]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        }
                        .padding(.horizontal, 20)
                        
                        if viewModel.isLoading {
                            LoadingView()
                        } else if let errorMessage = viewModel.errorMessage {
                            ErrorView(message: errorMessage) {
                                viewModel.loadRecommendations()
                            }
                        } else {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Recommended")
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                .white,
                                                .white.opacity(0.8)
                                            ]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .padding(.horizontal, 20)
                                
                                LazyVStack(spacing: 12) {
                                    ForEach(viewModel.albums) { album in
                                        AlbumRowView(
                                            album: album,
                                            viewModel: viewModel,
                                            albumDetailViewModel: albumDetailViewModel,
                                            playerViewModel: playerViewModel,
                                            addToPlaylistViewModel: addToPlaylistViewModel
                                        )
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.vertical, 20)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                if viewModel.albums.isEmpty {
                    viewModel.loadRecommendations()
                }
            }
        }
    }
}

// MARK: - AlbumRowView
struct AlbumRowView: View {
    let album: Album
    let viewModel: HomeViewModel
    let albumDetailViewModel: AlbumDetailViewModel
    let playerViewModel: PlayerViewModel
    let addToPlaylistViewModel: AddToPlaylistViewModel

    var body: some View {
        NavigationLink(destination: AlbumDetailView(
            viewModel: albumDetailViewModel,
            albumID: album.id,
            playerViewModel: playerViewModel,
            addToPlaylistViewModel: addToPlaylistViewModel
        )) {
            HStack(spacing: 16) {
                ZStack {
                    if let cachedData = viewModel.artworkCache[album.id],
                       let image = UIImage(data: cachedData) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 70, height: 70)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                .white.opacity(0.2),
                                                .white.opacity(0.05)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                    } else {
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.22, green: 0.22, blue: 0.25),
                                Color(red: 0.18, green: 0.18, blue: 0.21)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: 70, height: 70)
                        .cornerRadius(14)
                        
                        Image(systemName: "music.note")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(size: 22))
                    }
                }
                .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 6) {
                    Text(album.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(viewModel.artistNames[album.artistID] ?? album.artistID)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    .white.opacity(0.7),
                                    .white.opacity(0.5)
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                .white.opacity(0.6),
                                .white.opacity(0.3)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .padding(8)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)
            }
            .padding(16)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.18, green: 0.18, blue: 0.21),
                        Color(red: 0.22, green: 0.22, blue: 0.25)
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
    }
}

// MARK: - Компоненты состояний
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.2)
                .tint(.white)
            
            Text("Loading your music...")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.9),
                            .white.opacity(0.6)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

struct ErrorView: View {
    let message: String
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 40))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.8),
                            .white.opacity(0.4)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            Text("Unable to load music")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text(message)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
                .tint(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.25, green: 0.25, blue: 0.30),
                            Color(red: 0.20, green: 0.20, blue: 0.25)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}
