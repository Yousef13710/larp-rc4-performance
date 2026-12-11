# Windows x64 update

1. Start with a working [LarpCity AMD RC4 FULL installation](https://github.com/larpcity/larp/releases/tag/v1.3.1-amd-rc.4). Keep a copy of that installation if you want to compare builds.
2. Extract this ZIP into the Larp folder that contains `bin` and `configure.cmd`, allowing the replacement of `bin/larp.exe` and files in `bin/shader-replace`.
3. If this installation has no configured game folder, run `configure.cmd` and point it to your own title files.
4. Start `rc4-performance-series-s.cmd`. RT and frame generation are off by default. To keep full sun shadows, run the launcher with `-FullSunShadows`. To keep the original render phase order, pass `-StockPhaseOrder`.

This update provides the compiled fork and its replacement shaders. The upstream FULL installation supplies the runtime dependencies. The ZIP contains no game files, personal settings, saves, trainers, or shader caches. The launcher writes play and memory logs in the installation's `logs` directory. The first run may compile shaders if the existing cache was built by a different translator.
