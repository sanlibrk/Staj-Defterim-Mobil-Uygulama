import AVFoundation
import Combine
import PhotosUI
import StajDefteriCore
import SwiftUI
import UIKit

@MainActor
struct InternshipEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var internship: Internship
    @State private var isSaving = false
    @State private var showsDiscard = false
    @State private var failure: String?
    private let original: Internship
    private let isNew: Bool
    private let save: (Internship) async throws -> Void

    init(internship: Internship, isNew: Bool, save: @escaping (Internship) async throws -> Void) {
        _internship = State(initialValue: internship)
        original = internship
        self.isNew = isNew
        self.save = save
    }

    private var hasChanges: Bool { internship != original }
    private var canSave: Bool {
        !internship.studentName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !internship.workplace.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && internship.startDate <= internship.endDate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ad soyad", text: $internship.studentName)
                        .textContentType(.name)
                    TextField("Okul", text: $internship.school)
                    TextField("Bölüm", text: $internship.department)
                    TextField("Öğrenci numarası", text: $internship.studentNumber)
                } header: {
                    Text("Öğrenci bilgileri")
                        .useNativeInteractiveKeyboardPan()
                } footer: {
                    Text("Ad soyad ve staj yeri zorunludur.")
                }
                Section {
                    TextField("Staj yeri", text: $internship.workplace)
                        .textContentType(.organizationName)
                    DatePicker("Başlangıç", selection: $internship.startDate.dateValue, displayedComponents: .date)
                    DatePicker("Bitiş", selection: $internship.endDate.dateValue, displayedComponents: .date)
                } header: {
                    Text("Staj bilgileri")
                } footer: {
                    if internship.startDate > internship.endDate {
                        Text("Bitiş tarihi başlangıç tarihinden önce olamaz.")
                            .foregroundStyle(.red)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
            .disabled(isSaving)
            .navigationTitle(isNew ? "Yeni staj" : "Stajı düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") {
                        if hasChanges { showsDiscard = true } else { dismiss() }
                    }
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet", action: saveInternship)
                        .disabled(isSaving || !canSave)
                }
            }
            .alert(error: $failure)
            .discardChanges(isPresented: $showsDiscard) { dismiss() }
        }
        .interactiveDismissDisabled(hasChanges || isSaving)
    }

    private func saveInternship() {
        isSaving = true
        Task {
            defer { isSaving = false }
            do {
                var details = internship
                details.studentName = details.studentName.trimmingCharacters(in: .whitespacesAndNewlines)
                details.workplace = details.workplace.trimmingCharacters(in: .whitespacesAndNewlines)
                try await save(details)
                dismiss()
            } catch {
                failure = error.localizedDescription
            }
        }
    }
}

