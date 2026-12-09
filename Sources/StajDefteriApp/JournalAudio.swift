import AVFoundation
import Foundation
import Observation
import Speech
import StajDefteriCore
import SwiftUI

/// All recordings and recognition results stay on the device.
@MainActor
@Observable
final class JournalAudio {
    private(set) var recording = false
    private(set) var requesting = false
    private(set) var playingID: UUID?
    private(set) var transcribingID: UUID?
    var failure: String?

    @ObservationIgnored private var recorder: AVAudioRecorder?
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var recognizer: SFSpeechRecognizer?
    @ObservationIgnored private var speechTask: SFSpeechRecognitionTask?
    @ObservationIgnored private var timer: Task<Void, Never>?
    @ObservationIgnored private var playbackMonitor: Task<Void, Never>?
    @ObservationIgnored private var speechTimeout: Task<Void, Never>?
    @ObservationIgnored private var staged: [UUID: URL] = [:]
    @ObservationIgnored private var recordingURL: URL?
    @ObservationIgnored private var pendingRecording: UUID?
    @ObservationIgnored private var speechGeneration = UUID()
    @ObservationIgnored private var recordingGeneration = UUID()

    private let temporaryDirectory = JournalAudio.temporaryRoot.appendingPathComponent(UUID().uuidString, isDirectory: true)

