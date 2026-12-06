#!/usr/bin/env bash
set -euo pipefail
family="${1:?phone or tablet}"
case "$family" in
  phone) pattern='^iPhone 17 Pro Max$'; width=1320; height=2868;;
  tablet) pattern='^iPad Pro.*13-inch'; width=2064; height=2752;;
  *) exit 2;;
esac
store="${RUNNER_TEMP:?}/staj-store-$family"
mkdir -p "$store"
device="$(xcrun simctl list -j devices available | jq -er --arg pattern "$pattern" '
  .devices["com.apple.CoreSimulator.SimRuntime.iOS-26-5"]
  | map(select(.isAvailable and (.name | test($pattern)))) | first | .udid')"
xcrun simctl boot "$device"
build="$RUNNER_TEMP/staj-capture"
xcodebuild build -project StajDefteri.xcodeproj -scheme StajDefteri -configuration Debug \
  -destination "platform=iOS Simulator,id=$device" -derivedDataPath "$build" CODE_SIGN_IDENTITY=-
xcrun simctl bootstatus "$device" -b
xcrun simctl ui "$device" appearance light
xcrun simctl status_bar "$device" override --time "9:41" --wifiMode active --wifiBars 3 --batteryState discharging --batteryLevel 100
app="$build/Build/Products/Debug-iphonesimulator/StajDefteri.app"
bundle_id="$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")"
xcrun simctl install "$device" "$app"
folder="$(xcrun simctl get_app_container "$device" "$bundle_id" data)/Library/Application Support/StajDefteri"
mkdir -p "$folder"
cat > "$folder/journal.json" <<'JSON'
{"version":1,"internships":[{"id":"09407D82-8C9B-47A2-B15C-31FEDB8B6DA1","studentName":"Deniz Kaya","school":"Örnek Teknik Üniversite","department":"Yazılım Teknolojileri","studentNumber":"20260001","workplace":"Mavi Lab","startDate":"2026-11-02","endDate":"2026-11-27","entries":[{"id":"C6F2B8BA-016B-4CE4-BE40-F83457849B76","date":"2026-11-02","work":"Staj alanını tanıdım ve test ortamını hazırladım.","method":"Örnek kayıtlarla yazılımın ana ekranlarını inceledim.","result":"Deneme kayıtlarını düzenleyip raporu kaydettim.","learning":"Deneme ortamı ile gerçek kayıtları ayrı tutmayı öğrendim.","photos":[]}]},{"id":"6605824F-8410-427F-8EC5-D85FAA688770","studentName":"Deniz Kaya","school":"Örnek Teknik Üniversite","department":"Yazılım Teknolojileri","studentNumber":"20260001","workplace":"Ada Teknik","startDate":"2026-07-06","endDate":"2026-07-31","entries":[]}]}
JSON
cat > "$RUNNER_TEMP/CaptureCheck.swift" <<'SWIFT'
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision

let input = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
let needle = CommandLine.arguments[3]
let width = Int(CommandLine.arguments[4])!
let height = Int(CommandLine.arguments[5])!
let request = VNRecognizeTextRequest()
request.recognitionLevel = .accurate
if let supported = try? request.supportedRecognitionLanguages(),
   supported.contains("tr-TR") { request.recognitionLanguages = ["tr-TR", "en-US"] }
try VNImageRequestHandler(url: input).perform([request])
let text = request.results?.compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ") ?? ""
let opts: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
guard text.range(of: needle, options: opts, locale: Locale(identifier: "tr_TR")) != nil else {
    print("Expected text:", needle, "read:", text)
    exit(1)
}
guard let src = CGImageSourceCreateWithURL(input as CFURL, nil),
      let img = CGImageSourceCreateImageAtIndex(src, 0, nil),
      img.width == width, img.height == height,
      let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(2) }
context.setFillColor(gray: 1, alpha: 1)
context.fill(CGRect(x: 0, y: 0, width: width, height: height))
context.draw(img, in: CGRect(x: 0, y: 0, width: width, height: height))
guard let flat = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil) else { exit(3) }
CGImageDestinationAddImage(destination, flat, nil)
guard CGImageDestinationFinalize(destination) else { exit(4) }
print("Verified \(needle): \(width)×\(height) opaque PNG.")
SWIFT
xcrun swiftc "$RUNNER_TEMP/CaptureCheck.swift" -o "$RUNNER_TEMP/capture-check"
capture() {
  local screen="$1" filename="$2" expected="$3" result pid
  result="$(SIMCTL_CHILD_STAJ_STORE_CAPTURE="$screen" xcrun simctl launch --terminate-running-process "$device" "$bundle_id" -AppleLanguages '(tr)' -AppleLocale tr_TR)"
  pid="${result##*: }"
  [[ "$pid" =~ ^[0-9]+$ ]]
  for attempt in 1 2 3 4 5 6 7 8; do
    sleep 4
    kill -0 "$pid"
    xcrun simctl io "$device" screenshot "$RUNNER_TEMP/store-raw.png"
    if "$RUNNER_TEMP/capture-check" "$RUNNER_TEMP/store-raw.png" "$store/$filename.png" "$expected" "$width" "$height"; then
      [[ "$(sips -g hasAlpha "$store/$filename.png" | awk '/hasAlpha:/ {print $2}')" == no ]]
      return
    fi
  done
  return 1
}
capture home 01-Stajlarim 'Ada Teknik'
capture detail 02-Gunlukler 'Word belgesi oluştur'
capture draft 03-Gunluk-Taslagi 'Günlük taslağı'
capture word 04-Word-Ciktisi 'Word belgesi hazır'
