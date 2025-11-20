import Foundation

// MARK: - MusicRepositoryProtocol
protocol MusicRepositoryProtocol {
    // MARK: - Fetch from API only (without storing)
    func fetchSongsFromAPI() async throws -> [Song]
    func fetchSongFromAPI(by id: Song.ID) async throws -> Song?
    func fetchAlbumsFromAPI() async throws -> [Album]
    func fetchAlbumFromAPI(by id: Album.ID) async throws -> Album?
    func fetchArtistsFromAPI() async throws -> [Artist]
    func fetchArtistFromAPI(by id: Artist.ID) async throws -> Artist?

    func searchSongs(query: String) async throws -> [Song]
    func searchAlbums(query: String) async throws -> [Album]

    // MARK: - Store/Update in SwiftData only (user actions or sync)
    func storeSong(_ song: Song) async throws
    func storeAlbum(_ album: Album) async throws
    func storeArtist(_ artist: Artist) async throws
    func updateSongLikeStatus(id: Song.ID, isLiked: Bool) throws

    // MARK: - Get from SwiftData only (API independent)
    func getSongsFromLocal() async throws -> [Song]
    func getAlbumsFromLocal() async throws -> [Album]
    func getArtistsFromLocal() async throws -> [Artist]
    func getSongFromLocal(by id: Song.ID) async throws -> Song?
    func getAlbumFromLocal(by id: Album.ID) async throws -> Album?
    func getArtistFromLocal(by id: Artist.ID) async throws -> Artist?
    func getLikedSongsFromLocal() async throws -> [Song]
    
    func fetchImage(from urlString: String) async throws -> Data?
    
    func getAllPlaylistsFromLocal() async throws -> [Playlist]
    func getPlaylistFromLocal(by id: Playlist.ID) async throws -> Playlist?
    func createPlaylist(_ playlist: Playlist) async throws
    func updatePlaylist(_ playlist: Playlist) async throws
    func deletePlaylist(by id: Playlist.ID) async throws
    
    // MARK: - Playlist Song Management
    func addSongToPlaylist(_ songID: Song.ID, playlistID: Playlist.ID) async throws
    func removeSongFromPlaylist(_ songID: Song.ID, playlistID: Playlist.ID) async throws
    
    func getCachedAudioURL(songID: String) async -> URL?
    func cacheAudioFile(from remotePath: String, songID: String) async throws -> URL
    func clearAudioCache() async throws
    func getAudioCacheSize() async -> Int64  // ← ДОПИСАТЬ
}