    static var temporaryRoot: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("StajVoiceDrafts", isDirectory: true)
    }

    var isBusy: Bool { requesting || recording || transcribingID != nil }
    func localFile(for id: UUID) -> URL? { staged[id] }

    func beginRecord(didFinish: @escaping @MainActor (JournalAudioNote) -> Void) async {
        guard !isBusy else { return }
        stopPlaying()
        requesting = true
        let generation = UUID()
        recordingGeneration = generation
        defer { requesting = false }
        let allowed = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
        }
        guard recordingGeneration == generation else { return }
        guard allowed else {
            failure = "Ses notu için Ayarlar’dan Staj Defteri’nin mikrofon erişimine izin verin."
            return
        }
        do {
            try FileManager.default.createDirectory(at: temporaryDirectory, withIntermediateDirectories: true)
            let id = UUID()
            let url = temporaryDirectory.appendingPathComponent(id.uuidString).appendingPathExtension("m4a")
            recordingURL = url
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            let audioRecorder = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 24_000,
                AVNumberOfChannelsKey: 1,
                AVEncoderBitRateKey: 48_000,
            ])
            guard audioRecorder.prepareToRecord(), audioRecorder.record(forDuration: 60) else {
                abortRecording()
                failure = "Ses kaydı başlatılamadı. Mikrofonun kullanılabilir olduğundan emin olun."
                return
            }
            recorder = audioRecorder
            pendingRecording = id
            recording = true
            timer = Task { [weak self] in
                try? await Task.sleep(for: .seconds(60))
                guard !Task.isCancelled, let self, let result = self.finishRecording() else { return }
                didFinish(result)
            }
        } catch {
            abortRecording()
            failure = "Ses kaydı başlatılamadı. Mikrofonun kullanılabilir olduğundan emin olun."
        }
    }

    func finishRecording() -> JournalAudioNote? {
        guard let recorder, let id = pendingRecording, let url = recordingURL else { return nil }
        recorder.stop()
        self.recorder = nil
        recording = false
        timer?.cancel()
        timer = nil
        pendingRecording = nil
        recordingURL = nil
        deactivateSession()
        guard let check = try? AVAudioPlayer(contentsOf: url), check.duration >= 0.3 else {
            try? FileManager.default.removeItem(at: url)
            failure = "Ses kaydı çok kısa veya okunamadı. Yeniden kaydedin."
            return nil
        }
        staged[id] = url
        return JournalAudioNote(id: id)
    }

    func abortRecording() {
        recordingGeneration = UUID()
        timer?.cancel()
        timer = nil
        recorder?.stop()
        recorder = nil
        if let recordingURL { try? FileManager.default.removeItem(at: recordingURL) }
        recordingURL = nil
        pendingRecording = nil
        recording = false
        deactivateSession()
    }

    func togglePlayback(id: UUID, url: URL) {
        guard !isBusy else { return }
        if playingID == id { stopPlaying(); return }
        stopPlaying()
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let newPlayer = try AVAudioPlayer(contentsOf: url)
            guard newPlayer.play() else { throw JournalStoreError.audioUnavailable }
            player = newPlayer
            playingID = id
            playbackMonitor = Task { [weak self] in
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(250))
                    guard !Task.isCancelled, let self else { return }
                    if self.player?.isPlaying != true { self.stopPlaying(); return }
                }
            }
        } catch {
            stopPlaying()
            deactivateSession()
            failure = JournalStoreError.audioUnavailable.localizedDescription
        }
    }

    func stopPlaying() {
        playbackMonitor?.cancel()
        playbackMonitor = nil
        let hadPlayer = player != nil
        player?.stop()
        player = nil
        playingID = nil
        if hadPlayer { deactivateSession() }
    }

    func transcribe(id: UUID, url: URL, apply: @escaping @MainActor (String) -> Void) async {
        guard !isBusy else { return }
        stopPlaying()
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "tr-TR")),
              recognizer.supportsOnDeviceRecognition else {
            failure = "Bu cihazda çevrimdışı Türkçe konuşma tanıma kullanılamıyor. Kaydı dinleyip metni elle ekleyebilirsiniz."
            return
        }
        requesting = true
        let generation = UUID()
        speechGeneration = generation
        let authorized = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
        }
        requesting = false
        guard speechGeneration == generation else { return }
        guard authorized else {
            failure = "Metne dönüştürmek için Ayarlar’dan Konuşma Tanıma erişimine izin verin veya metni elle ekleyin."
            return
        }
        guard recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            failure = "Çevrimdışı Türkçe konuşma tanıma hazır değil. Metni elle ekleyebilirsiniz."
            return
        }

        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        self.recognizer = recognizer
        transcribingID = id
        speechTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let complete = result?.isFinal == true
            let text = result?.bestTranscription.formattedString ?? ""
            let failed = error != nil
            Task { @MainActor [weak self] in
                guard let self, self.speechGeneration == generation else { return }
                if complete && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.cancelSpeech()
                    apply(text)
                } else if failed || complete {
                    self.cancelSpeech()
                    self.failure = "Konuşma metne dönüştürülemedi. Kaydı dinleyip metni elle ekleyebilirsiniz."
                }
            }
        }
        speechTimeout = Task { [weak self] in
            try? await Task.sleep(for: .seconds(60))
            guard !Task.isCancelled, let self, self.speechGeneration == generation else { return }
            self.cancelSpeech()
            self.failure = "Metne dönüştürme zamanında tamamlanmadı. Kaydınız silinmedi."
        }
    }

    func cancelSpeech() {
        speechGeneration = UUID()
        speechTimeout?.cancel()
        speechTimeout = nil
        speechTask?.cancel()
        speechTask = nil
        recognizer = nil
        transcribingID = nil
    }

    func remove(id: UUID) {
        if playingID == id { stopPlaying() }
        if transcribingID == id { cancelSpeech() }
        if let temporary = staged.removeValue(forKey: id) {
            try? FileManager.default.removeItem(at: temporary)
        }
    }

    func copyStagedData() throws -> [UUID: Data] {
        try staged.mapValues { try Data(contentsOf: $0) }
    }

    func clear() {
        abortRecording()
        stopPlaying()
        cancelSpeech()
        staged.removeAll()
        try? FileManager.default.removeItem(at: temporaryDirectory)
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

@MainActor
struct EntryDraftSheet: View {
    @Environment(\.dismiss) private var dismiss
    let entry: JournalEntry
    let apply: (JournalDraft) -> Void
    @State private var notes = JournalDraftNotes()
    @State private var draft: JournalDraft?
    @State private var showsPreview = false

    var body: some View {
        NavigationStack {
            Form {
                if showsPreview, let binding = Binding($draft) {
                    Text("Word’e aktarılacak metni gözden geçirin. İsterseniz burada düzenleyin.")
                        .foregroundStyle(.secondary)
                        .useNativeInteractiveKeyboardPan()
                    draftField("Ne yaptım", text: binding.work)
                    draftField("Nasıl yaptım", text: binding.method)
                    draftField("Sonuç", text: binding.result)
                    draftField("Öğrendiklerim", text: binding.learning)
                    if !entry.photos.isEmpty {
                        Section("Fotoğraflar") {
                            ForEach(Array(entry.photos.enumerated()), id: \.element.id) { offset, photo in
                                Text(photo.caption.isEmpty ? "Fotoğraf \(offset + 1)" : photo.caption)
                            }
                        }
                    }
                    Button("Taslağı günlüğe uygula") {
                        guard let draft else { return }
                        apply(draft)
                        dismiss()
                    }
                } else {
                    Text("Kısa notları uygun alanlara ekleyin. Ses notlarının düzenlenmiş metni “Ne yaptım” bölümüne eklenir. Fotoğraf açıklamaları kendi fotoğrafında kalır.")
                        .foregroundStyle(.secondary)
                        .useNativeInteractiveKeyboardPan()
                    draftField("Kısa not: Ne yaptım", text: $notes.work)
                    draftField("Kısa not: Nasıl yaptım", text: $notes.method)
                    draftField("Kısa not: Sonuç", text: $notes.result)
                    draftField("Kısa not: Öğrendiklerim", text: $notes.learning)
                    Button("Taslağı önizle") {
                        draft = JournalDraft(entry: entry, notes: notes)
                        showsPreview = true
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
            .navigationTitle("Günlük taslağı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(showsPreview ? "Notlara dön" : "Vazgeç") {
                        if showsPreview { showsPreview = false } else { dismiss() }
                    }
                }
            }
        }
    }

    private func draftField(_ title: String, text: Binding<String>) -> some View {
        Section(title) {
            TextEditor(text: text)
                .frame(minHeight: 72)
                .accessibilityLabel(title)
        }
    }
}
