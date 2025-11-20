import Foundation

// MARK: - PlaylistInteractorProtocol
protocol PlaylistInteractorProtocol {
    func loadPlaylist(by id: Playlist.ID) async throws -> (playlist: Playlist, songs: [Song])?
    func removeSongFromPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist
    func playSong(_ song: Song, from playlist: Playlist) async
    func playPlaylist(_ playlist: Playlist) async throws
    func fetchArtist(by id: String) async throws -> Artist?
}

// MARK: - PlaylistInteractor
final class PlaylistInteractor: PlaylistInteractorProtocol {
    private let playlistService: PlaylistServiceProtocol
    private let playerInteractor: PlayerInteractorProtocol
    private let musicRepository: MusicRepositoryProtocol
    
    init(
        playlistService: PlaylistServiceProtocol,
        playerInteractor: PlayerInteractorProtocol,
        musicRepository: MusicRepositoryProtocol
    ) {
        self.playlistService = playlistService
        self.playerInteractor = playerInteractor
        self.musicRepository = musicRepository
    }
    
    func loadPlaylist(by id: Playlist.ID) async throws -> (playlist: Playlist, songs: [Song])? {
        guard let playlist = try await playlistService.getPlaylist(by: id) else {
            return nil
        }
        
        do {
                let songs = try await playlistService.getPlaylistSongs(playlist)
                return (playlist: playlist, songs: songs)
            } catch PlaylistServiceError.songNotFoundInAPI(let songID) {
                let availableSongs = try? await loadAvailableSongs(for: playlist)
                return (playlist: playlist, songs: availableSongs ?? [])
            } catch {
                throw error
            }
    }
    
    func removeSongFromPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist {
        return try await playlistService.removeSongFromPlaylist(song, playlist: playlist)
    }
    
    func playSong(_ song: Song, from playlist: Playlist) async {
        try? await playerInteractor.playSong(with: song.id, from: playlist.songIDs)
    }
    
    func playPlaylist(_ playlist: Playlist) async throws {
        let songs = try await playlistService.getPlaylistSongs(playlist)
        guard let firstSong = songs.first else {
            throw PlaylistInteractorError.emptyPlaylist
        }
        
        try await playerInteractor.playSong(with: firstSong.id, from: playlist.songIDs)
    }
    
    func fetchArtist(by id: String) async throws -> Artist? {
        return try await musicRepository.fetchArtistFromAPI(by: id)
    }
    
    private func loadAvailableSongs(for playlist: Playlist) async throws -> [Song] {
            var songs: [Song] = []
            
            for songID in playlist.songIDs {
                if let localSong = try? await musicRepository.getSongFromLocal(by: songID) {
                    songs.append(localSong)
                }
            }
            
            return songs
        }
}

// MARK: - PlaylistInteractorError
enum PlaylistInteractorError: Error {
    case playlistNotFound
    case emptyPlaylist
}
