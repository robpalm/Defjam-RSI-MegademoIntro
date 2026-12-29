# Defjam & RSI — Megademo v1.0 Intro

**Defjam / Red Sector Inc. · Fenzie · 1988**

I restored this separately circulated Amiga intro with a perspective starfield, a ring of blue balls and three fading pictures.

![Refined version running in Copperline](assets/preview/refined-a500.png)

## Historical Background

[Demozoo](https://demozoo.org/productions/153156/) catalogues this production as **Megademo v1.0 Intro**. It is listed separately from the six-part Megademo in the [Accumulators Demo Collection 09](https://demozoo.org/productions/260646/), dated 3 November 1988. It appears at number nine in the demo chart of [Cracker Journal #10](https://demozoo.org/productions/6565/) (15 November 1988). These are circulation and chart references, not an exact first release date or a party placing.

This is distinct from the six-part Megademo No. 1, version 0.8, and from the smaller Defjam crack intro reused for Trivial Pursuit and other game releases.

## Original and Refined

- **Original:** unchanged archived `original/Defjam_RSI-MegademoIntro`, a 53,436-byte packed Amiga HUNK executable.
- **Refined:** readable, relocatable Motorola 68000 source, producing `build/Defjam-RSI-MegademoIntro-2026` and a bootable ADF.

The original effect geometry, fades, artwork and soundtrack are retained. The refined program does not need its runtime packers or fixed historical RAM locations.

## The Original Production

A 70-star perspective starfield fades into view. Thirty-two blue balls rotate in an orbit using all eight hardware sprites, vertically sorted and multiplexed four times per channel. Three 320×256 three-plane ILBM pictures fade in and out behind the independently animated sprites and stars. Left-click returns to AmigaDOS. There is no scrolltext.

## Technical Challenges & Refinements

- Two backwards Tetragon packing stages recover the original 258,304-byte payload loaded at $40000.
- Relocatable symbols replace absolute RAM pointers; the AmigaDOS CHIP sections provide DMA-visible Copper, bitplane, sprite and sample memory.
- graphics.library is opened dynamically, and the previous display, Copper and DMA state is restored on exit. The Blitter is explicitly acquired and released.
- audio.device reserves the audio channels and the original replay code is retained with relocatable references.
- The sprite stop-coordinate carry is now retained in SPRxCTL bit 1. A ball beginning at raster $f0 ends at $100; without the ninth bit the sprite DMA can read beyond the 16-line image and cause intermittent garbage below the ring. The original sprite positions, palette and motion are unchanged.

See [analysis/baseline.md](analysis/baseline.md) for hashes, display and replay layout, and verification.

## Recovered Assets

[Picture 1](assets/preview/picture-1.png) · [Picture 2](assets/preview/picture-2.png) · [Picture 3](assets/preview/picture-3.png) · [Starfield and sprites](assets/preview/refined-starfield.png)

The three original ILBM files and their decoded bitplanes are preserved under `assets/display/`, together with the original orbit lookup tables. Individual graphics credits are not independently confirmed.

## Music

Demozoo identifies the music as **Quadralien** by **David Whittaker**. The original replay and its score, envelopes and samples were recovered from the provided executable; they are not a replacement arrangement. The replay's 39,424-byte bank was verified byte-for-byte against the unpacked original.

## Build & Run

The common VS Code configuration applies. Configure `amiga.baseDir` and the installed tools/emulators as for the other restorations.

- **Cmd+Shift+B** builds Refined with vasm and vlink.
- **Amiga: ADF Refined** builds a bootable disk.
- **Amiga: ADF Original** wraps the unchanged archive in a bootable disk.
- Choose **CL 1.3** to run directly, or its ADF variant to boot from disk.
- For A1000, load the Kickstart disk and then the demo ADF.

Refined does not require the private template repository or a runtime unpacker.

## Compatibility & Validation

| Configuration | Result |
| --- | --- |
| A500, Kickstart 1.3, PAL | Display, music and left-click DOS return verified; sprite correction checked over 256 consecutive frames |
| A1000, Kickstart 1.2, PAL, 512 KB Chip | ADF display and left-click DOS return verified |
| Later Kickstarts or physical hardware | Not yet tested |

Before the sprite correction, two time-aligned original and refined frames matched pixel-for-pixel; musical timing and arrangement closely matched the original recording after aligning the startup offset. The corrected A500 build has no stray blue pixels below the intended sprite ring in 256 consecutive captured frames, covering a complete orbit-table cycle. All 28 tests pass.

## Preservation & Checksums

The original 53,436-byte executable remains unchanged, SHA-256 `d1dff311c075c584859fb836af694639420e2e12f04ede0681c3070d455eb68c`. Original graphics, music and other historical material remain credited to their respective creators.

## Original Credits

- **Intro code:** Mr Magoo / Fenzie (Robert Palmqvist), Defjam / Red Sector Inc.
- **Music:** David Whittaker, as credited by Demozoo.
- Thanks to the original demoscene contributors and those who preserved the binary.
