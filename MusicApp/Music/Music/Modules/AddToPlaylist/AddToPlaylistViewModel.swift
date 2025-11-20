import Foundation
import SwiftUI

// MARK: - AddToPlaylistViewModel
class AddToPlaylistViewModel: ObservableObject {
    // MARK: - Dependencies
    private let interactor: AddToPlaylistInteractorProtocol
    
    // MARK: - State Properties
    @Published var playlists: [Playlist] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var addingToPlaylistID: String? = nil
    @Published var isCreatingPlaylist: Bool = false
    
    // MARK: - New Success State Properties
    @Published var showSuccessAlert: Bool = false
    @Published var successPlaylistName: String = ""
    @Published var showAlreadyExistsAlert: Bool = false
    
    // MARK: - Initialization
    init(interactor: AddToPlaylistInteractorProtocol) {
        self.interactor = interactor
    }
    
    // MARK: - Public Methods
    func loadPlaylists() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        do {
            let playlists = try await interactor.fetchAllPlaylists()
            
            await MainActor.run {
                self.playlists = playlists
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    func addSongToPlaylist(_ song: Song, playlist: Playlist) async {
        await MainActor.run {
            addingToPlaylistID = playlist.id
            errorMessage = nil
            showSuccessAlert = false
            showAlreadyExistsAlert = false
        }
        
        do {
            let result = try await interactor.addSongToPlaylist(song, playlist: playlist)
            
            await MainActor.run {
                addingToPlaylistID = nil
                successPlaylistName = playlist.name
                
                if result.wasAdded {
                    showSuccessAlert = true
                    
                    
                } else {
                    showAlreadyExistsAlert = true
                }
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                addingToPlaylistID = nil
            }
        }
    }
    
    func createPlaylist(name: String) async -> Playlist? {
        await MainActor.run {
            isCreatingPlaylist = true
            errorMessage = nil
        }
        
        do {
            let newPlaylist = try await interactor.createPlaylist(name: name)
            
            await MainActor.run {
                isCreatingPlaylist = false
                Task {
                    await self.loadPlaylists()
                }
            }
            
            return newPlaylist
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isCreatingPlaylist = false
            }
            return nil
        }
    }
}
