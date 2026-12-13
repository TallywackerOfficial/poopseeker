# Assets: provenance and licensing

Every visual and audio asset in Poopsweeper was **made from scratch for this project**, in code
that lives in this repository. Nothing was downloaded, traced, sampled or adapted from another
game, font foundry, icon set or sound library. No third-party art or audio is bundled.

- **Owner / license:** © the Poopsweeper project owner. All rights reserved, original work,
  cleared for commercial use, including sale on the App Store.
- **Authorship:** the drawing and synthesis code was written for this project with AI
  assistance (Claude), reviewed in pull requests, and committed here as source.
- **Third-party content:** none. (UI chrome uses Apple's SF Symbols and system fonts through
  the iOS SDK, which Apple licenses for use in apps on its platforms. They are not game art.)
- **Inspiration rule:** nothing here imitates the look, icons, smiley face, number colors or
  sounds of Microsoft Minesweeper or any other game. Keep it that way for replacements.

## Art

All game art is vector, drawn with SwiftUI `Shape`s in a 0…1 unit square
(`App/Sources/Art`), colored from `App/Sources/Theme/Palette.swift`. It scales to any tile size
and adapts to light/dark mode.

| Asset | Where | How it was made |
|-------|-------|-----------------|
| Covered litter tile (4 grain variants) | `LitterTileArt`, `LitterSpeckles` | Original SwiftUI drawing |
| Clean / scooped tile | `CleanTileArt` | Original SwiftUI drawing |
| Numbers 1–8 | `NumberGlyph` + `Palette.numbers` | SF Rounded system font (heavy); original color set |
| Poop (revealed) | `PoopArt`, `PoopShape`, `PoopCreases` | Original SwiftUI drawing (content face, blush) |
| Poop (stepped in / lose) | `PoopHitArt`, `SplatShape` | Original SwiftUI drawing (startled face on splat) |
| Paw mark | `PawMarkArt`, `PawShape` | Original SwiftUI drawing (paw on a round sticker) |
| Unsure mark (`?`) | `UnsureMarkArt` | SF Rounded system font on the sticker |
| Wrong mark | `WrongMarkArt` | Original SwiftUI drawing (faded paw + cross) |
| Litter scoop | `ScoopArt`, `ScoopShape` | Original SwiftUI drawing |
| Litterbox frame around the board | `LitterboxFrame` | Original SwiftUI drawing |
| Mascot scene (menu header, win card) | `LitterboxScene`, `TubShape`, `SparkleShape` | Original SwiftUI drawing |
| App icon | `Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` | Rendered from `AppIconArt` by `Tools/ArtRenderer` (1024×1024, opaque) |
| Review sheets | `Art/previews/sprites-{light,dark}.png` | Rendered by `Tools/ArtRenderer` (not shipped in the app) |
| Accent and launch colors | `Assets.xcassets/*.colorset` | Hand-picked values |

**Regenerate** the icon and preview sheets after editing any art (macOS 14+, Command Line Tools are enough):

```sh
Tools/ArtRenderer/render.sh
```

### Accessibility

`App/Tests/PaletteTests.swift` enforces the palette's contrast in **both** light and dark mode:

- numbers 1–8 on a clean tile ≥ 4.5:1 (lowest today: 4.79:1, light "3")
- paw, wrong and `?` marks on their sticker ≥ 4.5:1
- covered-tile outline vs clean tile, sticker outline vs sticker ≥ 3:1 (WCAG 1.4.11)
- menu text ≥ 7:1 (primary) and ≥ 4.5:1 (secondary)

The numbers are also always shown as digits and read out by VoiceOver, so color is never the only cue.

### Swapping in commissioned art

Each sprite sits behind a `SpriteSlot`. To replace one, add an image set to
`App/Resources/Assets.xcassets` named after the slot, ideally a PDF or SVG with
**Preserve Vector Data** checked. No code changes are needed:

| Image set name | Replaces |
|----------------|----------|
| `Sprite-litter` | covered litter tile (full tile) |
| `Sprite-clean` | clean tile (full tile) |
| `Sprite-poop` | revealed poop |
| `Sprite-poopHit` | stepped-in poop |
| `Sprite-mark` | paw mark |
| `Sprite-unsureMark` | `?` mark |
| `Sprite-wrongMark` | wrong mark |
| `Sprite-scoop` | scoop (top-bar tap-mode button) |

Then update `SpriteSlotTests.testNoOverridesShipYetSoDrawnArtIsUsed` and this file. For a
new app icon, replace `AppIcon-1024.png` with a 1024×1024 PNG **without alpha**, and stop
running the renderer (or change `AppIconArt`).

## Sound

All sound effects are synthesized by `Tools/Sound/synthesize_sfx.py` from sine/triangle
oscillators, one-pole filters and seeded white noise (Python 3 standard library only).
Output is deterministic, so re-running produces byte-identical files on the same macOS.

| File (`App/Resources/Sounds/`) | Plays on | Description | Length |
|------|----------|-------------|--------|
| `scoop.caf` | scooping a single tile | filtered-noise "shff" + small plastic tock | 0.14 s |
| `cascade.caf` | flood reveal (scoop clears several tiles) | rising pentatonic plinks over a litter sweep | 0.42 s |
| `mark-on.caf` | placing a mark | squishy paw-pad "boop" | 0.11 s |
| `mark-off.caf` | removing a mark | quiet upward "bip" | 0.08 s |
| `lose.caf` | scooping a poop | squelch + descending wobbly "wah-wah-wahh" | 1.10 s |
| `win.caf` | clearing the box | bouncy arpeggio landing on a sparkly chord | 1.38 s |
| `tap.caf` | UI buttons | tiny dry tick | 0.03 s |

Format: CAF, IMA4 ADPCM, 44.1 kHz mono (about 105 KB total). IMA4 has no encoder delay, so taps play instantly.

**Regenerate** (macOS, uses the built-in `afconvert`):

```sh
python3 Tools/Sound/synthesize_sfx.py            # writes App/Resources/Sounds/*.caf
python3 Tools/Sound/synthesize_sfx.py --wav /tmp/sfx   # .wav files for auditioning/editing, any OS
```

Playback (`App/Sources/Services/SoundPlayer.swift`) honors Settings → Sound Effects and uses the
`.ambient` audio session, so it mixes with the player's music and is muted by the silent switch.

## Adding assets later

Anything added later must be either original work you own or licensed for commercial use with
no attribution conflicts (CC0 preferred). Record each one in this file: what it is, where it came from,
the license and a link to the license text. Do not add assets from other games.
