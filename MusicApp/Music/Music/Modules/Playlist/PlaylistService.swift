import Foundation

// MARK: - PlaylistServiceProtocol
protocol PlaylistServiceProtocol {
    func getPlaylist(by id: Playlist.ID) async throws -> Playlist?
    func updatePlaylist(_ playlist: Playlist) async throws
    func deletePlaylist(_ playlist: Playlist) async throws
    func addSongToPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist
    func removeSongFromPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist
    func getPlaylistSongs(_ playlist: Playlist) async throws -> [Song]
}

// MARK: - PlaylistService
final class PlaylistService: PlaylistServiceProtocol {
    private let musicRepository: MusicRepositoryProtocol
    
    init(musicRepository: MusicRepositoryProtocol) {
        self.musicRepository = musicRepository
    }
    
    func getPlaylist(by id: Playlist.ID) async throws -> Playlist? {
        return try await musicRepository.getPlaylistFromLocal(by: id)
    }
    
    func updatePlaylist(_ playlist: Playlist) async throws {
        try await musicRepository.updatePlaylist(playlist)
    }
    
    func deletePlaylist(_ playlist: Playlist) async throws {
        try await musicRepository.deletePlaylist(by: playlist.id)
    }
    
    func addSongToPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist {
        if try await musicRepository.getSongFromLocal(by: song.id) == nil {
            try await musicRepository.storeSong(song)
        }
        
        Task {
            do {
                if await musicRepository.getCachedAudioURL(songID: song.id) == nil {
                    guard let localFilePath = song.localFilePath else {
                        return
                    }
                    
                    _ = try await musicRepository.cacheAudioFile(from: localFilePath, songID: song.id)
                }
            } catch {
                // Не бросаем ошибку - кэширование не должно мешать добавлению в плейлист
            }
        }
        
        try await musicRepository.addSongToPlaylist(song.id, playlistID: playlist.id)
        
        guard let updatedPlaylist = try await musicRepository.getPlaylistFromLocal(by: playlist.id) else {
            throw PlaylistServiceError.playlistNotFound(playlistID: playlist.id)
        }
        
        return updatedPlaylist
    }
    
    func removeSongFromPlaylist(_ song: Song, playlist: Playlist) async throws -> Playlist {
        try await musicRepository.removeSongFromPlaylist(song.id, playlistID: playlist.id)
        
        guard let updatedPlaylist = try await musicRepository.getPlaylistFromLocal(by: playlist.id) else {
            throw PlaylistServiceError.playlistNotFound(playlistID: playlist.id)
        }
        
        return updatedPlaylist
    }
    
    func getPlaylistSongs(_ playlist: Playlist) async throws -> [Song] {
        var songs: [Song] = []
        
        for songID in playlist.songIDs {
            if let localSong = try? await musicRepository.getSongFromLocal(by: songID) {
                songs.append(localSong)
            }
        }
        
        if songs.count == playlist.songIDs.count {
            return songs
        }
        
        let missingSongIDs = playlist.songIDs.filter { songID in
            !songs.contains(where: { $0.id == songID })
        }
        
        for songID in missingSongIDs {
            if let apiSong = try await musicRepository.fetchSongFromAPI(by: songID) {
                try await musicRepository.storeSong(apiSong)
                
                Task {
                    do {
                        guard let localFilePath = apiSong.localFilePath else {
                            return
                        }
                        
                        _ = try await musicRepository.cacheAudioFile(from: localFilePath, songID: apiSong.id)
                    } catch {
                    }
                }
                
                songs.append(apiSong)
            } else {
                throw PlaylistServiceError.songNotFoundInAPI(songID: songID)
            }
        }
        
        return songs
    }
}

// MARK: - PlaylistServiceError
enum PlaylistServiceError: Error {
    case songNotFoundInAPI(songID: String)
    case playlistNotFound(playlistID: String)
}
