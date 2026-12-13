# Poopsweeper 💩🧹

A cozy logic puzzle for iPhone and iPad: your cat's litter box needs cleaning,
and somewhere in the litter there are surprises. Scoop carefully.

> Status: TestFlight-ready placeholders. Gameplay logic is complete and tested; art and sound are
> original, code-generated placeholders (see [ASSETS.md](ASSETS.md)) designed to be swapped for commissioned work.

## How to play

- The grid is a **litter box**. Every tile is a patch of litter.
- **Tap** a tile to **scoop** it. A scooped tile shows how many **poops** are hidden in the 8 tiles around it.
  A scooped tile with no neighboring poops automatically scoops its whole clean area.
- **Long-press** a tile to **mark** a suspected poop with a paw print. Marked tiles can't be scooped by accident.
  Optionally (Settings → Unsure Marks), a second long-press adds a `?` mark.
- **Tap a number** whose neighboring poops are all marked to scoop all its remaining neighbors at once ("chording").
  If one of your marks was wrong, you'll scoop a poop.
- **Win** by scooping every clean tile. **Lose** by scooping a poop.
- Your **first scoop is always safe**. Neither that tile nor its neighbors ever hide a poop.
- The paw/hand button in the top bar swaps tap and long-press, which helps with one-handed play.

| Difficulty | Box (cols × rows) | Poops |
|------------|-------------------|-------|
| Kitten     | 9 × 9             | 10    |
| Cat        | 16 × 16           | 40    |
| Big Cat    | 16 × 30           | 99    |
| Custom     | 5–30 × 5–40       | 1 … tiles − 9 |

## Architecture

```
.
├── project.yml                     # XcodeGen spec (the .xcodeproj is generated, not committed)
├── App/
│   ├── Info.plist
│   ├── Sources/
│   │   ├── App/PoopsweeperApp.swift      # @main entry point
│   │   ├── Art/                          # vector sprites (SwiftUI Shapes), mascot scene, SpriteSlot overrides
│   │   ├── Models/                       # AppSettings, GameViewModel (@Observable), FeedbackEvent
│   │   ├── Services/                     # SoundPlayer (SoundPlaying protocol), StoreService (StoreKit 2 stub)
│   │   ├── Theme/                        # Palette (light/dark RGB + WCAG contrast), Theme (adaptive UI colors)
│   │   └── Views/                        # MainMenu, CustomBox, Game, TopBar, Board, Tile, GameOverOverlay, Settings
│   ├── Resources/
│   │   ├── Assets.xcassets               # AppIcon (rendered), AccentColor, LaunchBackground
│   │   ├── Sounds/                       # synthesized .caf sound effects
│   │   └── PrivacyInfo.xcprivacy         # privacy manifest
│   └── Tests/                            # app unit tests: palette contrast, sounds, sprites
├── Art/previews/                   # light/dark sprite review sheets (not shipped)
├── Tools/
│   ├── ArtRenderer/                      # renders AppIcon + preview sheets from App/Sources/Art (macOS)
│   └── Sound/synthesize_sfx.py           # stdlib-only SFX synthesizer → .caf
├── ASSETS.md                       # every asset, how it was made, license
├── Packages/PoopsweeperCore/       # pure Swift game logic: no UIKit/SwiftUI
│   ├── Sources/PoopsweeperCore/
│   │   ├── Board.swift, Tile.swift, Coordinate.swift
│   │   ├── BoardConfiguration.swift, Difficulty.swift
│   │   ├── Game.swift                    # state machine: scoop, chord, mark, win/loss, appearance
│   │   ├── GameClock.swift               # pausable timer (caller supplies "now")
│   │   ├── PoopPlacer.swift, SeededGenerator.swift
│   └── Tests/PoopsweeperCoreTests/       # XCTest suite
└── .github/workflows/ci.yml        # swift test, iOS Simulator build, app unit tests
```

**Design notes**

- `PoopsweeperCore` is all value types (`Game`, `Board`, `GameClock` are `Sendable` + `Codable`).
  Every time-dependent call takes an explicit `now: Date`, so tests are deterministic and a
  game can be saved and restored as JSON.
- Poops are placed **lazily on the first scoop**, avoiding that tile and its neighbors.
  Placement uses a SplitMix64 generator plus its own Fisher–Yates shuffle (not the stdlib's,
  whose algorithm may change), so *seed + first scoop* reproduces the same box on any OS
  version. That's useful for daily challenges, replays and bug reports.
- `Game.appearance(at:)` turns tile state plus game status into a `TileAppearance`, so all rules
  (e.g. revealing unflagged poops and wrong marks after a loss) live in the tested core and the
  SwiftUI layer just draws.
- The app layer is thin: `GameViewModel` (`@Observable`, `@MainActor`) maps gestures to moves and
  emits `FeedbackEvent`s, which `GameView` turns into `.sensoryFeedback` haptics and sounds
  according to `AppSettings`.
