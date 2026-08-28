# TF2 Demo to SFM GUI

Run `Build_GUI_And_Parser.bat` once. After that, open only
`TF2_STV_SFM_GUI.exe`.

## First-run setup gate

The application opens on **Setup** and does not expose the demo page until
all checks pass:

- a valid `HLAE.exe` has been selected;
- the Team Fortress 2 folder containing `tf_win64.exe` has been selected;
- the SourceFilmmaker folder containing `game\usermod\gameinfo.txt` has been selected;
- the AdvancedFX SFM game-record rig is installed;
- the selected live TF2 `tf` folder is mounted for current textures/content;
- the incompatible local `tf_fix` search path is **not** enabled in SFM.

Current TF2 content is still required for maps such as `koth_product` to render
their textures correctly. The GUI mounts the already selected live TF2 `tf`
folder using the previously working search-path method; it does not copy or
overwrite TF2 files. Older builds also mounted an extracted `game\tf_fix`
folder. If detected, the GUI backs up `gameinfo.txt`, removes only that legacy
line, and retains the folder. Each edit has its own timestamped backup.
**Continue** appears after the content, compatibility, paths, and rig checks pass.
When setup passes, the app automatically switches to the only visible page,
**Demo clips**.

Use **Change setup paths...** on the Demo clips page whenever HLAE, TF2, or
SFM moves. It reopens the setup path selectors and checks the newly selected
installation before returning to Demo clips.

If an older bundle already enabled `tf_fix`, close SFM and run
`Disable_TF_Fix_In_SFM.bat`. It creates a timestamped `gameinfo.txt` backup and
removes only that search-path line; it does not move or delete maps.

`Mount_Live_TF2_Content_For_SFM.bat` remains available as the manual equivalent
of the GUI's texture/content setup. Its path comparison is slash-normalized so
running it again cannot add a duplicate mount line.

## Prepare a map

After the TF2 and SFM folders pass setup, use **Prepare map for SFM...** on the
Demo clips page, or drag one `.bsp`/`.bsp.bz2` file onto that page. The preparer
works on a copy and installs only that selected map into
`SFM\game\usermod\maps`. It does not scan or copy any other map. If a loose
`.nav` with the same map name exists there, it removes only that matching file
because old SFM cannot load current TF2 navigation data.

## Batch clips

On **2. Demo clips**, browse for or drag in a `.dem`. Select **Auto detect**, **SourceTV (STV)**, or **POV** beside the demo path. Auto only selects STV when the demo header or parsed metadata has a SourceTV marker; otherwise it uses the safe POV fallback and logs that decision. Select the explicit mode whenever you know it. Then select the **Output
location** where you want the batch saved. Every run creates a new timestamped
batch folder there, so existing batches are not overwritten. Enter a start tick and
click **+ Add clip**. The GUI automatically creates an end tick 667 ticks
later: a fixed 10-second range. Repeat for each moment you want to capture.

**Create SFM clip project(s)** parses the demo one time into
`parsed_demo_data`, then launches retail TF2 and HLAE only once. For POV demos, the export only includes entities/state that TF2 actually replays; it does not fabricate missing players. One generated
VDM starts and stops a separate AGR recording for every queued range, seeks
toward the next range, and closes TF2 after the final clip.
Every clip has its own folder under `clips` and its own `sfm_import.agr` for
SFM import. The progress bar advances when each stop marker appears in TF2's
live console. Clip ranges may not overlap because HLAE has one active AGR
recorder in the shared TF2 session.

The TF2 worker remains demo-only: `-insecure`, LAN mode, and `playdemo`; it
never generates a server-connect or matchmaking command.

The TF2 worker uses a 960×540 windowed client because HLAE AGR needs the actual
retail TF2 client animation/render loop. It is not a fully headless server
process. The GUI stops following the worker as soon as its TF2 process exits or
crashes.

The HLAE launcher and process-monitoring path retains the known-working behavior
from v0.5.11, with multi-clip VDM generation added. It rejects any missing,
undersized, or invalid-header AGR. Console output is batched and capped
by the GUI so a noisy client cannot flood and lock the window. Cancel terminates
the active wrapper together with its HLAE and TF2 child-process tree.
