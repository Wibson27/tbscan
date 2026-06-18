# TBScan

**AI-powered chest X-ray screening for community health workers.**

An iOS app that lets a kader kesehatan (community health worker) at a rural puskesmas photograph a chest X-ray with their phone and get an instant, on-device triage recommendation — refer immediately, follow-up, or routine — so a patient never has to wait weeks for a city-hospital radiologist to read their film.

<p align="left">
  <img alt="iOS" src="https://img.shields.io/badge/iOS-16.4%2B-blue.svg" />
  <img alt="Swift" src="https://img.shields.io/badge/Swift-5.9-orange.svg" />
  <img alt="Xcode" src="https://img.shields.io/badge/Xcode-14.3.1-1575F9.svg" />
  <img alt="Architecture" src="https://img.shields.io/badge/architecture-MVVM-purple.svg" />
  <img alt="Persistence" src="https://img.shields.io/badge/persistence-Core%20Data-lightgrey.svg" />
  <img alt="ML" src="https://img.shields.io/badge/ML-CoreML%20%2B%20Vision-success.svg" />
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green.svg" />
</p>

> **Screening tool, not a diagnosis.** TBScan is intended to assist trained community health workers in triaging patients for referral. Every result must be confirmed by a qualified healthcare professional using appropriate confirmatory testing. See the [Medical Disclaimer](#medical-disclaimer) for details.

---

## Table of Contents

- [Why This Exists](#why-this-exists)
- [Screenshots](#screenshots)
- [Features](#features)
- [App Flow](#app-flow)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [The Machine-Learning Model](#the-machine-learning-model)
- [Privacy & Security](#privacy--security)
- [Project Structure](#project-structure)
- [Build & Run](#build--run)
- [Replacing the Model](#replacing-the-model)
- [Known Limitations](#known-limitations)
- [Roadmap](#roadmap)
- [Medical Disclaimer](#medical-disclaimer)
- [Citations](#citations)
- [Acknowledgements](#acknowledgements)
- [License](#license)

---

## Why This Exists

Indonesia has the **second-highest tuberculosis burden in the world**: over 1 million cases per year, with more than **140,000 undiagnosed** every year. The bottleneck isn't taking chest X-rays — rural puskesmas often have an X-ray machine — it's having a trained radiologist to *read* the films. X-rays get couriered to a city hospital, results come back in days or weeks, and during that wait the patient leaves and continues spreading TB.

In 2021 the WHO recommended AI-based computer-aided detection (CAD) as a replacement for human readers in TB X-ray screening. As of 2025, eight CAD products are WHO-recommended.

TBScan puts a CAD-style preliminary screen in the hands of the community health worker — photograph the film, get a risk band in two seconds, generate a referral document, share via WhatsApp.

**Mission statement, baked into the product:** never output a diagnosis. Output an *action*.

---

## Screenshots

Drop your captures into `docs/screenshots/` to render them inline:

| Onboarding | Home | Patient Info |
|---|---|---|
| ![](docs/screenshots/01-onboarding.png) | ![](docs/screenshots/02-home.png) | ![](docs/screenshots/03-patient.png) |

| Capture | Processing | Result |
|---|---|---|
| ![](docs/screenshots/04-capture.png) | ![](docs/screenshots/05-processing.png) | ![](docs/screenshots/06-result.png) |

| Referral Report | History | Lock Screen |
|---|---|---|
| ![](docs/screenshots/07-referral.png) | ![](docs/screenshots/08-history.png) | ![](docs/screenshots/09-lock.png) |

---

## Features

### Triage, not diagnosis
- 3-class classifier (Normal / Pneumonia / Tuberculosis) running entirely on-device via CoreML + Vision
- App-side risk-band logic converts probabilities into actions: **Low Risk**, **Follow-Up Recommended**, **Refer Immediately**, **Inconclusive**
- TB confidence threshold tuned lower than the other classes (0.40 instead of 0.50) because for a screening tool, a missed TB referral is worse than a false alarm

### Workflow built for the actual user
- One-tap "New Screening" from the home dashboard
- Patient info + symptom checklist captured *before* image — a scan without context is useless for referral
- Two input methods: a custom AVFoundation camera with an alignment overlay, or the system PhotosPicker
- Patient-summary card shown in the image preview so the worker can confirm they're scanning the right patient

### Referral document, generated on the spot
- A polished one-page referral report is rendered via `ImageRenderer` and shared through the system share sheet (WhatsApp, AirDrop, email, anything)
- Includes patient details, symptoms, confidence breakdown, recommended action, and the AI disclaimer
- Auto-populated with the facility name, district, and worker name set during onboarding

### History, filter, export
- Every screening saved locally with Core Data
- Filter by risk band, search by patient name/ID
- Swipe to delete with confirmation
- CSV export of all screenings for reporting back to the district TB program

### App-lock with PIN + biometrics
- 4-digit PIN, stored as a SHA-256 hash in the iOS Keychain (never in plain text, never in UserDefaults)
- Optional Face ID / Touch ID, auto-attempted on lock screen entry
- App auto-locks on background — a misplaced phone doesn't expose patient data
- Change-PIN flow in Settings (current → new → confirm)

### Education
- Five workflow-oriented topics: when to screen, how to capture a good photo, understanding results, what to do after a high-risk result, TB in Indonesia
- Focused on what the worker actually needs to do their job — not a medical textbook

### Privacy you can verify
- Zero network calls. No analytics, no tracking, no telemetry, no remote feature flags
- Every byte of patient data stays on the device — no servers exist to leak from
- App can run with airplane mode on, indefinitely

### Polish
- Forced light color scheme for consistent rendering across user devices and ambient lighting conditions
- Haptic feedback on result delivery (success / warning / error patterns by risk band)
- Selection haptics on PIN keypad
- Explicit disclaimer acknowledgement during onboarding before the app is usable

---

## App Flow

```
First Launch
   │
   ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│  Welcome     │───▶│  Facility    │───▶│ Quick guide  │───▶│  Set PIN     │
│              │    │  setup       │    │ + disclaimer │    │ + biometric  │
└──────────────┘    └──────────────┘    │ acknowledge  │    └──────┬───────┘
                                        └──────────────┘           │
                                                                   ▼
                                                          ┌──────────────────┐
                                                          │   MainTabView    │
                                                          │ Home History     │
                                                          │ Learn Settings   │
                                                          └────────┬─────────┘
                                                                   │
                                                          (tap "New Screening")
                                                                   │
                                                                   ▼
       ┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
       │ Patient info │───▶│  Capture     │───▶│  Processing  │───▶│ Triage       │
       │ + symptoms   │    │ camera / lib │    │  ~1.5s       │    │ result       │
       └──────────────┘    └──────────────┘    └──────────────┘    └──────┬───────┘
                                                                          │
                                                          ┌───────────────┼──────────────┐
                                                          ▼               ▼              ▼
                                                       Save (CD)   Share Referral   New Screening

Subsequent launches:    LockView ──(PIN or biometric)──▶ MainTabView
Background → foreground: auto re-lock
```

---

## Architecture

**MVVM + Core Data + protocol-based ML.**

```
┌──────────────────────────────────────────────────────────────────────────┐
│                                  Views                                    │
│   OnboardingView · LockView · MainTabView · HomeView · HistoryView ·     │
│   PatientInfoView · ImageCaptureView · ProcessingView · TriageResultView │
│   EducationView · SettingsView · ReferralReportView                      │
└──────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼  (StateObject / EnvironmentObject)
┌──────────────────────────────────────────────────────────────────────────┐
│                               ViewModels                                  │
│   ScreeningViewModel  (patient draft → classify → save)                  │
└──────────────────────────────────────────────────────────────────────────┘
                                    │
              ┌─────────────────────┼─────────────────────┐
              ▼                     ▼                     ▼
┌──────────────────────┐  ┌──────────────────┐  ┌──────────────────────┐
│      Services         │  │     Models        │  │    Persistence       │
│  ChestXRayClassifier  │  │ ScreeningRecord   │  │ PersistenceController│
│   ├ Placeholder       │  │ ClassificationRes │  │  (programmatic       │
│   └ RealChestXRay     │  │ RiskLevel         │  │   NSManagedObject-   │
│  ReferralReportGen    │  │ ResultDisplayData │  │   Model)             │
│  AuthService          │  └──────────────────┘  └──────────────────────┘
│  Keychain             │
└──────────────────────┘
```

### Design principles

1. **The classifier returns probabilities only — the app decides the triage.** Risk-band logic lives in `RiskLevel.from(_:)` (a pure function on the result struct), not in the ML model. This is testable, swappable, and means we can tune the TB threshold without retraining.

2. **Protocol-oriented ML.** `ChestXRayClassifier` is a protocol with two implementations: `PlaceholderClassifier` (development) and `RealChestXRayClassifier` (production). Swapping is a one-line change in `ScreeningViewModel`. The placeholder lets the entire app run end-to-end without the trained model.

3. **Programmatic Core Data model.** No `.xcdatamodeld` file — the `NSManagedObjectModel` is built in code in `PersistenceController.makeModel()`. Easier to read, easier to diff, no Xcode-side mystery files.

4. **PIN never leaves device, never in plain text.** SHA-256 hash stored in Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

---

## Tech Stack

| Layer | Choice | Why |
|---|---|---|
| Language | Swift 5.9 | First-party language for iOS |
| UI | SwiftUI | Declarative, fits MVVM, fewer bugs than UIKit for this app |
| Architecture | MVVM | Course requirement + good fit for SwiftUI |
| Persistence | Core Data (programmatic model) | iOS 17's SwiftData isn't available on the build toolchain (Xcode 14.3.1) |
| ML | CoreML + Vision | On-device, no cloud, zero-latency |
| Model authoring | Create ML (Image Classifier, Image Feature Print V2) | Small (~17 MB), fast inference, integrates natively |
| Image input | PhotosPicker (library) + AVFoundation (camera) | System UI for library; custom camera with overlay guide for capture |
| Charts | Swift Charts | iOS 16+ native, no third-party dependency |
| Report rendering | `ImageRenderer` | Turns a SwiftUI view into a shareable UIImage |
| Auth | LocalAuthentication + CryptoKit + Security | Native, no SDK |
| Min deployment | iOS 16.4 | Determined by available Xcode toolchain — see [Build & Run](#build--run) |
| Device | iPhone | iPad layout not in scope |

**Zero third-party dependencies.** No Cocoapods, no SPM packages, no Carthage. Everything ships in the SDK.

---

## The Machine-Learning Model

### Task

3-class image classification of chest X-rays:

```
Normal · Pneumonia · Tuberculosis
```

### Dataset

Trained on a public Kaggle 3-class chest X-ray dataset, pre-split into train/val/test:

```
train         val         test
Normal        7 263       900         925
Pneumonia     4 674       570         580
Tuberculosis  8 513     1 064       1 064
Total        20 450     2 534       2 569
```

Two adjacent datasets — the **COVID-19 Radiography Database** and the **TB Chest Radiography Database** — were evaluated as supplemental sources but **excluded** to avoid source bias: their images come from different sensors, preprocessing pipelines, and label provenance, which risks the model learning *which dataset* an image came from rather than *what's in it*.

> **Citation:** see [Citations](#citations).

### Training

| Setting | Value | Rationale |
|---|---|---|
| Tool | Create ML, Image Classification template | Native, exports `.mlmodel` directly |
| Feature extractor | Image Feature Print V2 | ~17 MB on-device extractor; small and fast on iPhone |
| Iterations | 50 | Sweet spot before validation accuracy plateaus on a dataset this size |
| Augmentations | None (Fast tier) | First-pass model; dataset is large enough that augmentations are diminishing returns. See `docs/training-notes.md` for the alternative "Balanced" tier (Expose + Blur) |
| Horizontal flip | Never enabled | The heart sits on the left in a correctly-oriented PA X-ray. Mirroring teaches the model symmetry that isn't real |
| Training time | ~2 hours on M-series Mac | Front-loaded by feature extraction; iterations themselves take seconds |

### Evaluation (fill in after training)

| Metric | Value |
|---|---|
| Test accuracy | TODO |
| Top confusion | TODO |
| Lowest precision class | TODO |
| Lowest recall class | TODO |
| **TB recall (sensitivity)** | TODO ◀ the metric that matters most |
| TB precision | TODO |

> For a TB screening tool, **TB recall (sensitivity) is the metric to optimize for**. A missed TB referral is much worse than a false alarm: the patient walks out, continues spreading, and won't come back. False alarms cost a sputum test.

### Risk-band logic

The classifier returns confidences. The *app* turns those into a triage action via `RiskLevel.from(_:)`:

```swift
if topConfidence < 0.50               → Inconclusive
else switch topLabel {
  case "Normal":       conf > 0.70    → Low Risk           else Inconclusive
  case "Pneumonia":                   → Follow-Up Recommended
  case "Tuberculosis": conf > 0.40    → Refer Immediately   else Inconclusive
}
```

The TB threshold is intentionally lower than Normal's. Tunable in one place without retraining.

---

## Privacy & Security

### Threat model

A community health worker uses a shared phone in a puskesmas. Patient data — names, ages, symptoms, photographed X-rays — must not leak if:

- The phone is lost or stolen
- A different worker picks up the phone
- The phone is sent in for repair
- The device is observed in public

### What we do

| Threat | Mitigation |
|---|---|
| Network exfiltration | **No network code path exists.** The app builds with no networking entitlements and makes zero requests. Verifiable by running with airplane mode on. |
| Casual unattended access | App locks on background. PIN + optional Face ID/Touch ID required to unlock |
| Lost / stolen device | Patient records encrypted at rest by iOS Data Protection. PIN hash stored in Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` (never extractable from a locked device) |
| Plain-text credential theft | PIN is hashed with SHA-256 before storage. The raw PIN is never persisted |
| Shoulder-surfing | 4-digit PIN entered on an in-app keypad (system keyboard not used) |
| Forgotten PIN | "Clear All History" in Settings wipes everything and resets state. By design, there is no recovery — the only way to retain data with a forgotten PIN would be a backdoor |

### What we don't do (and why)

- **No cloud sync.** This is a privacy feature, not a missing one. Adding it would create a server that becomes a leak target.
- **No analytics.** No first-party events, no third-party SDKs. The app cannot phone home because there is no home to phone.
- **No remote config.** Behaviour is determined entirely by the binary on the device.

---

## Project Structure

```
tbscan/
├── tbscanApp.swift                  // @main + RootView gating
├── Models/
│   ├── ClassificationResult.swift   // Result struct + RiskLevel enum (the triage logic)
│   ├── ScreeningRecord.swift        // NSManagedObject subclass
│   └── ResultDisplayData.swift      // Normalized view data (vm or saved record)
├── Persistence/
│   └── PersistenceController.swift  // Programmatic NSManagedObjectModel
├── Services/
│   ├── ChestXRayClassifier.swift    // Protocol
│   ├── PlaceholderClassifier.swift  // Mock classifier (development)
│   ├── RealChestXRayClassifier.swift// CoreML + Vision
│   ├── ChestXRayModel.mlmodel       // Trained model (drop your .mlmodel here)
│   ├── ReferralReportGenerator.swift// SwiftUI view -> UIImage
│   ├── AuthService.swift            // Lock state, PIN hash, biometric
│   └── Keychain.swift               // Generic password wrapper
├── ViewModels/
│   └── ScreeningViewModel.swift     // Patient draft → classify → save
├── Views/
│   ├── MainTabView.swift            // Home / History / Learn / Settings
│   ├── LockView.swift               // PIN + biometric unlock
│   ├── Onboarding/
│   │   └── OnboardingView.swift     // 4-step flow
│   ├── Home/
│   │   └── HomeView.swift           // Dashboard + "New Screening"
│   ├── Screening/
│   │   ├── ScreeningFlowView.swift  // NavigationStack coordinator
│   │   ├── PatientInfoView.swift
│   │   ├── ImageCaptureView.swift   // Camera + library + preview
│   │   └── ProcessingView.swift     // Pulsing lungs animation
│   ├── Results/
│   │   ├── TriageResultView.swift   // .new vs .review modes
│   │   ├── ConfidenceChartView.swift// Swift Charts bar chart
│   │   └── ReferralReportView.swift // The shareable doc
│   ├── History/
│   │   └── HistoryView.swift        // Filter + search + delete
│   ├── Education/
│   │   └── EducationView.swift      // Topics + detail
│   └── Settings/
│       └── SettingsView.swift       // Profile + Security + About
├── Components/
│   ├── RiskBadge.swift              // Color-coded risk pill
│   ├── DisclaimerBanner.swift       // Reused medical disclaimer
│   ├── PINKeypadView.swift          // Custom numeric keypad
│   └── SharedComponents.swift       // Card modifier, buttons, chips
└── Utils/
    ├── Constants.swift              // Design system: colors, layout, strings
    ├── CameraView.swift             // AVFoundation controller + UIViewRep
    ├── ActivityView.swift           // UIActivityViewController wrapper
    └── ImageProcessor.swift         // Resize + JPEG compress
```

**~3,000 lines of Swift across ~30 files**, zero third-party dependencies.

---

## Build & Run

### Requirements

- macOS 13 Ventura or later
- Xcode 14.3.1 or later (the code targets iOS 16.4, but newer Xcode versions build it fine — they just include newer SDKs)
- iOS 16.4+ simulator or device

> **Note on Xcode version.** This project was built with Xcode 14.3.1, which predates SwiftData/iOS 17. Persistence uses **Core Data with a programmatic model** rather than SwiftData. If you're on Xcode 15+, the project still compiles; you do not need to "upgrade" the persistence layer.

### Clone and run

```bash
git clone https://github.com/<your-username>/tbscan.git
cd tbscan
open tbscan.xcodeproj
```

In Xcode, select an iPhone simulator (or a physical device) and press **⌘R**.

### First-launch flow in the simulator

1. Onboarding step 1: tap **Get Started**
2. Step 2: fill in worker name, facility, district → **Continue**
3. Step 3: tick the disclaimer acknowledgement → **Continue**
4. Step 4: enter any 4-digit PIN → re-enter to confirm → **Start Screening**
5. You're in the main app

To test the lock screen: press **⌘⇧H** to background the app, then open it again. The lock screen appears and asks for your PIN.

To enable Face ID in the simulator: **Features → Face ID → Enrolled**. Then in TBScan: Settings → Security → toggle biometric on.

### Building from the command line

```bash
xcodebuild -project tbscan.xcodeproj \
           -scheme tbscan \
           -sdk iphonesimulator \
           -destination 'platform=iOS Simulator,name=iPhone 14' \
           -configuration Debug build
```

---

## Replacing the Model

The repository ships with a `ChestXRayModel.mlmodel` already trained on the dataset described above. To swap in your own:

1. Train an Image Classifier in Create ML with **exactly** three classes named `Normal`, `Pneumonia`, `Tuberculosis` (case matters — the app does an exact string match)
2. Export the trained model (Create ML → Output tab → drag the `.mlmodel` icon out, or **File → Export…**)
3. In Xcode, replace `tbscan/Services/ChestXRayModel.mlmodel` with your file
4. Build and run — the integration uses Bundle lookup with three candidate filenames (`ChestXRayModel`, `ChestXRay`, `ChestXRay 1`) so renaming is forgiving

No code change required if your model is named one of those. If you want different class labels, edit `ClassLabel.all` in `Models/ClassificationResult.swift` and the `RiskLevel.from(_:)` switch.

---

## Known Limitations

1. **Trained-vs-real-world distribution shift.** The training dataset consists mostly of clean digital X-ray exports, not phone photos of X-rays on lightboxes. A production version of TBScan would need a fine-tune on photos-of-screens to robustly handle reflections, off-axis capture, and lightbox brightness variation.
2. **Three classes only.** TBScan does not detect every condition. Pneumothorax, lung cancer, COPD exacerbations, and many others will be silently absorbed into one of the three classes with no signal to the worker that something else is wrong.
3. **No DICOM support.** Input is a JPEG/PNG photograph. Direct DICOM ingest would be required for in-puskesmas digital X-ray machines.
4. **Single-user app.** No multi-worker profiles. Phone-sharing scenarios re-use the same PIN.
5. **No app icon shipped in this repo.** Add via `Assets.xcassets → AppIcon` before App Store submission.
6. **English-only UI.** Indonesian localization is on the [Roadmap](#roadmap) but not in this version.
7. **No automated tests.** Unit/UI test files are scaffolded but not implemented. The placeholder classifier was used for end-to-end manual verification during development.

---

## Roadmap

- [ ] Indonesian (Bahasa Indonesia) localization via `Localizable.strings`
- [ ] Multi-worker profile selection on the lock screen
- [ ] Bundled sample X-rays for offline demo / training mode
- [ ] On-device fine-tune on phone-captured X-rays (CreateMLComponents)
- [ ] App icon + launch screen
- [ ] VoiceOver accessibility audit with explicit labels on icon-only buttons
- [ ] Unit tests for `RiskLevel.from(_:)`, `AuthService`, `PersistenceController`
- [ ] UI tests for the New Screening happy path
- [ ] Export referral report as PDF (not just PNG)
- [ ] Optional encrypted iCloud backup of screening history (off by default)

---

## Medical Disclaimer

> **TBScan is a screening and triage support tool only. The results it produces are generated by an AI model and do NOT constitute a medical diagnosis. TBScan does not detect all conditions and may produce incorrect results.**
>
> **All screening results must be confirmed by a qualified healthcare professional using appropriate confirmatory testing — such as sputum smear microscopy, GeneXpert MTB/RIF, or radiologist review. Do not make any treatment decisions based solely on this screening.**
>
> By using TBScan you acknowledge that it is intended to assist trained community health workers in triaging patients for referral, and is not a substitute for professional medical judgement.

This disclaimer is shown on the Triage Result screen as a non-dismissable banner, embedded in every generated referral report, and presented as an explicit acknowledgement toggle during onboarding before the app can be used.

---

## Citations

### Primary training dataset

The 3-class Kaggle chest X-ray dataset used for training (`Normal`, `Pneumonia`, `Tuberculosis`). Replace with your specific Kaggle URL:

```
[Kaggle 3-class Chest X-Ray Dataset]
URL: https://www.kaggle.com/datasets/<dataset-slug>
Accessed: 2026-06-17
```

### Evaluated but not used

**Tuberculosis (TB) Chest X-Ray Database** (Qatar University, University of Dhaka):

> Rahman T, Khandakar A, Kadir MA, Islam KR, Islam KF, Mahbub ZB, Ayari MA, Chowdhury MEH. *Reliable Tuberculosis Detection using Chest X-ray with Deep Learning, Segmentation and Visualization.* IEEE Access, Vol. 8, pp 191586–191601, 2020. https://doi.org/10.1109/ACCESS.2020.3031384

> Khandakar A, Chowdhury MEH, et al. (various). Citation per the dataset's `README.md`.

**COVID-19 Radiography Database** (Qatar University et al.):

> Chowdhury MEH, Rahman T, Khandakar A, Mazhar R, Kadir MA, Mahbub ZB, Islam KR, Khan MS, Iqbal A, Al-Emadi N, Reaz MBI, Islam TI. *Can AI help in screening Viral and COVID-19 pneumonia?* IEEE Access, Vol. 8, 2020.

> Rahman T, Khandakar A, Qiblawey Y, Tahir A, Kiranyaz S, Kashem SBA, Islam MT, Maadeed SA, Zughaier SM, Khan MS, Chowdhury MEH. *Exploring the Effect of Image Enhancement Techniques on COVID-19 Detection using Chest X-ray Images.* Computers in Biology and Medicine, 2021.

### WHO recommendation on CAD for TB screening

> World Health Organization. *WHO consolidated guidelines on tuberculosis. Module 2: screening — systematic screening for tuberculosis disease.* Geneva, 2021.

---

## Acknowledgements

- This project was built as a final project for the iOS Development course (2026 cohort).
- Created ML's `Image Feature Print` extractor — without it this would be a much larger app.
- The community health workers (kader kesehatan) of Indonesia, whose actual workflow inspired every screen.

---

## License

MIT — see [LICENSE](LICENSE).

The trained `.mlmodel` weights are released under the same license, but the **underlying training data** is subject to its source dataset's license terms (see [Citations](#citations)). Redistributing TBScan does not redistribute rights to the training data.

---

<p align="center"><sub>TBScan · A screening tool, not a diagnosis. Always confirm with a qualified clinician.</sub></p>
