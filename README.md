# TF2 Demo to SFM Pipeline

Windows tools for turning Team Fortress 2 SourceTV or POV demos into SFM-ready clips.

The pipeline parses the demo once, captures final client animation through retail
TF2 and HLAE, and writes one importable `.agr` file per selected clip. It also
includes a guarded SFM map preparer, the working live-TF2 texture mount, and
recovery for the legacy `tf_fix` search path used by older bundles.

## Start here

1. Run `Build_GUI_And_Parser.bat`.
2. Open `TF2_STV_SFM_GUI.exe`.
3. Complete the HLAE, TF2, and SFM setup checks.
4. Choose Auto detect, SourceTV (STV), or POV, then add one or more non-overlapping ten-second clips and create the SFM projects.

See [GUI_README.md](GUI_README.md) for the guided workflow and
[SFM_IMPORT.md](SFM_IMPORT.md) for importing the resulting AGR files.

## Safety

The retail capture worker launches TF2 with `-insecure`, LAN mode, and
`playdemo`. It does not issue remote server-connect or matchmaking commands.

## Repository layout

- `parser/` — bundled demo parser and export-binary source.
- `tools/` — HLAE, SFM-content, setup, and project-finalization scripts.
- `gui/` — Windows Forms setup and clip-capture application.

## Demo modes

The capture worker always uses **retail TF2 + HLAE** to write the importable AGR; no Source SDK 2013 playback/exporter is part of this repository.

- **Auto detect** checks the demo header and parsed metadata for a reliable SourceTV marker. If none is present, it safely treats the demo as **POV** and tells you in the capture log.
- **SourceTV (STV)** and **POV** manually override Auto when you already know the demo type.
- POV capture records only the state the client actually replays. It does not synthesize off-screen players or unavailable animation state. The selected/resolved mode and scope are saved in `hlae_capture.json` and `project.json`.
