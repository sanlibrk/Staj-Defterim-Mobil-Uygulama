#!/usr/bin/env bash
# Signs, validates, and uploads an IPA to App Store Connect; never submits to review.
set -euo pipefail
umask 077
bundle_id=com.sanlibrk.stajdefteri
fail() { printf '%s\n' "$*" >&2; exit 1; }
for key in BUILD_NUMBER APPLE_TEAM_ID ASC_ISSUER_ID ASC_KEY_ID ASC_API_KEY_P8_BASE64 IOS_DISTRIBUTION_P12_BASE64 IOS_DISTRIBUTION_P12_PASSWORD IOS_APPSTORE_PROFILE_BASE64 STAJ_PRIVACY_POLICY_URL STAJ_SUPPORT_URL; do
  [[ -n "${!key:-}" ]] || fail "Missing required environment setting: $key"
done
[[ "${BUILD_NUMBER}" =~ ^[1-9][0-9]{0,7}$ ]] || fail 'BUILD_NUMBER must be 1–8 digits, starting at 1.'
[[ "${APPLE_TEAM_ID}" =~ ^[A-Z0-9]{10}$ && "${ASC_KEY_ID}" =~ ^[A-Z0-9]{10}$ ]] || fail 'Apple Team ID or API Key ID is invalid.'
[[ "${ASC_ISSUER_ID}" =~ ^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$ ]] || fail 'App Store Connect Issuer ID is invalid.'
python3 - <<'PY'
import os, urllib.parse
for name in ("STAJ_PRIVACY_POLICY_URL", "STAJ_SUPPORT_URL"):
    raw = os.environ[name]
    u = urllib.parse.urlsplit(raw)
    assert u.scheme == "https" and u.hostname and not u.username and not u.password and not any(c.isspace() for c in raw), f"{name} must be a public HTTPS URL"
PY
if [[ "${PREFLIGHT_ONLY:-0}" == 1 ]]; then
  echo 'Input shape passed. No signing or network upload attempted.'
  exit 0
fi
[[ "$(uname -s)" == Darwin ]] || fail 'A macOS runner with Xcode is required.'
for url in "$STAJ_PRIVACY_POLICY_URL" "$STAJ_SUPPORT_URL"; do
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --max-time 30 --output /dev/null "$url"
done
temp="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/staj-signing.XXXXXXXX")"
keychain="$temp/distribution.keychain-db"
legacy=""
modern=""
cleanup() {
  [[ -z "$legacy" ]] || rm -f -- "$legacy"
  [[ -z "$modern" ]] || rm -f -- "$modern"
  security delete-keychain "$keychain" >/dev/null 2>&1 || true
  rm -rf -- "$temp"
}
trap cleanup EXIT
mkdir -p "$temp/private_keys"
decode() { printf '%s' "$1" | /usr/bin/base64 -D > "$2"; }
decode "$IOS_DISTRIBUTION_P12_BASE64" "$temp/distribution.p12"
decode "$IOS_APPSTORE_PROFILE_BASE64" "$temp/profile.mobileprovision"
decode "$ASC_API_KEY_P8_BASE64" "$temp/private_keys/AuthKey_$ASC_KEY_ID.p8"
openssl pkey -in "$temp/private_keys/AuthKey_$ASC_KEY_ID.p8" -noout >/dev/null 2>&1 || fail 'Invalid App Store Connect API key file.'
security cms -D -i "$temp/profile.mobileprovision" > "$temp/profile.plist"
profile_uuid="$(
  python3 - "$temp/profile.plist" "$bundle_id" <<'PY'
import datetime, os, plistlib, re, sys
with open(sys.argv[1], "rb") as source:
    p = plistlib.load(source)