@MainActor
struct EntryEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @State private var entry: JournalEntry
    @State private var audio = JournalAudio()
    @State private var showsDraft = false
    @State private var transcriptReview: TranscriptReview?
    @State private var pendingAudioDeletion: JournalAudioNote?
    @State private var importedPhotos: [UUID: Data] = [:]
    @State private var selection: [PhotosPickerItem] = []
    @State private var showsCamera = false
    @State private var requestsCamera = false
    @State private var showsCameraSettings = false
    @State private var isImporting = false
    @State private var isSaving = false
    @State private var showsDiscard = false
    @State private var failure: String?
    private let original: JournalEntry
    private let isNew: Bool
    private let loadPhoto: (UUID) async throws -> Data
    private let loadAudio: (UUID) async throws -> URL
    private let save: (JournalEntry, [UUID: Data], [UUID: Data]) async throws -> Void

    init(
        entry: JournalEntry,
        isNew: Bool,
        loadPhoto: @escaping (UUID) async throws -> Data,
        loadAudio: @escaping (UUID) async throws -> URL,
        save: @escaping (JournalEntry, [UUID: Data], [UUID: Data]) async throws -> Void
    ) {
        _entry = State(initialValue: entry)
        original = entry
        self.isNew = isNew
        self.loadPhoto = loadPhoto
        self.loadAudio = loadAudio
        self.save = save
    }

    private var isBusy: Bool { isSaving || isImporting || requestsCamera || audio.isBusy }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Tarih", selection: $entry.date.dateValue, displayedComponents: .date)
                EntryField("Ne yaptım", text: $entry.work, configuresKeyboardPan: true)
                EntryField("Nasıl yaptım", text: $entry.method)
                EntryField("Sonuç", text: $entry.result)
                EntryField("Öğrendiklerim", text: $entry.learning)
                audioSection
                Section {
                    Button("Günlük taslağı oluştur", systemImage: "text.badge.plus") {
                        audio.stopPlaying()
                        showsDraft = true
                    }
                    .disabled(isBusy)
                } header: {
                    Text("Taslak")
                } footer: {
                    Text("Kısa not, ses metni ve fotoğraflarla günlüğünüzü hazırlayın. Taslak siz onaylamadan uygulanmaz.")
                }
                Section("Fotoğraflar") {
                    ForEach($entry.photos) { $photo in
                        let id = photo.id
                        PhotoEditor(photo: $photo, load: {
                            if let data = importedPhotos[id] { return data }
                            return try await loadPhoto(id)
                        }) {
                            entry.photos.removeAll { $0.id == id }
                            importedPhotos[id] = nil
                        }
                    }
                    PhotosPicker(selection: $selection, selectionBehavior: .ordered, matching: .images) {
                        Label("Fotoğraf seç", systemImage: "photo.on.rectangle")
                    }
                    .disabled(isBusy)
                    Button("Fotoğraf çek", systemImage: "camera", action: openCamera)
                        .disabled(isBusy)
                    if isImporting {
                        ProgressView("Fotoğraflar hazırlanıyor")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
            .disabled(isSaving)
            .navigationTitle(isNew ? "Yeni günlük kayıt" : "Günlüğü düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") {
                        if entry != original { showsDiscard = true } else { dismissEditor() }
                    }
                    .disabled(isBusy)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet", action: saveEntry)
                        .disabled(isBusy)
                }
            }
            .onChange(of: audio.failure) { _, message in
                if let message {
                    failure = message
                    audio.failure = nil
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background {
                    if let note = audio.finishRecording() { entry.audioNotes.append(note) }
                    else if audio.requesting { audio.abortRecording() }
                    audio.stopPlaying()
                    audio.cancelSpeech()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { _ in
                if let note = audio.finishRecording() { entry.audioNotes.append(note) }
                audio.stopPlaying()
            }
            .sheet(isPresented: $showsDraft) {
                EntryDraftSheet(entry: entry) { draft in
                    var edited = entry
                    draft.apply(to: &edited)
                    entry = edited
                }
            }
            .sheet(item: $transcriptReview) { review in
                TranscriptReviewSheet(review: review) { text in
                    if let index = entry.audioNotes.firstIndex(where: { $0.id == review.id }) {
                        entry.audioNotes[index].transcript = text
                    }
                }
            }
            .confirmationDialog("Ses notu kaldırılsın mı?", isPresented: audioDeletePresented, presenting: pendingAudioDeletion) { note in
                Button("Ses notunu kaldır", role: .destructive) {
                    audio.remove(id: note.id)
                    entry.audioNotes.removeAll { $0.id == note.id }
                }
                Button("Vazgeç", role: .cancel) {}
            } message: { _ in
                Text("Günlüğü kaydettiğinizde ses dosyası cihazdan silinir.")
            }
            .onChange(of: selection) { _, items in
                guard !items.isEmpty else { return }
                isImporting = true
                Task { await importSelection(items) }
            }
            .fullScreenCover(isPresented: $showsCamera) {
                CameraPicker { image in
                    showsCamera = false
                    guard let image else { return }
                    if let data = PhotoCodec.jpeg(from: image) {
                        appendPhoto(data)
                    } else {
                        failure = "Çekilen fotoğraf hazırlanamadı."
                    }
                }
                .ignoresSafeArea()
            }
            .alert("Kamera izni gerekli", isPresented: $showsCameraSettings) {
                Button("Ayarları aç") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                Button("Vazgeç", role: .cancel) {}
            } message: {
                Text("Fotoğraf çekmek için Ayarlar’dan Staj Defteri’nin kamera erişimine izin verin.")
            }
            .alert(error: $failure)
            .discardChanges(isPresented: $showsDiscard, confirm: dismissEditor)
        }
        #if DEBUG
        .task { if StorePreview.screen == "draft" { showsDraft = true } }
        #endif
        .interactiveDismissDisabled(entry != original || isBusy)
        .onDisappear { audio.stopPlaying() }
    }

    private func saveEntry() {
        isSaving = true
        Task {
            defer { isSaving = false }
            do {
                audio.stopPlaying()
                try await save(entry, importedPhotos, audio.copyStagedData())
                dismissEditor()
            } catch {
                failure = error.localizedDescription
            }
        }
    }

    private func dismissEditor() {
        audio.clear()
        dismiss()
    }

    private var audioDeletePresented: Binding<Bool> {
        Binding(get: { pendingAudioDeletion != nil }, set: { if !$0 { pendingAudioDeletion = nil } })
    }

    private var audioSection: some View {
        Section {
            ForEach(Array(entry.audioNotes.enumerated()), id: \.element.id) { offset, note in
                VStack(alignment: .leading, spacing: 10) {
                    Text("Ses notu \(offset + 1)").font(.headline)
                    if audio.transcribingID == note.id {
                        ProgressView("Türkçe metne dönüştürülüyor")
                        Button("Dönüştürmeyi durdur", action: audio.cancelSpeech)
                    } else {
                        Button(audio.playingID == note.id ? "Dinlemeyi durdur" : "Ses notunu dinle",
                               systemImage: audio.playingID == note.id ? "stop.circle" : "play.circle") {
                            Task { await play(note.id) }
                        }
                        TextField("Düzenlenebilir ses metni", text: transcriptBinding(note.id), axis: .vertical)
                        Button("Türkçe metne dönüştür", systemImage: "waveform.badge.mic") {
                            Task { await transcribe(note.id) }
                        }
                        if !note.transcript.isEmpty {
                            Text("Metni günlük taslağında kullanabilirsiniz.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                        Button("Ses notunu kaldır", systemImage: "trash", role: .destructive) {
                            pendingAudioDeletion = note
                        }
                    }
                }
                .buttonStyle(.borderless)
                .disabled(isBusy && audio.transcribingID != note.id)
            }
            if audio.recording {
                Button("Kaydı bitir", systemImage: "stop.circle") {
                    if let note = audio.finishRecording() { entry.audioNotes.append(note) }
                }
                .tint(.red)
            } else {
                Button("Ses notu kaydet", systemImage: "mic") {
                    Task {
                        await audio.beginRecord { note in entry.audioNotes.append(note) }
                    }
                }
                .disabled(isBusy || entry.audioNotes.count >= 10)
            }
        } header: {
            Text("Sesli notlar")
        } footer: {
            Text("En fazla 10 not, her biri 60 saniye. Sesler cihazda kalır; Word’e yalnızca günlüğe uyguladığınız metin aktarılır.")
        }
    }

    private func transcriptBinding(_ id: UUID) -> Binding<String> {
        Binding(get: { entry.audioNotes.first(where: { $0.id == id })?.transcript ?? "" },
                set: { text in
                    if let index = entry.audioNotes.firstIndex(where: { $0.id == id }) {
                        entry.audioNotes[index].transcript = text
                    }
                })
    }

    private func mediaURL(_ id: UUID) async throws -> URL {
        if let staged = audio.localFile(for: id) { return staged }
        return try await loadAudio(id)
    }

    private func play(_ id: UUID) async {
        do { audio.togglePlayback(id: id, url: try await mediaURL(id)) }
        catch { failure = error.localizedDescription }
    }

    private func transcribe(_ id: UUID) async {
        do {
            await audio.transcribe(id: id, url: try await mediaURL(id)) { text in
                transcriptReview = TranscriptReview(id: id, text: text)
            }
        } catch { failure = error.localizedDescription }
    }

    private func openCamera() {
        requestsCamera = true
        Task {
            defer { requestsCamera = false }
            switch await CameraPicker.access() {
            case .ready:
                showsCamera = true
            case .denied:
                showsCameraSettings = true
            case .unavailable:
                failure = "Bu cihazda kamera kullanılamıyor."
            case .restricted:
                failure = "Cihazdaki kısıtlamalar kamera erişimini engelliyor."
            }
        }
    }

    private func importSelection(_ items: [PhotosPickerItem]) async {
        defer {
            selection = []
            isImporting = false
        }
        var skipped = 0
        for item in items {
            do {
                appendPhoto(try await PhotoCodec.load(item))
            } catch {
                skipped += 1
            }
        }
        if skipped > 0 {
            failure = "\(skipped) fotoğraf yüklenemedi. Kaynağından erişilebildiğini kontrol edip tekrar seçin."
        }
    }

    private func appendPhoto(_ data: Data) {
        let photo = JournalPhoto()
        importedPhotos[photo.id] = data
        entry.photos.append(photo)
    }
}

private struct TranscriptReview: Identifiable {
    let id: UUID
    var text: String
}

@MainActor
private struct TranscriptReviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var review: TranscriptReview
    var apply: (String) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Text("Metni kontrol edip düzenleyin. Uyguladığınızda bu ses notundaki önceki metnin yerini alır.")
                    .foregroundStyle(.secondary)
                    .useNativeInteractiveKeyboardPan()
                TextEditor(text: $review.text)
                    .frame(minHeight: 120)
                    .accessibilityLabel("Ses tanıma önizlemesi")
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
            .navigationTitle("Türkçe ses metni")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Metni uygula") { apply(review.text); dismiss() }
                }
            }
        }
    }
}

