import SwiftUI
import UIKit

// MARK: - AlbumDetailView
struct AlbumDetailView: View {
    // MARK: - Dependencies
    @ObservedObject var viewModel: AlbumDetailViewModel
    let albumID: String
    let playerViewModel: PlayerViewModel
    let addToPlaylistViewModel: AddToPlaylistViewModel
    
    // MARK: - State
    @State private var selectedSong: Song? = nil
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Init
    init(
        viewModel: AlbumDetailViewModel,
        albumID: String,
        playerViewModel: PlayerViewModel,
        addToPlaylistViewModel: AddToPlaylistViewModel
    ) {
        self.viewModel = viewModel
        self.albumID = albumID
        self.playerViewModel = playerViewModel
        self.addToPlaylistViewModel = addToPlaylistViewModel
    }

    var body: some View {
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
            
            ScrollView {
                if viewModel.isLoading {
                    ProgressView("Loading album...")
                        .foregroundColor(.white)
                        .padding()
                } else if let errorMessage = viewModel.errorMessage {
                    VStack {
                        Text("Error: \(errorMessage)")
                            .foregroundColor(.red)
                        Button("Retry") {
                            viewModel.loadAlbum(by: albumID)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                } else {
                    content
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadAlbum(by: albumID)
        }
        .sheet(item: $selectedSong) { song in
            AddToPlaylistView(
                viewModel: addToPlaylistViewModel,
                song: song
            )
            .onDisappear {
                selectedSong = nil
            }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            Button(action: { dismiss() }) {
                HStack {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                    Text("Back")
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal)

            albumHeader

            Text("Songs")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal)

            LazyVStack(spacing: 0) {
                ForEach(viewModel.songs) { song in
                    AlbumSongRowView(
                        song: song,
                        artistName: viewModel.albumArtist?.name ?? song.artistID,
                        playerViewModel: playerViewModel,
                        onPlay: {
                            viewModel.playSong(song)
                        },
                        onAddToPlaylist: {
                            selectedSong = song
                        }
                    )
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }
            
            Color.clear
                .frame(height: 80)
        }
        .padding(.vertical)
    }

    private var albumHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                if let artworkData = viewModel.albumArtworkData,
                   let image = UIImage(data: artworkData) {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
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
                    
                    Image(systemName: "music.note")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 30))
                }
            }
            .frame(width: 120, height: 120)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.album?.title ?? "Unknown Album")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text(viewModel.albumArtist?.name ?? "Unknown Artist")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))

                if let releaseDate = viewModel.album?.parsedReleaseDate {
                    Text(releaseDate.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                } else if let releaseDateString = viewModel.album?.releaseDate {
                    Text(releaseDateString)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .layoutPriority(1)
        }
        .padding(.horizontal)
    }
}

// MARK: - AlbumSongRowView 
struct AlbumSongRowView: View {
    let song: Song
    let artistName: String
    let playerViewModel: PlayerViewModel
    let onPlay: () -> Void
    let onAddToPlaylist: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            NavigationLink(destination: PlayerView(playerViewModel: playerViewModel)
                .onAppear {
                    onPlay()
                }
            ) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.title)
                            .font(.body)
                            .fontWeight(.medium)
                            .lineLimit(1)
                            .foregroundColor(.white)
                        
                        Text(artistName)
                            .font(.caption)
                            .lineLimit(1)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer(minLength: 8)

                    Text(formatTime(song.duration ?? 0))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .frame(width: 40, alignment: .trailing)
                }
                .contentShape(Rectangle())
            }
            
            Menu {
                Button("Add to Playlist") {
                    withAnimation {
                        onAddToPlaylist()
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.white.opacity(0.6))
                    .padding(8)
            }
        }
        .padding(12)
    }

    private func formatTime(_ timeInterval: TimeInterval?) -> String {
        guard let time = timeInterval else { return "0:00" }
        let totalSeconds = Int(time)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
