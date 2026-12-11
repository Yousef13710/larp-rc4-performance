# Larp RC4 Performance

A fork of LarpCity AMD RC4 focused on frame pacing and rendering overhead on Windows. The reference build uses the Series S profile, 1080p output, DLSS Performance, and frame generation off.

[Performance records](PERFORMANCE.md) Â· [Build options and credits](FORK.md) Â· [Upstream build guide](UPSTREAM.md) Â· [GPL-3.0 license](LICENSE)

## Reference playtest

| Hardware | Result |
| --- | --- |
| GeForce RTX 4060 Laptop GPU, 8 GB VRAM | **24â€“35 FPS reported by the player** |
| Intel Core i7-13620H, 16 GB system RAM | **26.6 FPS logged median** |
| Series S, 1920Ã—1080, DLSS Performance, RT and frame generation off | **16.8â€“37.7 FPS** across 110 five-second in-world samples |

The route included walking, combat, a motorcycle, a supercar, and helicopter flight and landing. The playerâ€™s 24â€“35 FPS range describes how the session felt. See [the full measurements](PERFORMANCE.md) for lower samples, hitches, memory use, and comparison limits.

## What this fork changes

- Records heavy render phases earlier while preserving GPU submission order.
- Releases completed GPU resources by fence and reduces draw-list bookkeeping.
- Uses striped direct GPU uploads, parallel texture work, and streamed-texture heap compaction.
- Includes native FP16, wider scalar shader loads, and direct static constant bindings.
- Offers a Series S far-shadow filter that keeps nearby sun shadows and local-light shadows.

## Download for Windows

[Download Larp RC4 Performance v0.1.0](https://github.com/Yousef13710/larp-rc4-performance/releases/tag/v0.1.0). Extract the Windows update into a working [LarpCity AMD RC4 FULL installation](https://github.com/larpcity/larp/releases/tag/v1.3.1-amd-rc.4), then run `rc4-performance-series-s.cmd`.

## Build from source

Use the [upstream build and setup guide](UPSTREAM.md) for prerequisites and runtime layout.

```powershell
cargo build --release --locked -p larp
```

Use the executable with the matching replacement shaders and your own title files. For the tested launcher configuration, see [fork options](FORK.md#build-and-test).

The release contains the compatibility layer and replacement shaders. Use your own title files.