private struct EntryField: View {
    let title: String
    @Binding var text: String
    let configuresKeyboardPan: Bool

    init(_ title: String, text: Binding<String>, configuresKeyboardPan: Bool = false) {
        self.title = title
        _text = text
        self.configuresKeyboardPan = configuresKeyboardPan
    }

    var body: some View {
        Section {
            TextEditor(text: $text)
                .accessibilityLabel(Text(title))
                .frame(minHeight: 88)
        } header: {
            if configuresKeyboardPan {
                Text(title).useNativeInteractiveKeyboardPan()
            } else {
                Text(title)
            }
        }
    }
}

@MainActor
private struct PhotoEditor: View {
    @Binding var photo: JournalPhoto
    let load: () async throws -> Data
    let remove: () -> Void
    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 180)
                    .clipShape(.rect(cornerRadius: 8))
                    .accessibilityHidden(true)
            } else if failed {
                Label("Fotoğraf açılamadı", systemImage: "exclamationmark.triangle")
            } else {
                ProgressView("Fotoğraf yükleniyor")
            }
            TextField("Fotoğraf açıklaması", text: $photo.caption, axis: .vertical)
            Button("Fotoğrafı kaldır", systemImage: "trash", role: .destructive, action: remove)
        }
        .padding(.vertical, 4)
        .task(id: photo.id) {
            do {
                image = UIImage(data: try await load())
                failed = image == nil
            } catch {
                failed = true
            }
        }
    }
}

