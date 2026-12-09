#!/usr/bin/env bash
set -euo pipefail
[[ "${CI:-}" == true ]] || { echo "Use only the disposable CI simulator."; exit 2; }
device="$1"
bundle_id="$2"
build="$3"
data="$(xcrun simctl get_app_container "$device" "$bundle_id" data)"
journal="$data/Library/Application Support/StajDefteri"
mkdir -p "$journal/photos"

export STAJ_UI_JOURNAL="$journal"
python3 - <<'PY'
import base64, json, os
from pathlib import Path

root = Path(os.environ["STAJ_UI_JOURNAL"])
photo = base64.b64decode("/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDABwTFRgVERwYFhgfHRwhKUUtKSYmKVQ8QDJFZFhpZ2JYYF9ufJ6GbnWWd19giruLlqOpsbOxa4TC0MGszp6usar/2wBDAR0fHykkKVEtLVGqcmByqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqr/wAARCAAgADADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDoKKKKYgorN1f/AJY/j/SjSP8Alt+H9arl0uTza2H/ANo/9Mv/AB7/AOtV+sKt2kxQbe4VSq7RQnYtozdX/wCWP4/0o0j/AJbfh/WtKinzaWJ5dbmFW7RRSCMbH//Z")
days = []
for ix, date in enumerate(("2026-11-02", "2026-11-03"), start=1):
    photo_id = f"09407D82-8C9B-47A2-B15C-31FEDB8B6DA{ix}"
    (root / "photos" / f"{photo_id}.jpg").write_bytes(photo)
    days.append({
        "id": f"C6F2B8BA-016B-4CE4-BE40-F83457849B7{ix}",
        "date": date, "work": f"UI_DAILY_SAMPLE_{ix}", "method": "Sample method",
        "result": "Sample result", "learning": "Sample learning",
        "photos": [{"id": photo_id, "caption": f"UI_PHOTO_CAPTION_{ix}"}]
    })
(root / "journal.json").write_text(json.dumps({"version": 1, "internships": [{
    "id": "09407D82-8C9B-47A2-B15C-31FEDB8B6FFF", "studentName": "Deniz Kaya",
    "school": "Sample School", "department": "Sample Department", "studentNumber": "UI ID 120",
    "workplace": "Mavi Lab", "startDate": "2026-11-02", "endDate": "2026-11-27", "entries": days
}]}))
PY

xcodebuild test \
  -project StajDefteri.xcodeproj -scheme StajDefteri \
  -configuration Debug -destination "platform=iOS Simulator,id=$device" \
  -parallel-testing-enabled NO -derivedDataPath "$build" \
  -only-testing:StajDefteriUITests/FirstReleaseUITests/testWordExportsThroughBothChoices CODE_SIGN_IDENTITY=-

export STAJ_UI_EXPORT_ROOT="$data/tmp/StajDefteriExports"
python3 - <<'PY'
from pathlib import Path
import os, zipfile, xml.etree.ElementTree as ET

root = Path(os.environ["STAJ_UI_EXPORT_ROOT"])
expected = [
    ("Staj Defteri - 2026-11-03.docx", 1, False),
    ("Staj Defteri.docx", 2, True),
]
for filename, count, all_days in expected:
    files = list(root.glob(f"*/{filename}"))
    assert len(files) == 1, (filename, files)
    with zipfile.ZipFile(files[0]) as zipf:
        assert zipf.testzip() is None
        xml = ET.fromstring(zipf.read("word/document.xml"))
        xml_text = " ".join(xml.itertext())
        assert "UI_DAILY_SAMPLE_2" in xml_text, filename
        assert "UI_PHOTO_CAPTION_2" in xml_text, filename
        assert ("UI_DAILY_SAMPLE_1" in xml_text) == all_days, filename
        assert ("UI_PHOTO_CAPTION_1" in xml_text) == all_days, filename
        assert ("UI ID 120" in xml_text) == all_days, filename
        assert sum(x.startswith("word/media/") for x in zipf.namelist()) == count, filename
        page_breaks = [node for node in xml.iter() if node.tag.endswith("}pageBreakBefore")]
        assert len(page_breaks) == (count if all_days else 0), filename
    print(f"Verified {filename}: {count} image(s), correct journal days and captions.")
PY

xcodebuild test \
  -project StajDefteri.xcodeproj -scheme StajDefteri \
  -configuration Debug -destination "platform=iOS Simulator,id=$device" \
  -parallel-testing-enabled NO -derivedDataPath "$build" \
  -only-testing:StajDefteriUITests/FirstReleaseUITests/testDragToDismissPreservesShortAndLongEdits CODE_SIGN_IDENTITY=-
