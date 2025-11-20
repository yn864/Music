import SwiftUI

struct SearchView: View {
    // MARK: - Dependencies
    @ObservedObject var viewModel: SearchViewModel
    let albumDetailViewModel: AlbumDetailViewModel
    let playerViewModel: PlayerViewModel
    let addToPlaylistViewModel: AddToPlaylistViewModel

    // MARK: - State
    @State private var selectedSong: Song? = nil

    // MARK: - Init
    init(
        viewModel: SearchViewModel,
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
                    center: .topLeading,
                    startRadius: 50,
                    endRadius: 400
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Search")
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
                        
                        Text("Find your favourite songs")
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
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                    
                    searchBar
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                    
                    if viewModel.isLoading {
                        LoadingView()
                    } else if let errorMessage = viewModel.errorMessage {
                        ErrorView(message: errorMessage) {
                            viewModel.performSearch()
                        }
                    } else if viewModel.searchResults.isEmpty && !viewModel.searchQuery.isEmpty {
                        EmptySearchView()
                    } else {
                        searchResults
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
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
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.white.opacity(0.6))
                .font(.system(size: 18, weight: .medium))
            
            TextField("Search songs, albums...", text: $viewModel.searchQuery)
                .foregroundColor(.white)
                .font(.system(size: 16, weight: .medium))
                .accentColor(.white)
                .onSubmit {
                    viewModel.performSearch()
                }
            
            if !viewModel.searchQuery.isEmpty {
                Button(action: {
                    viewModel.searchQuery = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.5))
                        .font(.system(size: 18))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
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
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Search Results
    private var searchResults: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                if !viewModel.searchResults.albums.isEmpty {
                    sectionHeader(title: "Albums")
                    
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.searchResults.albums) { album in
                            SearchAlbumRow(
                                album: album,
                                albumDetailViewModel: albumDetailViewModel,
                                playerViewModel: playerViewModel,
                                addToPlaylistViewModel: addToPlaylistViewModel
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                if !viewModel.searchResults.songs.isEmpty {
                    sectionHeader(title: "Songs")
                    
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.searchResults.songs) { song in
                            SearchSongRow(
                                song: song,
                                playerViewModel: playerViewModel,
                                searchViewModel: viewModel,
                                onAddToPlaylist: { song in
                                    selectedSong = song
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Section Header
    private func sectionHeader(title: String) -> some View {
        Text(title)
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
    }
}

// MARK: - Search Album Row
struct SearchAlbumRow: View {
    let album: Album
    let albumDetailViewModel: AlbumDetailViewModel
    let playerViewModel: PlayerViewModel
    let addToPlaylistViewModel: AddToPlaylistViewModel
    
    @State private var artworkImage: UIImage? = nil

    var body: some View {
        NavigationLink(destination: AlbumDetailView(
            viewModel: albumDetailViewModel,
            albumID: album.id,
            playerViewModel: playerViewModel,
            addToPlaylistViewModel: addToPlaylistViewModel
        )) {
            HStack(spacing: 16) {
                ZStack {
                    if let image = artworkImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 60, height: 60)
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
                        .frame(width: 60, height: 60)
                        .cornerRadius(14)
                        
                        Image(systemName: "music.note")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(size: 20))
                    }
                }
                .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 6) {
                    Text(album.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text("Album")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.5))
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
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            loadArtwork()
        }
    }
    
    private func loadArtwork() {
        guard let artworkURLString = album.artworkURL,
              let artworkURL = URL(string: artworkURLString, relativeTo: Config.apiBaseURL) else { return }
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: artworkURL)
                await MainActor.run {
                    artworkImage = UIImage(data: data)
                }
            } catch {
                print("Failed to load artwork: \(error)")
            }
        }
    }
}

// MARK: - Empty Search View
struct EmptySearchView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            .white.opacity(0.4),
                            .white.opacity(0.2)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            Text("No results found")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text("Try different keywords")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

// MARK: - Search Song Row
struct SearchSongRow: View {
    let song: Song
    let playerViewModel: PlayerViewModel
    let searchViewModel: SearchViewModel
    let onAddToPlaylist: (Song) -> Void
    
    @State private var artworkImage: UIImage? = nil

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                if let image = artworkImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 40, height: 40)
                        .cornerRadius(8)
                } else {
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 40, height: 40)
                        .cornerRadius(8)
                    
                    Image(systemName: "music.note")
                        .foregroundColor(.white.opacity(0.4))
                        .font(.system(size: 16))
                }
            }

            NavigationLink(destination: PlayerView(playerViewModel: playerViewModel)
                .onAppear {
                    searchViewModel.playSong(song)
                }
            ) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Text(searchViewModel.getArtistName(for: song))
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer(minLength: 8)

                    Text(formatTime(song.duration ?? 0))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .frame(width: 40, alignment: .trailing)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            
            Menu {
                Button("Add to Playlist") {
                    withAnimation {
                        onAddToPlaylist(song)
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(8)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .onAppear {
            loadArtwork()
        }
    }
    
    private func loadArtwork() {
        guard let artworkURLString = song.artworkURL,
              let artworkURL = URL(string: artworkURLString, relativeTo: Config.apiBaseURL) else { return }
        
        Task {
            do {
                let (data, _) = try await URLSession.shared.data(from: artworkURL)
                await MainActor.run {
                    artworkImage = UIImage(data: data)
                }
            } catch {
                print("Failed to load song artwork: \(error)")
            }
        }
    }
    
    private func formatTime(_ timeInterval: TimeInterval?) -> String {
        guard let time = timeInterval else { return "0:00" }
        let totalSeconds = Int(time)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