private extension Binding where Value == LocalDate {
    var dateValue: Binding<Date> {
        Binding<Date>(get: { wrappedValue.date }, set: { wrappedValue = LocalDate($0) })
    }
}

private extension View {
    func discardChanges(isPresented: Binding<Bool>, confirm: @escaping () -> Void) -> some View {
        confirmationDialog(
            "Kaydedilmemiş değişiklikler silinsin mi?",
            isPresented: isPresented,
            titleVisibility: .visible
        ) {
            Button("Değişiklikleri sil", role: .destructive, action: confirm)
            Button("Düzenlemeye dön", role: .cancel) {}
        }
    }
}


// Configure the existing UIKit scroll view; this probe has zero size and never handles touch.
extension View {
    func useNativeInteractiveKeyboardPan() -> some View {
        background(alignment: .topLeading) {
            KeyboardScrollConfiguration()
                .frame(width: 0, height: 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

private struct KeyboardScrollConfiguration: UIViewRepresentable {
    func makeUIView(context: Context) -> KeyboardScrollProbe {
        KeyboardScrollProbe()
    }

    func updateUIView(_ view: KeyboardScrollProbe, context: Context) {
        view.applyConfiguration()
    }
}

private final class KeyboardScrollProbe: UIView {
    #if DEBUG
    private var keyboardTop: CGFloat?
    #endif

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        #if DEBUG
        // This publishes the real keyboard geometry only to simulator accessibility tests.
        NotificationCenter.default.addObserver(self, selector: #selector(recordKeyboardFrame(_:)),
            name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(recordKeyboardFrame(_:)),
            name: UIResponder.keyboardDidShowNotification, object: nil)
        #endif
    }

    required init?(coder: NSCoder) { return nil }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        applyConfiguration()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        applyConfiguration()
        DispatchQueue.main.async { [weak self] in self?.applyConfiguration() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyConfiguration()
    }

    func applyConfiguration() {
        // The nearest ancestor represents the Form, not the separate system keyboard.
        var ancestor = superview
        while let current = ancestor {
            if let scroll = current as? UIScrollView {
                if scroll.keyboardDismissMode != .interactive { scroll.keyboardDismissMode = .interactive }
                if !scroll.alwaysBounceVertical { scroll.alwaysBounceVertical = true }
                if !scroll.bounces { scroll.bounces = true }
                #if DEBUG
                if let keyboardTop {
                    scroll.accessibilityIdentifier = "native-form-keyboard-top:\(Int(keyboardTop.rounded()))"
                } else if scroll.accessibilityIdentifier == nil {
                    scroll.accessibilityIdentifier = "native-interactive-keyboard-form"
                }
                #endif
                return
            }
            ancestor = current.superview
        }
    }

    #if DEBUG
    @objc private func recordKeyboardFrame(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              frame.height > 100 else { return }
        keyboardTop = frame.minY
        applyConfiguration()
    }
    #endif
}