- Sound goes through the `SoundPlaying` protocol, injected as the `\.soundPlayer` environment
  value (`nil` = silent, the default in previews and tests). The real `SoundPlayer` preloads
  every effect, checks the Sound Effects setting and uses the `.ambient` session (silent switch).
- Art is code: sprites are SwiftUI `Shape`s colored from `Palette`, so they are resolution-independent
  and follow dark mode. Each sprite can be overridden by an asset-catalog image (`SpriteSlot`).

## Running the tests (no Xcode needed)

```sh
cd Packages/PoopsweeperCore
swift test
```

Requires a toolchain that ships XCTest, which full Xcode always does. Some Command Line Tools
releases (e.g. 15.3) ship without `XCTest.framework`, so `swift test` fails with
`error: XCTest not available` even though `swift build` works. If that happens, install Xcode or
update the Command Line Tools. CI runs the suite on every PR either way.

## Art and sound

See **[ASSETS.md](ASSETS.md)** for the full asset list, provenance, accessibility rules and how to
swap in commissioned art. To regenerate generated files after editing their sources:

```sh
Tools/ArtRenderer/render.sh              # AppIcon + Art/previews/*.png (macOS 14+)
python3 Tools/Sound/synthesize_sfx.py    # App/Resources/Sounds/*.caf (macOS)
```

## Building and running the app

1. Install **Xcode 15.3+** (Xcode 16 recommended) from the Mac App Store, then:
   ```sh
   sudo xcode-select -s /Applications/Xcode.app
   xcodebuild -runFirstLaunch
   ```
2. Install **XcodeGen**: `brew install xcodegen`
3. Generate and open the project:
   ```sh
   xcodegen generate
   open Poopsweeper.xcodeproj
   ```
4. Pick an iPhone or iPad simulator and press ⌘R. To run on a device, set your team under
   *Signing & Capabilities* (or `DEVELOPMENT_TEAM` in `project.yml`).

Command-line build and app tests (the tests need a simulator; pick any iPhone):

```sh
xcodebuild test -project Poopsweeper.xcodeproj -scheme Poopsweeper \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```


```sh
xcodebuild build -project Poopsweeper.xcodeproj -scheme Poopsweeper \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

Re-run `xcodegen generate` whenever you add or remove files or change `project.yml`.

Optional linting: `brew install swiftlint && swiftlint`.

## Placeholders to replace before release

Search for `TODO(` in the repo.

- Bundle ID `com.example.poopsweeper` and `bundleIdPrefix` in `project.yml`
- `DEVELOPMENT_TEAM` in `project.yml`
- AppIcon, sprites and sound effects are original, code-generated placeholders, fine for TestFlight.
  Swap in commissioned work via [ASSETS.md](ASSETS.md) when ready.
- StoreKit product IDs in `StoreService` (stub; `isEnabled = false`)
- Privacy policy URL in `SettingsView`

## Roadmap to the App Store

1. **Art & sound**: original placeholder art, dark-mode palette, app icon and synthesized SFX are in
   (see ASSETS.md). Next: commission final art (litter textures, scoop animation, cat mascot) and
   sound, keeping everything original. Don't borrow the look, icons or sounds of other
   mine-finding games. Add Dynamic Type and VoiceOver polish and a short interactive tutorial box.
2. **Game feel**: scoop/flood animations, best times per difficulty, stats, save and resume of
   an in-progress box (core types are already `Codable`), and daily seeded boxes.
3. **Game Center**: enable the capability, add leaderboards per preset difficulty (best time)
   and achievements (first clean box, no-mark win, and so on). Authenticate lazily from the menu.
4. **Monetization**: decide between paid upfront, freemium with "Remove Ads", or cosmetic
   premium skins. Create products in App Store Connect, add a `.storekit` config for local
   testing, enable `StoreService`, and add a paywall plus *Restore Purchases*. If ads are added,
   update `PrivacyInfo.xcprivacy`, the App Privacy answers and ATT handling to match.
5. **Signing & IDs**: enroll in the Apple Developer Program, register the real bundle ID with the
   In-App Purchase (and Game Center) capabilities, and set the team.
6. **TestFlight**: archive (`Product → Archive`) or set up Xcode Cloud / fastlane, upload,
   test internally, then run an external beta (requires Beta App Review).
7. **App Store Connect metadata**: name and subtitle, description, keywords, category (Games →
   Puzzle), age rating questionnaire, screenshots for 6.9"/6.5" iPhone and 13" iPad, optional
   preview video, support URL, marketing URL, and copyright.
8. **Privacy**: host a privacy policy (required, even though no data is collected), put its URL
   in App Store Connect and `SettingsView`, and fill in App Privacy as "Data Not Collected" while
   that stays true. Keep `PrivacyInfo.xcprivacy` in sync with any SDKs you add.
9. **Submit for review** and plan post-launch updates (new box themes, seasonal skins).
