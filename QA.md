# OrchardNeedle — completed QA report

## Verified configurations
Xcode 27.3 (27C47), SDK 27.3; iPhone 17e, iPhone SE (third-generation compact width) and iPhone 11 (XR-sized) simulators, all iOS 26.5. Deployment target 18.0. No iOS 18 runtime installed; actual iOS 18 execution is not verified. Debug simulator and Release simulator + unsigned generic iPhone Release builds succeeded on final source. Exact built Bundle ID com.pearcompass.orchardneedle, MinimumOSVersion 18.0, PrivacyInfo.xcprivacy present. No demo load strings or preview fixture string in Release binary. No external publication, sign-in or signing. Icon PNG has 1024×1024 resolution and no alpha, independently verified.

## Results
Developer first run: 5 units + 1 UI test passed, 0 failures, UI duration 92.782s. XCTest idle delay ~60s during typing, eventually succeeded. Independently not reproduced.
Independent QA on pre-keyboard-refinement source:
- QA-SE-chart: PASS, one UI test (~88s). Paint/erase/repaint/work toggle; coordinate alternative, palette, thread/row counts, relaunch, rename.
- QA-SE-notes: PASS (~62s). Note create/edit/delete/persist, project delete, retained badges and settings persistence.
- QA-11-release: PASS (~13.5s). Clean XR-size Release onboarding, no sample option, empty studio. Normal navigation/layout visually examined.
- SE accessibility-large Studio legible, with screenshots. Note editor nav Save accessible and functional even while keyboard visible; inline Done partly under keyboard initially (minor UX).
- No blocking defect.

Final refinements: shared scroll view now dismisses keyboard interactively, note editor's explicit 44pt Done control placed in stable labeled row above TextEditor. Debug-only isolated previews supplied for primary screens. Final exact-source developer UI explicitly asserted Done present, enabled and hittable, tapped it and saved; screenshot visually checked. 5 unit + 1 UI PASS, 0 failures (UI 37.166s; no idle delay or invalid-frame warning). Both final Release builds passed. No source changes afterwards.

## Acceptance matrix
| Requirement | Verification |
|---|---|
| AC01 Clean Release/no sample | Independent XR-size Release pass; final binary scan |
| AC02 Valid project, relaunch | Developer + independent UI pass |
| AC03 Invalid/blank name | Unit and developer UI pass |
| AC04 Rename/delete cascade | Developer unit and independent UI pass |
| AC05 Achievements | Unit persistence/progress/retention, independent UI pass |
| AC06 Grid, work, repaint/erase, thread/row counts | Unit + independent SE UI pass |
| AC07 Small screens and large text | SE screenshot/interaction, XR-size smoke, modern final keyboard screenshot. Full all-screen large-Dynamic-Type/VoiceOver matrix not executed. |
| AC08 Release no demo | Built binary scan, clean release smoke |
| AC09 Notes | Unit, independent full CRUD, final developer keyboard save |
| AC10 Settings | Independent toggles and relaunch persistence; physical haptics not verified |
| AC11 Storage errors | Source checked atomic save/transaction retention/read corruption guard, round-trip test; injected disk failure not executed |
| AC12 Target/ID/icon/privacy | Build artifacts/metadata verified |

Evidence under QA/evidence: initial/final developer logs and xcresults, final-attachments/ screenshots, independent/ three result bundles and logs, 28 independent PNGs, including compact editor, chart, Release, large text. Superseded note screenshot is explicitly initial, not final.

Known limitations: no actual iOS 18 runtime, no physical iPhone/haptics/VoiceOver session or exhaustive accessibility-size matrix, no synthetic disk error. Final keyboard refinement runtime rechecked on modern simulator; earlier independent compact QA on prior source observed nav Save functional. No hidden or remote features. Build/test caches are outside project and cleaned after artifacts archived.

Repository packaging: QA evidence (logs, screenshots and result bundles) is retained locally under `QA/` and intentionally excluded from public source control.

## iPhone-only destination compatibility — 2026-12-23
- Xcode build settings verified for the app target in Debug and Release: TARGETED_DEVICE_FAMILY = 1 (iPhone), SUPPORTED_PLATFORMS = iphoneos iphonesimulator, SUPPORTS_MACCATALYST = NO, SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO, SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD = NO. Original bundle ID and iOS 18.0 deployment target retained.
- Exact intended revision: simulator Release build **PASS**; unsigned generic iPhone Release build **PASS**; both generated Info.plist UIDeviceFamily = [1]. No native iPad destination is declared. Xcode can list iPad as an executable compatibility destination even for an iPhone-only app.
- Independent compatibility check, iPad Air 11-inch (M4), iOS 26.5 simulator: exact unmodified Release app installed, launched and relaunched alive; core interaction flow **PASS** (28.461s): project creation, chart coloring and stitched progress 1/2, relaunched progress. No crash observed in these paths.
- This is simulator compatibility smoke/interaction testing, not native iPad layout validation, exhaustive crash assurance, physical iPad testing, an iOS 18 runtime run (not installed), or App Store review. Temporary build and test outputs are not added to source control.

## Display name and privacy-policy reader — 2026-12-23
- Debug/Release app display name set to Orchard Needle; internal project, scheme, product file, repository and bundle identifier retained. Actual simulator and unsigned generic iPhone Release builds **PASS**; Info.plist display name, original bundle identifier, MinimumOSVersion 18.0 and UIDeviceFamily [1] verified in both built apps.
- [Separate public static privacy policy](https://youngkkid.github.io/ios-app-privacy-policies/orchard-needle/) direct HTTP 200 confirmed by coordinator. Bundled policy HTML byte-identical to prepared page in both Release products. Dedicated nonpersistent WKWebView disables JavaScript, restricts main navigation to the exact HTTPS policy, and opens only allow-listed policy links when explicitly tapped. Online failure/non-2xx, offline fallback, retry and content-process termination handling implemented. No tracking, extra permissions or backend.
- Independent QA of exact simulator Release app on iPad Air 11-inch (M4), iOS 26.5: Settings → Privacy Policy, automatic bundled fallback, explicit offline reader, close and relaunch all **PASS**. The simulator used the fallback; a successful in-app online response, external-link default-browser handoff, and forced web-content termination were not independently exercised. Public host response was verified separately. Actual iOS 18 runtime and physical-device signing remain untested. No App Store action; no new heavy evidence in public source control.

## Visual refresh — 2026-12-24
- Release test build succeeded on Xcode 27.3. Tested on a separate iPhone SE (3rd generation) simulator running iOS 27.3: 5 unit tests and 1 UI journey passed, with no failures.
- Actual onboarding, chart and note-with-keyboard screenshots inspected. White button text on accessible orange, readable chart outlines, intact original user-selectable thread colors, visible Done typing button.
- Selected AppIcon is 1024×1024, opaque RGB. Display name, bundle ID, signing, privacy policy and app behavior unchanged. No physical-device/iOS 18 runtime validation in this refresh.