// MARK: - MusicRepository Implementation
final class MusicRepository: MusicRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    private let storageService: SwiftDataStorageServiceProtocol
    private let fileManager = FileManager.default
    
    private var audioCacheDirectory: URL {
       fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
           .appendingPathComponent("AudioCache")
   }

    init(networkService: NetworkServiceProtocol, storageService: SwiftDataStorageServiceProtocol) {
        self.networkService = networkService
        self.storageService = storageService
        createAudioCacheDirectory()
    }

    // MARK: - Fetch from API only (Implementation)
    func fetchSongsFromAPI() async throws -> [Song] {
        return try await networkService.fetchSongs()
    }

    func fetchSongFromAPI(by id: Song.ID) async throws -> Song? {
        return try await networkService.fetchSong(by: id)
    }

    func fetchAlbumsFromAPI() async throws -> [Album] {
        return try await networkService.fetchAlbums()
    }

    func fetchAlbumFromAPI(by id: Album.ID) async throws -> Album? {
        return try await networkService.fetchAlbum(by: id)
    }

    func fetchArtistsFromAPI() async throws -> [Artist] {
        return try await networkService.fetchArtists()
    }

    func fetchArtistFromAPI(by id: Artist.ID) async throws -> Artist? {
        return try await networkService.fetchArtist(by: id)
    }

    func searchSongs(query: String) async throws -> [Song] {
        let searchResults = try await networkService.search(query: query)
        return searchResults.songs
    }
    
    func searchAlbums(query: String) async throws -> [Album] {
        let searchResults = try await networkService.search(query: query)
        return searchResults.albums
    }

    // MARK: - Store/Update in SwiftData only (Implementation)
    func storeSong(_ song: Song) async throws {
        try storageService.addSong(song)
    }

    func storeAlbum(_ album: Album) async throws {
        try storageService.addAlbum(album)
    }

    func storeArtist(_ artist: Artist) async throws {
        try storageService.addArtist(artist)
    }

    func updateSongLikeStatus(id: Song.ID, isLiked: Bool) throws {
        try storageService.updateSongLikeStatus(id: id, isLiked: isLiked)
    }

    // MARK: - Get from SwiftData only (Implementation)
    func getSongsFromLocal() async throws -> [Song] {
        return try storageService.getAllSongs()
    }

    func getAlbumsFromLocal() async throws -> [Album] {
        return try storageService.getAllAlbums()
    }

    func getArtistsFromLocal() async throws -> [Artist] {
        return try storageService.getAllArtists()
    }

    func getSongFromLocal(by id: Song.ID) async throws -> Song? {
        return try storageService.getSong(by: id)
    }

    func getAlbumFromLocal(by id: Album.ID) async throws -> Album? {
        return try storageService.getAlbum(by: id)
    }

    func getArtistFromLocal(by id: Artist.ID) async throws -> Artist? {
        return try storageService.getArtist(by: id)
    }

    func getLikedSongsFromLocal() async throws -> [Song] {
        return try storageService.getLikedSongs()
    }
    
    func fetchImage(from urlString: String) async throws -> Data? {
        return try await networkService.fetchImage(from: urlString)
    }
    
    func getAllPlaylistsFromLocal() async throws -> [Playlist] {
        return try storageService.getAllPlaylists()
    }
    
    func getPlaylistFromLocal(by id: Playlist.ID) async throws -> Playlist? {
        return try storageService.getPlaylist(by: id)
    }
    
    func createPlaylist(_ playlist: Playlist) async throws {
        try storageService.createPlaylist(playlist)
    }
    
    func updatePlaylist(_ playlist: Playlist) async throws {
        try storageService.updatePlaylist(playlist)
    }
    
    func deletePlaylist(by id: Playlist.ID) async throws {
        try storageService.deletePlaylist(by: id)
    }
    
    // MARK: - Playlist Song Management
    func addSongToPlaylist(_ songID: Song.ID, playlistID: Playlist.ID) async throws {
        try storageService.addSongToPlaylist(songID: songID, playlistID: playlistID)
    }
    
    func removeSongFromPlaylist(_ songID: Song.ID, playlistID: Playlist.ID) async throws {
        try storageService.removeSongFromPlaylist(songID: songID, playlistID: playlistID)
    }
    
    // MARK: - Audio Cache Methods
    func getCachedAudioURL(songID: String) async -> URL? {
        let cachedFileURL = audioCacheDirectory.appendingPathComponent("\(songID).mp3")
        
        guard fileManager.fileExists(atPath: cachedFileURL.path),
              let attributes = try? fileManager.attributesOfItem(atPath: cachedFileURL.path),
              let fileSize = attributes[.size] as? Int64, fileSize > 1024 else {
            return nil
        }
        
        return cachedFileURL
    }
    
    func cacheAudioFile(from remotePath: String, songID: String) async throws -> URL {
        let remoteURL = URL(string: remotePath, relativeTo: Config.apiBaseURL)!
        let cachedFileURL = audioCacheDirectory.appendingPathComponent("\(songID).mp3")
        
    
        let (tempURL, response) = try await URLSession.shared.download(from: remoteURL)
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "AudioCache", code: 400,
                         userInfo: [NSLocalizedDescriptionKey: "Failed to download audio file"])
        }
        
        if fileManager.fileExists(atPath: cachedFileURL.path) {
            try fileManager.removeItem(at: cachedFileURL)
        }
        try fileManager.moveItem(at: tempURL, to: cachedFileURL)
        
        try await updateSongCacheStatus(songID: songID, isCached: true)
        
        return cachedFileURL
    }
    
    func clearAudioCache() async throws {
        if fileManager.fileExists(atPath: audioCacheDirectory.path) {
            try fileManager.removeItem(at: audioCacheDirectory)
            createAudioCacheDirectory()
            
            try await resetAllSongCacheFlags()
        }
    }
    
    func getAudioCacheSize() async -> Int64 {
        guard fileManager.fileExists(atPath: audioCacheDirectory.path) else { return 0 }
        
        do {
            let contents = try fileManager.contentsOfDirectory(at: audioCacheDirectory,
                                                             includingPropertiesForKeys: [.fileSizeKey])
            var totalSize: Int64 = 0
            for url in contents {
                let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
                totalSize += Int64(fileSize)
            }
            return totalSize
        } catch {
            return 0
        }
    }
    
    // MARK: - Private Methods
    
    private func createAudioCacheDirectory() {
        if !fileManager.fileExists(atPath: audioCacheDirectory.path) {
            try? fileManager.createDirectory(at: audioCacheDirectory, withIntermediateDirectories: true)
        }
    }
    
    private func updateSongCacheStatus(songID: String, isCached: Bool) async throws {
        try await storageService.updateSongCacheStatus(songID: songID, isCached: isCached)
    }
    
    private func resetAllSongCacheFlags() async throws {
        try await storageService.resetAllSongCacheFlags()  
    }

}