team, bundle = os.environ["APPLE_TEAM_ID"], sys.argv[2]
assert p["TeamIdentifier"] == [team], "Provisioning profile has the wrong team"
assert p["Entitlements"]["application-identifier"] == f"{team}.{bundle}", "Profile must have the explicit Staj Defteri bundle ID"
assert p["Entitlements"]["get-task-allow"] is False and "ProvisionedDevices" not in p and not p.get("ProvisionsAllDevices"), "An App Store distribution profile is required"
assert p["ExpirationDate"] > datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None), "Provisioning profile expired"
assert re.fullmatch(r"[-0-9A-Fa-f]{36}", p["UUID"]), "Invalid provisioning profile identifier"
print(p["UUID"])
PY
)"
profile_name="$(/usr/libexec/PlistBuddy -c 'Print Name' "$temp/profile.plist")"
[[ -n "$profile_name" ]] || fail 'The distribution provisioning profile is unnamed.'
keychain_password="$(openssl rand -hex 32)"
security create-keychain -p "$keychain_password" "$keychain"
security set-keychain-settings -lut 7200 "$keychain"
security unlock-keychain -p "$keychain_password" "$keychain"
security import "$temp/distribution.p12" -P "$IOS_DISTRIBUTION_P12_PASSWORD" -k "$keychain" -T /usr/bin/codesign -T /usr/bin/security >/dev/null
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$keychain_password" "$keychain" >/dev/null
identity="$(security find-identity -v -p codesigning "$keychain" | awk '/Apple Distribution:/{print $2}')"
[[ "$identity" =~ ^[0-9A-F]{40}$ ]] || fail 'The signing keychain needs exactly one usable Apple Distribution certificate.'
python3 - "$temp/profile.plist" "$identity" <<'PY'
import hashlib, plistlib, sys
with open(sys.argv[1], "rb") as source:
    p = plistlib.load(source)
assert sys.argv[2] in [hashlib.sha1(cert).hexdigest().upper() for cert in p["DeveloperCertificates"]], "Distribution certificate is not in the provisioning profile"
PY
security list-keychains -d user -s "$keychain"
legacy="$HOME/Library/MobileDevice/Provisioning Profiles/$profile_uuid.mobileprovision"
modern="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles/$profile_uuid.mobileprovision"
mkdir -p "$(dirname "$legacy")" "$(dirname "$modern")"
cp "$temp/profile.mobileprovision" "$legacy"
cp "$temp/profile.mobileprovision" "$modern"
archive="$temp/StajDefteri.xcarchive"
xcodebuild archive -project StajDefteri.xcodeproj -scheme StajDefteri -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$archive" -derivedDataPath "$temp/Derived" \
  CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM="$APPLE_TEAM_ID" CODE_SIGN_IDENTITY="$identity" \
  PROVISIONING_PROFILE="$profile_uuid" PROVISIONING_PROFILE_SPECIFIER="$profile_name" CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  STAJ_PRIVACY_POLICY_URL="$STAJ_PRIVACY_POLICY_URL" STAJ_SUPPORT_URL="$STAJ_SUPPORT_URL"
app="$archive/Products/Applications/StajDefteri.app"
plutil -lint "$app/Info.plist" "$app/PrivacyInfo.xcprivacy"
codesign --verify --deep --strict "$app"
for pair in "CFBundleIdentifier=$bundle_id" "CFBundleVersion=$BUILD_NUMBER" "StajPrivacyPolicyURL=$STAJ_PRIVACY_POLICY_URL" "StajSupportURL=$STAJ_SUPPORT_URL"; do
  key="${pair%%=*}"; expected="${pair#*=}"
  [[ "$(/usr/libexec/PlistBuddy -c "Print $key" "$app/Info.plist")" == "$expected" ]] || fail "Archived $key is incorrect."
done
python3 - "$temp/ExportOptions.plist" "$bundle_id" "$profile_uuid" "$identity" <<'PY'
import os, plistlib, sys
path, bundle, profile, certificate = sys.argv[1:]
with open(path, "wb") as f:
    plistlib.dump({
        "method": "app-store-connect", "destination": "export", "signingStyle": "manual",
        "signingCertificate": certificate, "teamID": os.environ["APPLE_TEAM_ID"],
        "provisioningProfiles": {bundle: profile}, "manageAppVersionAndBuildNumber": False,
        "uploadSymbols": True,
    }, f)
PY
xcodebuild -exportArchive -archivePath "$archive" -exportPath "$temp/export" -exportOptionsPlist "$temp/ExportOptions.plist"
ipa="$temp/export/StajDefteri.ipa"
[[ -s "$ipa" ]] || fail 'A signed StajDefteri.ipa was not exported.'
cd "$temp" # altool can discover the API key in ./private_keys.
auth=(--apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID")
help="$(xcrun altool --help 2>&1 || true)"
if [[ "$help" == *--p8-file-path* ]]; then
  auth+=(--p8-file-path "$temp/private_keys/AuthKey_$ASC_KEY_ID.p8")
fi
xcrun altool --validate-app --file "$ipa" --type ios "${auth[@]}"
xcrun altool --upload-app --file "$ipa" --type ios "${auth[@]}"
echo "App Store Connect upload accepted for $bundle_id build $BUILD_NUMBER; check processing in App Store Connect. No review or release request was made."
