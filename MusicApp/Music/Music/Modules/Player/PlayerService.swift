import AVFoundation
import Foundation
import OSLog
import Combine

// MARK: - PlayerServiceProtocol
protocol PlayerServiceProtocol: AnyObject {
    var currentSong: Song? { get }
    var isPlaying: Bool { get }
    var currentTime: TimeInterval { get }
    var duration: TimeInterval { get }

    var currentSongPublisher: Published<Song?>.Publisher { get }
    var isPlayingPublisher: Published<Bool>.Publisher { get }
    var currentTimePublisher: Published<TimeInterval>.Publisher { get }
    var durationPublisher: Published<TimeInterval>.Publisher { get }

    func load(_ song: Song)
    func play()
    func pause()
    func togglePlayPause()
    func seek(to time: TimeInterval)
}

// MARK: - PlayerService Implementation
class PlayerService: PlayerServiceProtocol, ObservableObject {
    // MARK: - Published Properties (ObservableObject State)
    @Published private(set) var currentSong: Song?
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var isSeeking: Bool = false

    // MARK: - Publisher Properties (for protocol)
    var currentSongPublisher: Published<Song?>.Publisher { $currentSong }
    var isPlayingPublisher: Published<Bool>.Publisher { $isPlaying }
    var currentTimePublisher: Published<TimeInterval>.Publisher { $currentTime }
    var durationPublisher: Published<TimeInterval>.Publisher { $duration }

    // MARK: - Private Properties
    private var player: AVPlayer?
    private var currentPlayerItem: AVPlayerItem?
    private var timeObserver: Any?
    private var durationObserver: NSKeyValueObservation?
    private let logger = Logger(subsystem: "MusicPlayer", category: "PlayerService")
    
    // MARK: - Dependencies
    private let musicRepository: MusicRepositoryProtocol
    
    // MARK: - Initialization
    init(musicRepository: MusicRepositoryProtocol) {
        self.musicRepository = musicRepository
        setupAudioSession()
    }

    deinit {
        cleanup()
    }

    // MARK: - PlayerServiceProtocol Implementation
    func load(_ song: Song) {
        logger.info("Загрузка песни: \(song.title)")

        cleanupPlayer()

        Task {
            do {
                let audioURL = try await getAudioURL(for: song)
                
                await MainActor.run {
                    self.setupPlayer(with: audioURL, song: song)
                    self.logger.info("Песня загружена: \(song.title)")
                }
            } catch {
                await MainActor.run {
                    self.logger.error("Ошибка загрузки песни: \(song.title) - \(error)")
                }
            }
        }
    }

    func play() {
        player?.play()
        isPlaying = true
        logger.info("Воспроизведение запущено.")
    }

    func pause() {
        player?.pause()
        isPlaying = false
        logger.info("Воспроизведение приостановлено.")
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func seek(to time: TimeInterval) {
        guard let player = player else {
            logger.warning("Player недоступен для перемотки.")
            return
        }

        isSeeking = true
        currentTime = time

        let seekTime = CMTime(seconds: time, preferredTimescale: 1000)
        player.seek(to: seekTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] completed in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if completed {
                    self.isSeeking = false
                }
            }
        }
    }

    // MARK: - Private Helper Methods
    
    private func getAudioURL(for song: Song) async throws -> URL {
        logger.info("Поиск аудио для: \(song.title) (ID: \(song.id))")
        
        // 1. Сначала проверяем кэш
        let cachedURL = await musicRepository.getCachedAudioURL(songID: song.id)
        
        if let cachedURL = cachedURL {
            logger.info("✅ Найден кэшированный файл: \(cachedURL.lastPathComponent)")
            return cachedURL
        } else {
            logger.info("❌ Кэшированный файл не найден для: \(song.title)")
        }
        
        // 2. Если нет в кэше - используем сетевой URL
        guard let localFilePathString = song.localFilePath,
              let remoteURL = URL(string: localFilePathString, relativeTo: Config.apiBaseURL) else {
            logger.error("❌ Невозможно создать URL для песни: \(song.title)")
            throw PlayerServiceError.invalidSongURL
        }
        
        return remoteURL
    }
    
    private func setupPlayer(with audioURL: URL, song: Song) {
        let newPlayerItem = AVPlayerItem(url: audioURL)
        let newPlayer = AVPlayer(playerItem: newPlayerItem)

        self.player = newPlayer
        self.currentPlayerItem = newPlayerItem
        self.currentSong = song
        self.currentTime = 0
        self.isPlaying = false

        self.duration = song.duration ?? 0

        setupDurationObserver(for: newPlayerItem)
        setupTimeObserver()
        setupPlayerItemObservers(for: newPlayerItem)

        play()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            logger.error("❌ Не удалось настроить AVAudioSession: \(error)")
        }
    }

    private func cleanup() {
        cleanupPlayer()
        logger.info("PlayerService очищен.")
    }

    private func cleanupPlayer() {
        removeTimeObserver()
        durationObserver?.invalidate()
        durationObserver = nil

        player?.pause()
        currentPlayerItem = nil
        player = nil

        currentSong = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        isSeeking = false
    }

    // MARK: - Time Observer
    private func setupTimeObserver() {
        removeTimeObserver()
        guard let player = player else {
            logger.warning("⚠️setupTimeObserver: player отсутствует.")
            return
        }

        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let seconds = time.seconds
            if seconds.isFinite && !seconds.isNaN && !self.isSeeking {
                self.currentTime = seconds
            }
        }
    }

    private func removeTimeObserver() {
        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
    }

    // MARK: - Duration Observer
    private func setupDurationObserver(for playerItem: AVPlayerItem) {
        durationObserver = playerItem.observe(\.duration, options: [.new, .initial]) { [weak self] item, change in
            guard let self = self else { return }

            let newDuration = item.duration.seconds
            if newDuration.isFinite && newDuration > 0 {
                DispatchQueue.main.async {
                    self.duration = newDuration
                    self.logger.info("Реальная длительность установлена: \(newDuration) секунд")
                }
            } else {
                DispatchQueue.main.async {
                    if let songDuration = self.currentSong?.duration, songDuration > 0 {
                        self.duration = songDuration
                        self.logger.info("Используем длительность из метаданных: \(songDuration) секунд")
                    }
                }
            }
        }
    }

    // MARK: - Player Item Observers
    private func setupPlayerItemObservers(for playerItem: AVPlayerItem) {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemDidPlayToEndTime(_:)),
            name: .AVPlayerItemDidPlayToEndTime,
            object: playerItem
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemFailedToPlay(_:)),
            name: .AVPlayerItemFailedToPlayToEndTime,
            object: playerItem
        )
    }

    // MARK: - Notification Handlers
    @objc private func playerItemDidPlayToEndTime(_ notification: Notification) {
        logger.info("Песня достигла конца.")
        isPlaying = false
        currentTime = duration
    }

    @objc private func playerItemFailedToPlay(_ notification: Notification) {
        logger.error("❌ Ошибка воспроизведения песни.")
        isPlaying = false
        if let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error {
            logger.error("❌ Ошибка AVPlayerItem: \(error)")
        }
    }
}

// MARK: - PlayerServiceError
enum PlayerServiceError: Error, LocalizedError {
    case invalidSongURL
    case audioFileNotFound
    
    var errorDescription: String? {
        switch self {
        case .invalidSongURL:
            return "Invalid song URL"
        case .audioFileNotFound:
            return "Audio file not found in cache or remote"
        }
    }
}
