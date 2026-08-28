# TF2 STV to SFM — retail HLAE capture pipeline

This bundle parses a TF2 STV demo and records a selected tick range as an SFM-ready AdvancedFX GameRecord (`sfm_import.agr`). It uses the current retail TF2 client through HLAE: TF2 itself plays the demo and computes the final player, weapon, overlay, pose-parameter, ragdoll, and bone state that HLAE records.

## Safety boundary

HLAE is a process hook. The launcher always uses `-insecure`, `+sv_lan 1`, and a generated `playdemo` command. It never issues `connect`, `map`, matchmaking, or a public-server command. It refuses to start if `tf_win64.exe` is already running.

Do not join any server from the HLAE-launched TF2 window. Close it if the automated job does not close it.

## Downloads

Install these once:

- Current Steam **Team Fortress 2**. Launch it normally once, then close it.
- **HLAE 2.189.0 or newer**: <https://github.com/advancedfx/advancedfx/releases/latest>
- **AdvancedFX SFM import scripts**: the GUI downloads and installs the game-record rig automatically after you select the SFM folder. The upstream source is <https://github.com/advancedfx/afx-sfm-scripts>.
- **Rust stable** (for the supplied STV parser): <https://rustup.rs/>
- **Source Filmmaker** in Steam.

The main pipeline needs only retail TF2, HLAE, Rust, and Source Filmmaker.

The setup page checks the AdvancedFX game-record rig, mounts the selected live
TF2 `tf` folder for current textures, and verifies that the old extracted
`tf_fix` compatibility mount is disabled. It shows PASS only after
`game\platform\scripts\sfm\animset\advancedfx_import_gameRecord.py` exists and passes
content validation. If the rig is missing, the GUI installs it automatically.
If an older build added `Game "tf_fix"` to `gameinfo.txt`, the GUI creates a
backup and removes only that line. It then preserves textures using the
previously working live TF2 search path. The GUI never moves or deletes maps
during this repair.

## Current TF2 textures and legacy mounts

Maps such as `koth_product` need current TF2 content for correct textures. The
GUI mounts the selected live TF2 `tf` folder automatically and creates a
timestamped `gameinfo.txt` backup first. It normalizes paths and will not add a
duplicate line. To run the same operation manually, use:

```text
Mount_Live_TF2_Content_For_SFM.bat
```

The older extracted `tf_fix` mount is no longer used. If an older bundle enabled
it, `Disable_TF_Fix_In_SFM.bat` backs up `gameinfo.txt` and removes only that
line. It retains the folder and every map. Restart SFM after either change.

## First setup

Use a freshly extracted complete bundle. The parser source file
`parser\src\bin\export_all.rs` must be present before building.

Extract this folder, open it, and run:

```text
Install_Or_Update.bat
Build_All.bat
```

`Install_Or_Update.bat` finds or remembers `HLAE.exe` and verifies that the x64 `AfxHookSource.dll` is present. `Build_All.bat` now builds only the Rust parser.

## Complete parser + animation project

Drag a `.dem` onto:

```text
Process_STV_To_SFM.bat
```

The program asks for a start demo tick and an end demo tick. TF2 is normally about 66.67 ticks per second:

| Length | Approximate ticks |
| ---: | ---: |
| 5 seconds | 333 |
| 10 seconds | 667 |
| 15 seconds | 1000 |
| 30 seconds | 2000 |

Start with 300–667 ticks because SFM can run out of memory on large multi-player AGR files. The launcher skips to a 330-tick pre-roll point, lets TF2 rebuild animation history, starts `mirv_agr` on the exact requested tick, stops on the end tick, and quits TF2.

The timestamped project folder beside the demo contains:

- `packets.ndjson`, `packet_index.ndjson`, and the parser JSON outputs;
- `animation_inputs.ndjson`, containing resolved player-state and player-animation-event data for analysis;
- `sfm_import.agr` recorded directly by HLAE from retail TF2;
- `project.json` linking the parsed data and capture range;
- `hlae_capture.json`, generated VDM/CFG files, and `tf2_console.log` for debugging.

The AGR is the animation data used by SFM. HLAE writes the client-computed transforms directly into AGR.

## Capture only

If the demo is already parsed, drag it onto:

```text
Record_Demo_With_HLAE.bat
```

This skips JSON parsing and creates a small capture folder containing `sfm_import.agr` and diagnostics.

## How automation replaces the video steps

The launcher performs the tutorial workflow without the Demo Editor UI:

1. launches `tf_win64.exe` with HLAE's x64 custom loader;
2. executes `mirv_agr enabled 1` before `playdemo`;
3. enables players, weapons, projectiles, camera, invisible entities, and ragdoll persistence;
4. creates a same-name `.vdm` with `SkipAhead` and tick-based `PlayCommands`;
5. starts AGR at 30 FPS on the start tick;
6. stops AGR, restores timing, and quits on the end tick;
7. verifies the `afxGameRecord` header before reporting success.

## Import into SFM

Read [SFM_IMPORT.md](SFM_IMPORT.md). In short: create a dummy camera animation set, right-click it, select **Rig → advancedfx_import_gameRecord**, and choose `sfm_import.agr`.


Do not use its AGR for a final SFM shot unless its animation implementation is repaired and visually validated against HLAE.
