import SwiftUI

// MARK: - PlaylistView
struct PlaylistView: View {
    // MARK: - Dependencies
    @ObservedObject var viewModel: PlaylistViewModel
    let playlistID: String
    let playerViewModel: PlayerViewModel
    
    @Environment(\.dismiss) private var dismiss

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

                    if viewModel.isLoading {
                        ProgressView("Loading playlist...")
                            .foregroundColor(.white)
                            .padding()
                    } else if let errorMessage = viewModel.errorMessage {
                        VStack {
                            Text("Error: \(errorMessage)")
                                .foregroundColor(.red)
                            Button("Retry") {
                                viewModel.loadPlaylist(by: playlistID)
                            }
                            .buttonStyle(.bordered)
                        }
                        .padding()
                    } else {
                        content
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            viewModel.loadPlaylist(by: playlistID)
        }
    }

    // MARK: - Content
    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            playlistHeader

            Text("Songs")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal)

            if viewModel.songs.isEmpty {
                emptySongsView
            } else {
                songsList
            }
            
            Color.clear
                .frame(height: 80)
        }
    }

    // MARK: - Playlist Header
    private var playlistHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            // Обложка плейлиста
            UIKitPlaylistCoverWrapper(playlistName: viewModel.playlist?.name ?? "Playlist")
                .frame(width: 120, height: 120)
                .cornerRadius(12)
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
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.playlist?.name ?? "Unknown Playlist")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text("\(viewModel.songs.count) songs")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))

                if let createdAt = viewModel.playlist?.createdAt {
                    Text(createdAt.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            .layoutPriority(1)
        }
        .padding(.horizontal)
    }

    // MARK: - Songs List
    private var songsList: some View {
        LazyVStack(spacing: 0) {
            ForEach(viewModel.songs) { song in
                PlaylistSongRowView(
                    song: song,
                    artistName: viewModel.getArtistName(for: song),
                    playerViewModel: playerViewModel,
                    onRemove: {
                        viewModel.removeSongFromPlaylist(song)
                    },
                    onPlay: {
                        viewModel.playSong(song)
                    }
                )
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
        }
    }

    // MARK: - Empty Songs View
    private var emptySongsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "music.note.list")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.4))
            
            Text("No Songs in Playlist")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Add songs to this playlist from anywhere in the app")
                .font(.body)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
}

// MARK: - PlaylistSongRowView
struct PlaylistSongRowView: View {
    let song: Song
    let artistName: String
    let playerViewModel: PlayerViewModel
    let onRemove: () -> Void
    let onPlay: () -> Void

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
                Button("Remove from Playlist", role: .destructive) {
                    onRemove()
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
