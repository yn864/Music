import SwiftUI

struct AddToPlaylistView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: AddToPlaylistViewModel
    let song: Song
    
    @State private var showingCreatePlaylist = false
    @State private var newPlaylistName = ""
    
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
                
                content
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Add to Playlist")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .sheet(isPresented: $showingCreatePlaylist) {
                createPlaylistSheet
            }
            .onAppear {
                Task {
                    await viewModel.loadPlaylists()
                }
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                }
            }
            .alert("Added to Playlist", isPresented: $viewModel.showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("\"\(song.title)\" was added to \"\(viewModel.successPlaylistName)\"")
            }
            .alert("Already in Playlist", isPresented: $viewModel.showAlreadyExistsAlert) {
                Button("OK") {
                }
            } message: {
                Text("\"\(song.title)\" is already in \"\(viewModel.successPlaylistName)\"")
            }
        }
    }
    
    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                newPlaylistButton
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                
                existingPlaylistsSection
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Кнопка создания нового плейлиста
    private var newPlaylistButton: some View {
        Button {
            showingCreatePlaylist = true
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.25, green: 0.25, blue: 0.30),
                            Color(red: 0.20, green: 0.20, blue: 0.25)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(width: 50, height: 50)
                    .cornerRadius(12)
                    
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .font(.system(size: 20, weight: .bold))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("New Playlist")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("Create a new playlist")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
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
    
    // MARK: - Секция существующих плейлистов
    private var existingPlaylistsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !viewModel.playlists.isEmpty {
                Text("Add to existing playlist")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.horizontal, 20)
            }
            
            if viewModel.isLoading {
                LoadingView()
            } else if viewModel.playlists.isEmpty {
                emptyPlaylistsView
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.playlists) { playlist in
                        playlistRow(playlist)
                            .padding(.horizontal, 20)
                    }
                }
            }
        }
    }
    
    // MARK: - Строка плейлиста
    private func playlistRow(_ playlist: Playlist) -> some View {
        Button {
            Task {
                await viewModel.addSongToPlaylist(song, playlist: playlist)
            }
        } label: {
            HStack(spacing: 16) {
                UIKitPlaylistCoverWrapper(playlistName: playlist.name)
                    .frame(width: 50, height: 50)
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
                    
                    Text("\(playlist.songCount) songs")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }
                
                Spacer()
                
                if viewModel.addingToPlaylistID == playlist.id {
                    ProgressView()
                        .scaleEffect(0.8)
                        .tint(.white)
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
        .buttonStyle(PlainButtonStyle())
        .disabled(viewModel.addingToPlaylistID == playlist.id)
    }
    
    // MARK: - Пустое состояние
    private var emptyPlaylistsView: some View {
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
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 40)
    }
    
    // MARK: - Sheet создания плейлиста
    private var createPlaylistSheet: some View {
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
                    Text("New Playlist")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    TextField("Playlist Name", text: $newPlaylistName)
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
                        showingCreatePlaylist = false
                        newPlaylistName = ""
                    }
                    .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        Task {
                            await createPlaylist()
                        }
                    }
                    .disabled(newPlaylistName.trimmingCharacters(in: .whitespaces).isEmpty)
                    .foregroundColor(.white)
                }
            }
        }
    }
    
    private func createPlaylist() async {
        let playlistName = newPlaylistName.trimmingCharacters(in: .whitespaces)
        guard !playlistName.isEmpty else { return }
        
        if let _ = await viewModel.createPlaylist(name: playlistName) {
            showingCreatePlaylist = false
            newPlaylistName = ""
        }
    }
}
