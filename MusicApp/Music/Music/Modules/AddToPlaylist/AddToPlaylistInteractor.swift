import Foundation

// MARK: - AddToPlaylistInteractorProtocol
protocol AddToPlaylistInteractorProtocol {
    func fetchAllPlaylists() async throws -> [Playlist]
    func addSongToPlaylist(_ song: Song, playlist: Playlist) async throws -> (playlist: Playlist, wasAdded: Bool)
    func createPlaylist(name: String) async throws -> Playlist
}

// MARK: - AddToPlaylistInteractor
final class AddToPlaylistInteractor: AddToPlaylistInteractorProtocol {
    private let musicRepository: MusicRepositoryProtocol
    private let libraryInteractor: LibraryInteractorProtocol
    private let playlistService: PlaylistServiceProtocol  
    
    init(musicRepository: MusicRepositoryProtocol,
         libraryInteractor: LibraryInteractorProtocol,
         playlistService: PlaylistServiceProtocol) {
        self.musicRepository = musicRepository
        self.libraryInteractor = libraryInteractor
        self.playlistService = playlistService
    }
    
    func fetchAllPlaylists() async throws -> [Playlist] {
        return try await musicRepository.getAllPlaylistsFromLocal()
    }
    
    func addSongToPlaylist(_ song: Song, playlist: Playlist) async throws -> (playlist: Playlist, wasAdded: Bool) {
            let originalSongCount = playlist.songIDs.count
            let updatedPlaylist = try await playlistService.addSongToPlaylist(song, playlist: playlist)
            let wasAdded = updatedPlaylist.songIDs.count > originalSongCount
            
            return (updatedPlaylist, wasAdded)
        }
    
    func createPlaylist(name: String) async throws -> Playlist {
        return try await libraryInteractor.createNewPlaylist(name: name)
    }
}

enum AddToPlaylistError: Error {
    case playlistNotFound
}
