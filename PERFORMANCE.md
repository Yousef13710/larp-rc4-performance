# RTX 4060 Laptop performance record

Measured December 11, 2026 on cumulative source revision `a8dc60b`.

## Test system

- NVIDIA GeForce RTX 4060 Laptop GPU with 8 GB VRAM
- Intel Core i7-13620H and 16 GB system RAM
- Windows, Series S profile, 1920×1080 output, DLSS Performance
- Frame generation and hardware RT off
- Heavy-phase scheduling and the Series S far-cascade filter enabled

The roughly nine-minute route included walking, combat, motorcycle and supercar driving, helicopter flight, and landing. The player reported **24–35 FPS** as representative of their experience.

## Recorded results

| Metric | Measurement |
| --- | --- |
| In-world FPS, median | **26.6 FPS** |
| Five-second in-world samples | 110 |
| Five-second FPS range | 16.8–37.7 FPS |
| Samples at 29 FPS or higher | 18 |
| Samples below 20 FPS | 5 |
| Heavy-scene median | 25.9 FPS across 63 samples with at least 4,000 draws and zero pipelines compiling |
| CPU render preparation, median | 2.9 ms |
| GPU busy, median | 83% |
| Dedicated VRAM, median / peak | 4.4 / 4.9 GiB |
| Process working set, median / peak | 7.7 / 8.5 GiB |
| Process private commit, median / peak | 15.7 / 16.7 GiB |
| Longest in-world gap between presents | 1.10 s |
| Median skipped far-shadow mesh submissions | About 553 per frame across report windows |
| Exit | Clean |

In-world samples have at least 1,000 draws per frame. The FPS range reflects five-second windows. An earlier run on a different route logged 26.5 FPS overall and 26.0 FPS in heavy scenes. This comparison does not isolate a speedup from the latest changes.
