import AVFoundation
import Accelerate
import Foundation

/// Reads short PCM windows from the local track and converts them into
/// logarithmically spaced frequency-band levels for the player visualizer.
final class AudioSpectrumAnalyzer: @unchecked Sendable {
    // AVAudioFile and FFTSetup are accessed only on this serial queue.
    private let processingQueue = DispatchQueue(
        label: "com.camilarock.Pulse.audio-spectrum",
        qos: .userInitiated
    )
    private let audioFile: AVAudioFile
    private let fftSize = 4_096
    private let bandCount = 48
    private let sampleRate: Double
    private let log2n: vDSP_Length
    private let fftSetup: FFTSetup
    private let window: [Float]

    init(url: URL) throws {
        let file = try AVAudioFile(forReading: url)
        let exponent = vDSP_Length(log2(Double(4_096)))

        guard let setup = vDSP_create_fftsetup(exponent, FFTRadix(kFFTRadix2)) else {
            throw AnalyzerError.couldNotCreateFFTSetup
        }

        var generatedWindow = [Float](repeating: 0, count: 4_096)
        vDSP_hann_window(
            &generatedWindow,
            vDSP_Length(4_096),
            Int32(vDSP_HANN_NORM)
        )

        self.audioFile = file
        self.sampleRate = file.processingFormat.sampleRate
        self.log2n = exponent
        self.fftSetup = setup
        self.window = generatedWindow
    }

    deinit {
        vDSP_destroy_fftsetup(fftSetup)
    }

    /// Runs file decoding and FFT work away from the main thread.
    func bands(at time: TimeInterval) async -> [CGFloat] {
        await withCheckedContinuation { continuation in
            processingQueue.async {
                continuation.resume(returning: self.computeBands(at: time))
            }
        }
    }

    /// Returns normalized magnitudes for 48 logarithmic frequency bands.
    /// The time position is read from the same local file used by AVAudioPlayer.
    private func computeBands(at time: TimeInterval) -> [CGFloat] {
        guard audioFile.length > 0 else {
            return Array(repeating: 0, count: bandCount)
        }

        let lastValidStart = max(
            0,
            audioFile.length - AVAudioFramePosition(fftSize)
        )
        let requestedFrame = AVAudioFramePosition(max(0, time) * sampleRate)
        let centeredFrame = max(0, requestedFrame - AVAudioFramePosition(fftSize / 2))
        audioFile.framePosition = min(centeredFrame, lastValidStart)

        guard let buffer = AVAudioPCMBuffer(
            pcmFormat: audioFile.processingFormat,
            frameCapacity: AVAudioFrameCount(fftSize)
        ) else {
            return Array(repeating: 0, count: bandCount)
        }

        do {
            try audioFile.read(into: buffer, frameCount: AVAudioFrameCount(fftSize))
        } catch {
            return Array(repeating: 0, count: bandCount)
        }

        guard let channelData = buffer.floatChannelData,
              buffer.frameLength > 0 else {
            return Array(repeating: 0, count: bandCount)
        }

        let channelCount = max(1, Int(buffer.format.channelCount))
        var samples = [Float](repeating: 0, count: fftSize)
        for frame in 0..<Int(buffer.frameLength) {
            var mixedSample: Float = 0
            for channel in 0..<channelCount {
                mixedSample += channelData[channel][frame]
            }
            samples[frame] = mixedSample / Float(channelCount)
        }

        var windowedSamples = [Float](repeating: 0, count: fftSize)
        vDSP_vmul(
            samples,
            1,
            window,
            1,
            &windowedSamples,
            1,
            vDSP_Length(fftSize)
        )

        var real = [Float](repeating: 0, count: fftSize / 2)
        var imaginary = [Float](repeating: 0, count: fftSize / 2)

        let magnitudes: [Float] = real.withUnsafeMutableBufferPointer { realBuffer in
            imaginary.withUnsafeMutableBufferPointer { imaginaryBuffer in
                var splitComplex = DSPSplitComplex(
                    realp: realBuffer.baseAddress!,
                    imagp: imaginaryBuffer.baseAddress!
                )

                windowedSamples.withUnsafeBufferPointer { sampleBuffer in
                    sampleBuffer.baseAddress!.withMemoryRebound(
                        to: DSPComplex.self,
                        capacity: fftSize / 2
                    ) { complexSamples in
                        vDSP_ctoz(
                            complexSamples,
                            2,
                            &splitComplex,
                            1,
                            vDSP_Length(fftSize / 2)
                        )
                    }
                }

                vDSP_fft_zrip(
                    fftSetup,
                    &splitComplex,
                    1,
                    log2n,
                    FFTDirection(FFT_FORWARD)
                )

                var output = [Float](repeating: 0, count: fftSize / 2)
                vDSP_zvmags(
                    &splitComplex,
                    1,
                    &output,
                    1,
                    vDSP_Length(fftSize / 2)
                )
                return output
            }
        }

        return makeLogarithmicBands(from: magnitudes)
    }

    private func makeLogarithmicBands(from magnitudes: [Float]) -> [CGFloat] {
        let minimumFrequency = 35.0
        let maximumFrequency = min(sampleRate / 2, 16_000.0)
        let frequencyRatio = maximumFrequency / minimumFrequency

        return (0..<bandCount).map { band in
            let lowerFrequency = minimumFrequency * pow(
                frequencyRatio,
                Double(band) / Double(bandCount)
            )
            let upperFrequency = minimumFrequency * pow(
                frequencyRatio,
                Double(band + 1) / Double(bandCount)
            )

            let lowerBin = min(
                fftSize / 2 - 1,
                max(1, Int(lowerFrequency / sampleRate * Double(fftSize)))
            )
            let upperBin = min(
                fftSize / 2,
                max(lowerBin + 1, Int(upperFrequency / sampleRate * Double(fftSize)))
            )

            let values = magnitudes[lowerBin..<upperBin]
            let meanSquare = values.reduce(Float.zero, +) / Float(values.count)
            let amplitude = sqrt(meanSquare) / Float(fftSize / 2)
            let decibels = 20 * log10(amplitude + 1e-8)

            // A fixed dB window gives quiet and loud passages useful visual range.
            let normalized = min(1, max(0, (decibels + 72) / 72))
            return CGFloat(normalized)
        }
    }

    private enum AnalyzerError: Error {
        case couldNotCreateFFTSetup
    }
}
