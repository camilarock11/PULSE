import SwiftUI
import AVFoundation

struct ContentView: View {

    @State private var audioPlayer: AVAudioPlayer?
    @State private var isPlaying = false
    @State private var elapsedTime: Double = 0
    @State private var duration: Double = 32.03
    @State private var spectrumAnalyzer: AudioSpectrumAnalyzer?
    @State private var frequencyBands = Array(repeating: CGFloat(0.04), count: 48)

    var body: some View {

        ZStack {
            Color(red: 0.035, green: 0.035, blue: 0.055)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                header
                Spacer()
                artwork
                trackInformation
                waveform
                progressSection
                playbackControls
                Spacer()
                footer
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 20)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            configureAudioPlayer()
        }
        .task {
            while !Task.isCancelled {
                if let player = audioPlayer {
                    if player.isPlaying {
                        elapsedTime = player.currentTime

                        if let spectrumAnalyzer {
                            let playbackPosition = player.currentTime
                            let newBands = await spectrumAnalyzer.bands(at: playbackPosition)
                            guard !Task.isCancelled else { break }
                            frequencyBands = zip(frequencyBands, newBands).map { current, next in
                                current * 0.35 + next * 0.65
                            }
                        }
                    } else if isPlaying {
                        elapsedTime = player.duration
                        isPlaying = false
                    }
                }

                do {
                    try await Task.sleep(for: .milliseconds(50))
                } catch {
                    break
                }
            }
        }
    }

    // MARK: - Audio Configuration

    private func configureAudioPlayer() {
        guard let url = Bundle.main.url(
            forResource: "PULSE_Midnight_Dreams_Original",
            withExtension: "mp3"
        ) else {
            print("ERROR: MP3 file not found in Bundle.")
            return
        }

        do {
            spectrumAnalyzer = try AudioSpectrumAnalyzer(url: url)
        } catch {
            print("SPECTRUM ANALYZER ERROR: \(error.localizedDescription)")
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)

            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()

            audioPlayer = player
            duration = player.duration
            print("PULSE AUDIO READY: \(player.duration) seconds")
        } catch {
            print("AUDIO ERROR: \(error.localizedDescription)")
        }
    }

    // MARK: - Playback

    private func togglePlayback() {
        guard let player = audioPlayer else {
            print("Audio player is not ready.")
            return
        }

        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            if elapsedTime >= duration {
                player.currentTime = 0
                elapsedTime = 0
            }
            isPlaying = player.play()
        }
    }

    private func seek(to value: Double) {
        elapsedTime = value
        audioPlayer?.currentTime = value
    }

    private func skipForward() {
        seek(to: min(elapsedTime + 15, duration))
    }

    private func skipBackward() {
        seek(to: max(elapsedTime - 15, 0))
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 5) {
            Text("PULSE")
                .font(.system(size: 14, weight: .bold))
                .tracking(6)

            Text("NOW PLAYING")
                .font(.system(size: 9, weight: .medium))
                .tracking(3)
                .foregroundStyle(.white.opacity(0.4))
        }
        .foregroundStyle(.white)
    }

    // MARK: - Artwork

    private var artwork: some View {
        ZStack {
            Circle()
                .fill(.purple.opacity(0.2))
                .frame(width: 230, height: 230)
                .blur(radius: 55)

            Image(systemName: "waveform")
                .font(.system(size: 100, weight: .ultraLight))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .purple.opacity(0.7), radius: 25)
        }
        .frame(height: 230)
    }

    // MARK: - Track Information

    private var trackInformation: some View {
        VStack(spacing: 8) {
            Text("Midnight Dreams")
                .font(.system(size: 27, weight: .bold))
                .foregroundStyle(.white)

            Text("PULSE ORIGINALS")
                .font(.system(size: 11, weight: .medium))
                .tracking(3)
                .foregroundStyle(.white.opacity(0.45))
        }
    }

    // MARK: - Waveform

    private var waveform: some View {
        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30,
                paused: !isPlaying
            )
        ) { timeline in
            Canvas { context, size in
                let barCount = frequencyBands.count
                let spacing: CGFloat = 4
                let barWidth = (
                    size.width - CGFloat(barCount - 1) * spacing
                ) / CGFloat(barCount)

                for index in 0..<barCount {
                    let intensity = frequencyBands[index]
                    let height = 4 + (intensity * 62)

                    let x = CGFloat(index) * (barWidth + spacing)
                    let y = (size.height - height) / 2
                    let rect = CGRect(x: x, y: y, width: barWidth, height: height)

                    context.fill(
                        Path(roundedRect: rect, cornerRadius: barWidth / 2),
                        with: .linearGradient(
                            Gradient(colors: [.purple, .blue]),
                            startPoint: CGPoint(x: x, y: y),
                            endPoint: CGPoint(x: x, y: y + height)
                        )
                    )
                }
            }
        }
        .frame(height: 70)
    }

    // MARK: - Progress

    private var progressSection: some View {
        VStack(spacing: 8) {
            Slider(
                value: Binding(
                    get: { elapsedTime },
                    set: { seek(to: $0) }
                ),
                in: 0...max(duration, 0.1)
            )
            .tint(.purple)

            HStack {
                Text(formatTime(elapsedTime))
                Spacer()
                Text(formatTime(duration))
            }
            .font(.system(size: 11, design: .monospaced))
            .foregroundStyle(.white.opacity(0.5))
        }
    }

    // MARK: - Playback Controls

    private var playbackControls: some View {
        HStack(spacing: 42) {
            Button(action: skipBackward) {
                Image(systemName: "gobackward.15")
                    .font(.system(size: 24))
            }

            Button(action: togglePlayback) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 76, height: 76)
                    .background(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: .purple.opacity(0.4), radius: 20)
            }

            Button(action: skipForward) {
                Image(systemName: "goforward.15")
                    .font(.system(size: 24))
            }
        }
        .foregroundStyle(.white)
        .buttonStyle(.plain)
    }

    // MARK: - Footer

    private var footer: some View {
        Text(isPlaying ? "NOW PLAYING" : "PAUSED")
            .font(.system(size: 10, weight: .bold))
            .tracking(3)
            .foregroundStyle(.white.opacity(0.45))
    }

    // MARK: - Time Formatter

    private func formatTime(_ seconds: Double) -> String {
        let value = Int(seconds)
        return String(format: "%02d:%02d", value / 60, value % 60)
    }
}

#Preview {
    ContentView()
}
