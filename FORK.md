# Larp RC4 Performance

An experimental source fork of LarpCity AMD RC4 for Windows. The cumulative branch was tested on an RTX 4060 Laptop GPU with 16 GB of system RAM, using the Series S profile at 1080p with frame generation off.

## Changes

- Native FP16 lowering, direct static constant bindings, mesh shader folding, and wider scalar-buffer loads.
- Striped direct uploads with a copy-queue fallback, reduced draw-list locking, parallel texture work, and streamed-texture heap compaction.
- An optional Series S far-shadow filter. It retains the two near sun cascades and local-light shadows. The far two cascades are omitted on matching depth-only mesh passes.
- Optional heavy-first render-phase recording, with original GPU submission order preserved.
- Fence-ordered release of GPU resources and a bounded pipeline blob writer.

## Build and test

Follow the upstream build instructions in [UPSTREAM.md](UPSTREAM.md). Build from this checkout with `cargo build --release --locked -p larp` and use the matching `target/shader-replace` output. The upstream instructions cover the separate runtime dependencies. Use your own title files and a separate data and cache location when comparing builds.

To reproduce the experimental launch configuration, set these in the launcherâ€™s environment setup before launching the Series S profile.

| Variable | Test value | Effect |
| --- | --- | --- |
| `LARP_PHASE_ORDER` | `1` | Schedule long recording phases earlier |
| `LARP_FAR_SUN_SHADOWS` | `1` | Omit eligible far cascade mesh submissions |
| `LARP_FP16_FULL` | `1` | Enable supported native half-precision shader operations |
| `LARP_COPY_MEMO` | `1` | Reuse repeated copy lookups |
| `LARP_TEXTURE_AT_CACHE` | `1` | Reuse texture lookups |
| `LARP_KEEP_WORLD_LOAD` | `1` | Retain world-load pipelines |
| `LARP_HW_RT` | `0` | Use the empty-TLAS fallback |
| `LARP_FRAME_GENERATION` | `off` | Measure rendered frames |

The first run may regenerate shaders if the existing cache comes from a different translator build.

## Test status

A nine-minute mixed route recorded 26.6 median FPS across 110 in-world samples. A prior, different route recorded 26.5 median FPS, so this is a gameplay smoke result and does not establish a speedup. The latest run exited cleanly. The phase-order test and 15 resource-retirement tests passed. Wider-load translation validated all 63 sampled programs and passed the targeted D3D12 execution tests. Two unrelated hardware edge-case shader tests also failed on the upstream baseline.

## Credits and license

Base: [LarpCity AMD RC4](https://github.com/larpcity/larp/commit/2554c234e05ef6e748407c03727e47ebd8eebe6f), with the original project history and [GPL-3.0 license](LICENSE).

- LarpCity contributions [#3600](https://github.com/larpcity/larp/pull/3600), [#3458](https://github.com/larpcity/larp/pull/3458), [#5449](https://github.com/larpcity/larp/pull/5449), [#3045](https://github.com/larpcity/larp/pull/3045), [#5690](https://github.com/larpcity/larp/pull/5690), [#5691](https://github.com/larpcity/larp/pull/5691), [#5696](https://github.com/larpcity/larp/pull/5696), [#2746](https://github.com/larpcity/larp/pull/2746), [#2697](https://github.com/larpcity/larp/pull/2697), [#5698](https://github.com/larpcity/larp/pull/5698), [#5136](https://github.com/larpcity/larp/pull/5136), and [#2691](https://github.com/larpcity/larp/pull/2691).
- ReVIve for tiled-shadow shader work, [larp-nomesh-patch](https://github.com/cgz12345/larp-nomesh-patch) for cascade filtering, [Port Gellhorn](https://github.com/luannzin/port-gellhorn) for render-phase scheduling, and [Darner #274](https://git.gtahub.st/TrustNo1/Darner/pulls/274) for the retirement-queue approach.
