# Original baseline and Refined verification

## Original executable

| Stage | Bytes | SHA-256 |
| --- | ---: | --- |
| Original HUNK | 53,436 | `d1dff311c075c584859fb836af694639420e2e12f04ede0681c3070d455eb68c` |
| First unpacked layer | 69,361 | `1de33f7fa6126a1561d11bebbecd7c6216f2e36ecc156a30df8ebeed57efff76` |
| Final payload | 258,304 | `acc423179e743c2adb150929e404f2074d26f8676ce9063741db437560b2aebd` |

The historical payload loads and enters at $40000. The hash-gated decoder reconstructs two backwards Tetragon LSB-first streams, including their variable distance widths and $89 RLE marker. It checks all extracted assets; the generated report includes individual hashes.

## Display and replay

- 70 perspective stars, two overlay bitplanes, three 320×256 three-plane ILBM backgrounds.
- Eight Amiga hardware sprite channels, four 68-byte segments per channel plus a four-byte terminator (2,208 bytes total). Each ball is 16 pixels high. The original lookup tables and vertical sort are retained.
- For every orbit phase, adjacent segments on the same sprite channel are separated by at least 29 raster lines. The vertical start coordinates range from 40 to 240; start $f0 needs a nine-bit stop value of $100.
- The original sprite control routine truncated that stop to $00. Refined preserves the carry in SPRxCTL bit 1, preventing DMA from reading subsequent words as sprite pixels.
- The reconstructed replay bank is 39,424 bytes; its score, volume envelopes and sample assets come from the supplied original only. Asset bytes and the assembled original replay bank were compared exactly prior to the sprite-only correction.

## Refined verification

Before the sprite correction, two aligned screenshots at original emulation times 45 and 54 seconds matched all 386,640 pixels. Original and Refined audio correlation over sampled windows was 0.939–0.9996 after alignment of the 3.9062-second startup offset (above 0.998 after 12 seconds).

Regression on A500/KS1.3: 40 captured frames beginning at emulation time 20 s exposed intermittent blue garbage beneath the ring, recurring every eight frames. With the carry corrected, zero such pixels remained in the repeated capture and in 256 consecutive frames (full 256-entry orbit phase). The intended coordinates and hardware sprites are unchanged. Of 39 time-aligned before/after frames, 31 were pixel-identical; five differ substantially only when the old DMA overrun occurs, and three differ by 6–8 pixels. The final A1000 ADF return-to-DOS capture is byte-identical to the earlier verified DOS capture.

Generated emulator captures and decoder reports are reproducible under `analysis/generated/` and are excluded from Git.
