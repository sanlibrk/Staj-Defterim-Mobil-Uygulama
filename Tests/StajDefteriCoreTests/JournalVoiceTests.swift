import Foundation
import XCTest
@testable import StajDefteriCore

final class JournalVoiceTests: XCTestCase {
    private let date = LocalDate(year: 2026, month: 12, day: 6)!

    func testOldEntryDecodesWithoutAudioAndUnchangedEntryDoesNotAddKey() throws {
        let entry = JournalEntry(date: date, work: "Önceki kayıt.")
        let bytes = try JSONEncoder().encode(entry)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
        XCTAssertNil(json["audioNotes"])
        XCTAssertEqual(try JSONDecoder().decode(JournalEntry.self, from: bytes), entry)
        XCTAssertTrue(entry.audioNotes.isEmpty)
    }

    func testExplicitDraftPreservesFieldsAndCaptionsAndDoesNotInventFacts() throws {
        let audio = JournalAudioNote(transcript: "iş emri kontrolü\nbarkod testi")
        let photo = JournalPhoto(caption: "Fotoğraf açıklaması")
        let original = JournalEntry(date: date, work: "Barkod testi.", result: "Önceki sonuç.", photos: [photo], audioNotes: [audio])
        var notes = JournalDraftNotes()
        notes.method = "örnek veriyle"
        let draft = JournalDraft(entry: original, notes: notes)
        XCTAssertEqual(draft.work, "Barkod testi.\nİş emri kontrolü.")
        XCTAssertEqual(draft.method, "Örnek veriyle.")
        XCTAssertEqual(draft.result, "Önceki sonuç.")
        XCTAssertEqual(draft.learning, "")
        XCTAssertFalse(draft.work.contains(photo.caption))
        var edited = original
        draft.apply(to: &edited)
        XCTAssertEqual(edited.photos, original.photos)
        XCTAssertEqual(edited.audioNotes, original.audioNotes)
        XCTAssertEqual(edited.work, draft.work)
        XCTAssertEqual(original.work, "Barkod testi.")
        XCTAssertEqual(JournalDraft(entry: edited, notes: notes).work, edited.work)
    }

    func testAudioRoundTripAtomicityAndCleanup() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = JournalStore(directory: directory)
        let internship = Internship(workplace: "Sentetik")
        _ = try await store.saveInternship(internship)
        let note = JournalAudioNote(transcript: "Örnek not")
        var entry = JournalEntry(date: date, audioNotes: [note])
        do {
            _ = try await store.saveEntry(entry, internshipID: internship.id)
            XCTFail("Missing media must not be accepted.")
        } catch {
            XCTAssertEqual(error as? JournalStoreError, .invalidAudio)
        }
        // Storage intentionally treats M4A bytes as opaque; the app recorder checks format and duration.
        let sample = Data([12, 34, 56])
        _ = try await store.saveEntry(entry, internshipID: internship.id, newAudio: [note.id: sample])
        let reopened = JournalStore(directory: directory)
        let reloaded = try await reopened.load()
        XCTAssertEqual(reloaded.first?.entries.first?.audioNotes, [note])
        let url = try await reopened.audioFileURL(id: note.id)
        XCTAssertEqual(try Data(contentsOf: url), sample)
        entry.audioNotes[0].transcript = "Düzenlendi"
        _ = try await reopened.saveEntry(entry, internshipID: internship.id)
        let snapshot = try await reopened.exportSnapshot(internshipID: internship.id)
        XCTAssertEqual(snapshot.internship.entries.first?.audioNotes.first?.transcript, "Düzenlendi")
        _ = try await reopened.deleteEntry(id: entry.id, internshipID: internship.id)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }
}
