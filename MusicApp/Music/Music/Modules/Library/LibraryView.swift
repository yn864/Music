import SwiftUI

struct LibraryView: View {
    // MARK: - Dependencies
    @ObservedObject var viewModel: LibraryViewModel
    let playerViewModel: PlayerViewModel
    let playlistViewModel: PlaylistViewModel

    // MARK: - State
    @State private var showingEditPlaylist = false
    @State private var showingDeleteConfirmation = false
    @State private var editingPlaylist: Playlist?
    @State private var playlistToDelete: Playlist?
    @State private var editedName = ""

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
                
                VStack(spacing: 0) {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your Library")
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
                            
                            Text("Manage your playlists")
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
                        
                        Spacer()
                        
                        Button(action: {
                            viewModel.showingCreatePlaylist = true
                        }) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .padding(12)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.25, green: 0.25, blue: 0.30),
                                            Color(red: 0.20, green: 0.20, blue: 0.25)
                                        ]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                    
                    if viewModel.isLoading {
                        LoadingView()
                    } else if let errorMessage = viewModel.errorMessage {
                        ErrorView(message: errorMessage) {
                            Task {
                                await viewModel.loadPlaylists()
                            }
                        }
                    } else if viewModel.playlists.isEmpty {
                        EmptyLibraryView()
                    } else {
                        playlistsList
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            
            .sheet(isPresented: $viewModel.showingCreatePlaylist) {
                CustomPlaylistCreationView(
                    title: "New Playlist",
                    playlistName: $viewModel.newPlaylistName,
                    onSubmit: {
                        Task {
                            await viewModel.createPlaylist()
                        }
                    },
                    onCancel: {
                        viewModel.showingCreatePlaylist = false
                        viewModel.newPlaylistName = ""
                    }
                )
            }
            
            .sheet(isPresented: $showingEditPlaylist) {
                CustomPlaylistCreationView(
                    title: "Edit Playlist",
                    playlistName: $editedName,
                    onSubmit: {
                        guard let playlist = editingPlaylist else { return }
                        Task {
                            await viewModel.updatePlaylistName(playlist.id, newName: editedName)
                            showingEditPlaylist = false
                        }
                    },
                    onCancel: {
                        showingEditPlaylist = false
                        editedName = ""
                    }
                )
            }
            
            .alert("Delete Playlist", isPresented: $showingDeleteConfirmation) {
                Button("Cancel", role: .cancel) {
                    playlistToDelete = nil
                }
                Button("Delete", role: .destructive) {
                    if let playlist = playlistToDelete {
                        Task {
                            await viewModel.deletePlaylist(playlist)
                        }
                    }
                    playlistToDelete = nil
                }
            } message: {
                if let playlist = playlistToDelete {
                    Text("Are you sure you want to delete \"\(playlist.name)\"? This action cannot be undone.")
                }
            }
            .onAppear {
                Task {
                    await viewModel.loadPlaylists()
                }
            }
        }
    }
    
    // MARK: - Playlists List
    private var playlistsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.playlists) { playlist in
                    PlaylistRowView(
                        playlist: playlist,
                        playerViewModel: playerViewModel,
                        playlistViewModel: playlistViewModel,
                        onEdit: {
                            editingPlaylist = playlist
                            editedName = playlist.name
                            showingEditPlaylist = true
                        },
                        onDelete: {
                            playlistToDelete = playlist
                            showingDeleteConfirmation = true
                        }
                    )
                    .padding(.horizontal, 20)
                }
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Custom Playlist Creation View
struct CustomPlaylistCreationView: View {
    let title: String
    @Binding var playlistName: String
    let onSubmit: () -> Void
    let onCancel: () -> Void
    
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
                
                VStack(spacing: 24) {
                    // Заголовок
                    Text(title)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    TextField("Playlist Name", text: $playlistName)
                        .foregroundColor(.white)
                        .padding()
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
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                    .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(title == "New Playlist" ? "Create" : "Save") {
                        onSubmit()
                    }
                    .disabled(playlistName.trimmingCharacters(in: .whitespaces).isEmpty)
                    .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - PlaylistRowView
struct PlaylistRowView: View {
    let playlist: Playlist
    let playerViewModel: PlayerViewModel
    let playlistViewModel: PlaylistViewModel
    var onEdit: (() -> Void)?
    var onDelete: (() -> Void)?

    var body: some View {
        HStack {
            NavigationLink(destination: PlaylistView(
                viewModel: playlistViewModel,
                playlistID: playlist.id,
                playerViewModel: playerViewModel
            )) {
                HStack {
                    UIKitPlaylistCoverWrapper(playlistName: playlist.name)
                        .frame(width: 60, height: 60)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(playlist.name)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Text("\(playlist.songIDs.count) songs")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(1)
                    }
                    
                    Spacer()
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
            
            Menu {
                Button("Edit Name") {
                    onEdit?()
                }
                
                Button("Delete Playlist", role: .destructive) {
                    onDelete?()
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.white.opacity(0.6))
                    .padding(8)
            }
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
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

// MARK: - Empty Library View
struct EmptyLibraryView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "music.note.list")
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
            
            Text("No playlists yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            
            Text("Create your first playlist to get started")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
