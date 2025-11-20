import SwiftUI

struct PlayerView: View {
    // MARK: - Dependencies
    @ObservedObject var playerViewModel: PlayerViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var sliderValue: Double = 0.0
    @State private var isSliderBeingDragged = false

    var body: some View {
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
                center: .topLeading,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    Button(action: { dismiss() }) {
                        HStack {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .medium))
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 30)
                
                VStack(spacing: 32) {
                    if let artworkURLString = playerViewModel.currentSong?.artworkURL,
                       let artworkURL = URL(string: artworkURLString, relativeTo: Config.apiBaseURL) {
                        AsyncImage(url: artworkURL) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 280, height: 280)
                                .cornerRadius(20)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    .white.opacity(0.2),
                                                    .white.opacity(0.05)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1
                                        )
                                )
                                .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 8)
                        } placeholder: {
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.22, green: 0.22, blue: 0.25),
                                    Color(red: 0.18, green: 0.18, blue: 0.21)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .frame(width: 280, height: 280)
                            .cornerRadius(20)
                            .overlay(
                                Image(systemName: "music.note")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.4))
                            )
                        }
                    } else {
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.22, green: 0.22, blue: 0.25),
                                Color(red: 0.18, green: 0.18, blue: 0.21)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: 280, height: 280)
                        .cornerRadius(20)
                        .overlay(
                            Image(systemName: "music.note")
                                .font(.system(size: 50))
                                .foregroundColor(.white.opacity(0.4))
                        )
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }

                    VStack(spacing: 8) {
                        if let currentSong = playerViewModel.currentSong {
                            Text(currentSong.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                                .padding(.horizontal, 40)
                            
                            Text(playerViewModel.currentArtist?.name ?? currentSong.artistID)
                                .font(.system(size: 18, weight: .medium))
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
                                .lineLimit(1)
                                .padding(.horizontal, 40)
                        } else {
                            Text("No song playing")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white.opacity(0.7))
                        }
                    }

                    VStack(spacing: 12) {
                        ProgressSliderWrapper(
                            value: $sliderValue,
                            duration: max(playerViewModel.duration, 1),
                            onEditingChanged: { isEditing in
                                isSliderBeingDragged = isEditing
                                if !isEditing {
                                    playerViewModel.seek(to: sliderValue)
                                }
                            }
                        )
                        .frame(height: 4)
                        .padding(.horizontal, 40)
                        
                        HStack {
                            Text(formatTime(isSliderBeingDragged ? sliderValue : playerViewModel.currentTime))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Spacer()
                            
                            Text(formatTime(playerViewModel.duration))
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.horizontal, 40)
                    }

                    HStack(spacing: 40) {
                        Button(action: {
                            playerViewModel.playPreviousSong()
                        }) {
                            Image(systemName: "backward.fill")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 50, height: 50)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(25)
                        }

                        Button(action: {
                            playerViewModel.togglePlayPause()
                        }) {
                            Image(systemName: playerViewModel.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.white)
                                .background(
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 0.25, green: 0.25, blue: 0.30),
                                                    Color(red: 0.20, green: 0.20, blue: 0.25)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 70, height: 70)
                                )
                        }

                        Button(action: {
                            playerViewModel.playNextSong()
                        }) {
                            Image(systemName: "forward.fill")
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.white.opacity(0.8))
                                .frame(width: 50, height: 50)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(25)
                        }
                    }
                    .padding(.top, 10)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onReceive(playerViewModel.$currentTime) { newTime in
            if !isSliderBeingDragged {
                sliderValue = newTime
            }
        }
        .onAppear {
            sliderValue = playerViewModel.currentTime
        }
        .onDisappear {
            if playerViewModel.isPlaying {
                playerViewModel.togglePlayPause()
            }
        }
    }

    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let totalSeconds = Int(timeInterval)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
