<p align="center">
  <img src="Docs/logo.png" width="160" alt="SpotGear logo">
</p>

<h1 align="center">SpotGear</h1>
<h3 align="center">Every car has a story. Start collecting yours.</h3>

<p align="center">
  Turn everyday car spotting into a personal garage of collectible cards.<br>
  Made for iPhone, with pixel-art character and intelligence that stays on your device.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-0F172A?style=flat-square&labelColor=1E293B" alt="iOS 17 or later">
  <img src="https://img.shields.io/badge/UI-SwiftUI-FACC15?style=flat-square&labelColor=1E293B" alt="Built with SwiftUI">
  <img src="https://img.shields.io/badge/Data-SwiftData-38BDF8?style=flat-square&labelColor=1E293B" alt="Stored with SwiftData">
  <img src="https://img.shields.io/badge/Works-offline-A3E635?style=flat-square&labelColor=1E293B" alt="Works offline">
</p>

<p align="center">
  <a href="#screenshots">Explore the app</a> &nbsp;·&nbsp;
  <a href="#features">Features</a> &nbsp;·&nbsp;
  <a href="#getting-started">Run locally</a> &nbsp;·&nbsp;
  <a href="#under-the-hood">Under the hood</a>
</p>

---

## Spot. Confirm. Collect.

**A photo becomes a card. A card becomes part of your collection.**

Capture a car or import a photo, review its suggested identity, and save it to your garage. Choose a photo, studio, or pixel-art card, then build your collection through XP, ranks, and quests.

**No account. No backend. No API key.** Your photos and collection stay on your device.

## Screenshots

<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <a href="Docs/Screenshots/garage.png"><img src="Docs/Screenshots/garage.png" width="210" alt="SpotGear garage with a pixel landscape, Car Hunter rank, level 6 and XP progress"></a><br>
      <strong>Your garage</strong><br>
      <sub>A home for every discovery.</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <a href="Docs/Screenshots/car-detail.png"><img src="Docs/Screenshots/car-detail.png" width="210" alt="Rolls-Royce Phantom detail with Studio card style, confirmed identification and an estimated used price"></a><br>
      <strong>Collectible cards</strong><br>
      <sub>Three ways to show each car.</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <a href="Docs/Screenshots/import-review.png"><img src="Docs/Screenshots/import-review.png" width="210" alt="Import review showing a confirmed Lamborghini Huracan, its price estimate and a Legendary 400 XP reward"></a><br>
      <strong>Review & save</strong><br>
      <sub>You confirm every identity.</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <a href="Docs/Screenshots/quests.png"><img src="Docs/Screenshots/quests.png" width="210" alt="Quest progress with completed First Spot and Three Makes goals and more collection challenges"></a><br>
      <strong>Keep exploring</strong><br>
      <sub>Small goals. A growing garage.</sub>
    </td>
  </tr>
</table>

<p align="center"><sub>Click any screenshot to view it at full size. Screenshots show an example collection; price estimates are approximate.</sub></p>

## Features

| Capture & collect                                                                                        | Make it yours                                                                                                      |
| :------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------- |
| **Multiple cars, one photo** — Capture or import a photo and select up to 10 cars from it.               | **Three card styles** — Keep the photo, create a studio cutout, or render it as pixel art locally.                 |
| **On-device identification** — Review suggested makes and models, or enter details manually.             | **A personal garage** — Search your collection, save favorites, add notes, and refine vehicle details.             |
| **On-device price estimates** — Estimate used-price ranges with Apple Intelligence on supported devices. | **Progress with every spot** — Earn XP, climb ranks, complete quests, and discover rarities from Common to Mythic. |

<details>
<summary><strong>How rarity, XP, and prices work</strong></summary>

Rarity is determined by the upper end of the estimated price range, awarding **25–800 XP per spot**. Repeated spots receive full XP. Saved rewards survive later price updates; cars saved without an estimate receive 25 XP.

Price estimates describe typical used prices for the identified model in Europe. The range is saved with each spot and can be recalculated from the car detail. Settings offers **EUR** (default), **USD**, and **CZK** using approximate offline conversions.

</details>

<details>
<summary><strong>Privacy & local storage</strong></summary>

Photos and collection data are stored and processed on your device. They may be included in system backups. Deleting the app also deletes its local collection.

</details>

## Getting Started

Requires **Xcode 27** with the **iOS 27 SDK**. The app targets **iOS 17 or later** on iPhone.

1. Open `SpotGear.xcodeproj` in Xcode.
2. Select the **SpotGear** scheme and an iPhone simulator or connected device.
3. Build and run with **⌘R**.

For the SwiftUI preview, open `SpotGear/App/RootView.swift`, enable **Editor → Canvas** (**⌥⌘↩**), and start **SpotGear – Collection**. The preview uses an in-memory database and separate temporary media. Debug builds include **Add Photo → Sample Photo** for trying the import flow.

<details>
<summary><strong>Device support & limitations</strong></summary>

- Automatic identification requires iOS 27 and an Apple Intelligence-capable device with the model available. Manual entry works on earlier versions.
- Car detection and background removal depend on Vision support and may be unavailable in the simulator. Verify these features and camera access on a physical device.
- Identification suggestions require your confirmation. Price estimates require iOS 26 or later with Apple Intelligence available. They describe typical used prices for the identified model in Europe. SpotGear saves the range with the spot. Recalculate it from the car detail when needed.
- Imports in progress are discarded when the app closes.

</details>

## Under the Hood

Built with native Apple frameworks and **no external dependencies**.

| Layer                  | Responsibility                                                                 |
| :--------------------- | :----------------------------------------------------------------------------- |
| **SwiftUI**            | App screens, navigation, and the pixel-inspired design system                  |
| **SwiftData**          | Local collection storage and schema migrations                                 |
| **Vision**             | Car detection and foreground segmentation for studio cutouts                   |
| **Apple Intelligence** | On-device vehicle identification and used-price estimates on supported devices |

```text
SpotGear/
├── App/              Composition and app lifecycle
├── Domain/           Vehicle identity, card styles, rarity, and progress
├── Application/      Import workflow and collection services
├── Infrastructure/   Persistence, media processing, Vision, and system models
├── Features/         Collection, capture, review, details, and settings
└── DesignSystem/     Theme, pixel components, and card presentation

SpotGearTests/        Unit and integration tests
SpotGearUITests/      End-to-end collection workflows
```

Product notes (in Czech): [Project overview](SpotGear/PROJECT.md) · [MVP scope](SpotGear/MVP.md).

## Testing

<details>
<summary><strong>Build and run the test suite</strong></summary>

```sh
xcodebuild -project SpotGear.xcodeproj -scheme SpotGear \
  -destination 'generic/platform=iOS Simulator' \
  build-for-testing CODE_SIGNING_ALLOWED=NO
```

Run unit, integration, and UI tests with **⌘U** in Xcode using an available iPhone simulator. Tests cover import state, persistence, media processing, search, reward persistence, and collection workflows.

If command-line builds use Command Line Tools instead of Xcode, prefix the command with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`.

</details>

---

### Font Licenses

Pixelify Sans and Press Start 2P are distributed under the SIL Open Font License. License texts are included in [`SpotGear/Resources/Fonts/`](SpotGear/Resources/Fonts/).
