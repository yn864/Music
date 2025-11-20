import Foundation
import SwiftUI
import Combine

// MARK: - PlaylistViewModel
class PlaylistViewModel: ObservableObject {
    // MARK: - Dependencies
    private let interactor: PlaylistInteractorProtocol

    // MARK: - State Properties
    @Published var playlist: Playlist? = nil
    @Published var songs: [Song] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var artistNames: [String: String] = [:]

    // MARK: - Initialization
    init(interactor: PlaylistInteractorProtocol) {
        self.interactor = interactor
    }

    // MARK: - Commands (Actions from UI)
    func loadPlaylist(by id: String) {
        Task {
            await loadPlaylistAsync(by: id)
        }
    }
    
    func removeSongFromPlaylist(_ song: Song) {
        Task {
            await removeSongFromPlaylistAsync(song)
        }
    }
    
    func playSong(_ song: Song) {
        Task {
            await playSongAsync(song)
        }
    }
    
    func playPlaylist() {
        Task {
            await playPlaylistAsync()
        }
    }

    // MARK: - Helper Methods
    func getArtistName(for song: Song) -> String {
        return artistNames[song.artistID] ?? "Unknown Artist"
    }

    // MARK: - Private Async Methods
    private func loadPlaylistAsync(by id: String) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            guard let (playlist, songs) = try await interactor.loadPlaylist(by: id) else {
                await MainActor.run {
                    errorMessage = "Playlist not found"
                    isLoading = false
                }
                return
            }

            await MainActor.run {
                self.playlist = playlist
                self.songs = songs
            }

            await loadArtistNames(for: songs)

            await MainActor.run {
                self.isLoading = false
            }

        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private func removeSongFromPlaylistAsync(_ song: Song) async {
        guard let playlist = playlist else { return }
        
        do {
            let updatedPlaylist = try await interactor.removeSongFromPlaylist(song, playlist: playlist)
            let updatedSongs = songs.filter { $0.id != song.id }
            
            await MainActor.run {
                self.playlist = updatedPlaylist
                self.songs = updatedSongs
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    private func playSongAsync(_ song: Song) async {
        guard let playlist = playlist else { return }
        await interactor.playSong(song, from: playlist)
    }
    
    private func playPlaylistAsync() async {
        guard let playlist = playlist else { return }
        
        do {
            try await interactor.playPlaylist(playlist)
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    private func loadArtistNames(for songs: [Song]) async {
        let artistIDs = Set(songs.map { $0.artistID })
        
        for artistID in artistIDs {
            await loadSingleArtist(by: artistID)
        }
    }
    
    private func loadSingleArtist(by id: String) async {
        do {
            if let artist = try await interactor.fetchArtist(by: id) {
                await MainActor.run {
                    self.artistNames[id] = artist.name
                }
            } else {
                await MainActor.run {
                    self.artistNames[id] = "Unknown Artist"
                }
            }
        } catch {
            await MainActor.run {
                self.artistNames[id] = "Unknown Artist"
            }
        }
    }
}
