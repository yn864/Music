import SwiftUI
import SwiftData

// MARK: - Coordinator for shared dependencies
class AppCoordinator: ObservableObject {
    @Published var playerService: PlayerService
    @Published var musicRepository: MusicRepository
    @Published var playerInteractor: PlayerInteractor
    @Published var playerViewModel: PlayerViewModel
    @Published var albumDetailInteractor: AlbumDetailInteractor
    @Published var albumDetailViewModel: AlbumDetailViewModel
    @Published var homeViewModel: HomeViewModel
    @Published var searchViewModel: SearchViewModel
    @Published var playlistService: PlaylistService
    @Published var playlistInteractor: PlaylistInteractor
    @Published var playlistViewModel: PlaylistViewModel
    @Published var libraryInteractor: LibraryInteractor
    @Published var libraryViewModel: LibraryViewModel

    @Published var addToPlaylistInteractor: AddToPlaylistInteractor
    @Published var addToPlaylistViewModel: AddToPlaylistViewModel

    init() {
        do {
            let schema = Schema([SwiftDataSong.self, SwiftDataAlbum.self, SwiftDataArtist.self, SwiftDataPlaylist.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            let container = try ModelContainer(for: schema, configurations: [configuration])

            let networkService = NetworkService(baseURL: Config.apiBaseURL)
            let storageService = SwiftDataStorageService(container: container)
            let musicRepo = MusicRepository(networkService: networkService, storageService: storageService)
            let playerServ = PlayerService(musicRepository: musicRepo)
            let playerInteract = PlayerInteractor(musicRepository: musicRepo, playerService: playerServ)
            let playerVM = PlayerViewModel(playerInteractor: playerInteract, playerService: playerServ)
            let albumDetailInteract = AlbumDetailInteractor(musicRepository: musicRepo, playerInteractor: playerInteract)
            let albumDetailVM = AlbumDetailViewModel(interactor: albumDetailInteract)
            let homeInteractor = HomeInteractor(musicRepository: musicRepo)
            let homeVM = HomeViewModel(interactor: homeInteractor)
            let searchInteractor = SearchInteractor(
                musicRepository: musicRepo,
                playerInteractor: playerInteract
            )
            let searchVM = SearchViewModel(interactor: searchInteractor)
            let playlistServ = PlaylistService(musicRepository: musicRepo)
            let playlistInteract = PlaylistInteractor(
                playlistService: playlistServ,
                playerInteractor: playerInteract,
                musicRepository: musicRepo
            )
            let playlistVM = PlaylistViewModel(interactor: playlistInteract)
            let libraryInteract = LibraryInteractor(musicRepository: musicRepo)
            let libraryVM = LibraryViewModel(interactor: libraryInteract)
            let addToPlaylistInteract = AddToPlaylistInteractor(
                musicRepository: musicRepo,
                libraryInteractor: libraryInteract,
                playlistService: playlistServ
            )
            let addToPlaylistVM = AddToPlaylistViewModel(interactor: addToPlaylistInteract)

            self.musicRepository = musicRepo
            self.playerService = playerServ
            self.playerInteractor = playerInteract
            self.playerViewModel = playerVM
            self.albumDetailInteractor = albumDetailInteract
            self.albumDetailViewModel = albumDetailVM
            self.homeViewModel = homeVM
            self.searchViewModel = searchVM
            self.playlistService = playlistServ
            self.playlistInteractor = playlistInteract
            self.playlistViewModel = playlistVM
            self.libraryInteractor = libraryInteract
            self.libraryViewModel = libraryVM
            self.addToPlaylistInteractor = addToPlaylistInteract
            self.addToPlaylistViewModel = addToPlaylistVM

        } catch {
            fatalError("Failed to create AppCoordinator: \(error)")
        }
    }
}

// MARK: - Compact Custom Tab Bar
struct CustomTabBarView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: "house.fill",
                isSelected: selectedTab == 0
            ) {
                selectedTab = 0
            }
            
            Spacer()
            
            TabBarButton(
                icon: "magnifyingglass",
                isSelected: selectedTab == 1
            ) {
                selectedTab = 1
            }
            
            Spacer()
            
            TabBarButton(
                icon: "music.note.list",
                isSelected: selectedTab == 2
            ) {
                selectedTab = 2
            }
        }
        .padding(.horizontal, 50)
        .frame(height: 60) // Компактная высота
        .background(
            // Мягкий полупрозрачный фон
            Color(red: 0.12, green: 0.12, blue: 0.14)
        )
        .overlay(
            // Тонкая верхняя линия
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(.white.opacity(0.1)),
            alignment: .top
        )
    }
}

// MARK: - Compact Tab Bar Button
struct TabBarButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(
                    isSelected ? .white : .white.opacity(0.4) // Меньше контраста
                )
                .frame(width: 44, height: 44)
        }
    }
}

// MARK: - Updated ContentView
struct ContentView: View {
    @StateObject private var appCoordinator = AppCoordinator()
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Основной контент
            Group {
                switch selectedTab {
                case 0:
                    NavigationStack {
                        HomeView(
                            viewModel: appCoordinator.homeViewModel,
                            albumDetailViewModel: appCoordinator.albumDetailViewModel,
                            playerViewModel: appCoordinator.playerViewModel,
                            addToPlaylistViewModel: appCoordinator.addToPlaylistViewModel
                        )
                    }
                case 1:
                    NavigationStack {
                        SearchView(
                            viewModel: appCoordinator.searchViewModel,
                            albumDetailViewModel: appCoordinator.albumDetailViewModel,
                            playerViewModel: appCoordinator.playerViewModel,
                            addToPlaylistViewModel: appCoordinator.addToPlaylistViewModel
                        )
                    }
                case 2:
                    NavigationStack {
                        LibraryView(
                            viewModel: appCoordinator.libraryViewModel,
                            playerViewModel: appCoordinator.playerViewModel,
                            playlistViewModel: appCoordinator.playlistViewModel
                        )
                    }
                default:
                    EmptyView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Компактный TabBar
            CustomTabBarView(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
