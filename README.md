# WWMI Bone Grab

**English** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

[Download the installer](https://github.com/levox00/WWMI-BoneGrab/releases/latest/download/WWMI_Setup.py) · [Releases & checksums](https://github.com/levox00/WWMI-BoneGrab/releases/latest) · [Report a problem](https://github.com/levox00/WWMI-BoneGrab/issues)

Hold **Alt + F** and drag a visible strand of hair, fingertip or sleeve on a compatible *Wuthering Waves* skin. Bone Grab uses the skin’s weights to pick a joint. Two optional switches let the rest of the chain follow.

<p align="center"><img src="docs/f7.png" width="520" alt="F7 panel with the ChestMotion slider and two experimental Bone Grab switches"></p>

*The preview shows both switches enabled. They start off after a reload.*

## Camera controls and limb reach in 0.14.0

Try a side view. Hold **Alt + F** and drag a foot sideways with the left mouse button. By default, the drag follows the camera. Enable **Bend parent chain** in **F7** to bend the knee or elbow while keeping the hip or shoulder anchored. The estimated joint lengths determine how far the limb can reach. Hair and single joints keep their safety limit.

If camera data is unavailable, movement pauses. Press **R** while holding **Alt + F** to try a manual axis. **F10** returns to camera mode and resets both switches.

**Upgrading from 0.13.0?** Run the new installer, scan your original skin folder, review the changes and select **Apply patch**. Existing 0.13 skin hooks and chain tables are compatible. Avoid overwriting your local `Chains13.buf` and `BoneMap.buf` with the empty tables in the manual ZIP.

## Start here

Use Windows, XXMI Launcher with WWMI already set up, a compatible WWMI skin and Python 3.10 or newer with Tkinter. The installer uses only the Python standard library. The interface is in English.

1. Download **[WWMI_Setup.py](https://github.com/levox00/WWMI-BoneGrab/releases/latest/download/WWMI_Setup.py)** and open it with Python. This one file includes the runtime.
2. Check **WWMI Mods**. It should point to the `Mods` folder inside WWMI. For **Skin folder**, choose the original skin directory or its parent to scan multiple skins. With IMM, choose the original archive tree. Linked folders are skipped.
3. Choose **Bone Grab** for dragging, or **Patch all** to include compatible Chest Motion profiles. Click **Scan**. Review the list before choosing **Apply patch**. To limit changes to one skin, choose only its folder.
4. Enable the skin and ChestMotion in your mod manager if necessary. Press **F10** by itself in game to reload WWMI.
5. Press **F7**, enable both experimental switches, then close the panel. Hold **Alt + F** and drag with the left mouse button. Release the mouse first to let the pose settle.

### Try a single strand

Start with a short sideways drag near the middle of a clearly visible strand. **Move child bones** carries the tip. **Bend parent chain** bends the portion toward the scalp. With both off you move just the selected joint. When both are on, recognized facial controls can move together with the head.

| Control | Action |
| --- | --- |
| Hold **Alt + F** + left drag | Pick and drag a bone |
| **R** while holding **Alt + F** | Cycle through +X, +Y, −X, −Y and back to camera mode |
| Hold **Alt + V** + left drag | Use the surface grab tool |
| **F7** | Open or close the controls and live graph |
| **Ctrl + F7** | Pin or unpin the graph |
| **F10** | Reload WWMI and reset the experimental switches |

The slider adjusts ChestMotion from **0× to 3×**. At **1×** it preserves the original motion. It does not change drag distance.

## Scan results and limitations

- **+ head** means the patcher found a likely head anchor. It uses shared weights, triangle edges and mesh sections to follow long strands past shoulder height. The arm and leg solver aims to stop at the shoulder or hip.
- **Single only** means a reliable chain could not be inferred. For **Missing / invalid mesh**, check whether the INI can find its buffer files. After replacing a mesh on a prepared skin, run **Rebuild chains**.
- A skin can support dragging without a matching Chest Motion profile. The graph measures ChestMotion. A quiet graph alone does not indicate a failed grab.
- Bone Grab changes the rendered pose. It cannot drive the game’s internal physics or collisions. Separate bone palettes, hidden surfaces and overlapping strands can produce incomplete or incorrect selections. Try a different angle or turn the switches off.

## Backups and recovery

The first scan saves INIs under `%LOCALAPPDATA%\PullGrab\Backups`. Later scans add new files. A first-seen copy can already be patched. The tool uses verified backup history to identify originals.

- **Revert → Restore vanilla INIs** restores verified skin INIs in the selected folder. Missing files and unrecognized edits are skipped.
- **Revert → Restore selected** rolls back one dated change at its original paths. Review the destination first. The tool backs up current files before replacing them.
- Keep your own copy of the complete mod. These backups cover INIs and managed chain-table changes. They do not include meshes or textures. Restoring a skin leaves the shared runtime installed.

## Manual runtime and source

The optional **[runtime ZIP](https://github.com/levox00/WWMI-BoneGrab/releases/download/v0.14.0/WWMI-BoneGrab-v0.14.0.zip)** contains `BoneGrab`, `PullAndGrab` and `00_ChestMotion`. For a clean manual install, extract these folders directly into `WWMI/Mods`. Avoid duplicate installations, especially when using IMM. New skins still need the patcher. The public tables start empty and the patcher builds chains locally.

The repository includes the [mod files](mod/), the [standalone patcher](WWMI_Setup.py) and [build script](build.py). Run `python build.py` from the repository root to produce the installer, runtime ZIP and SHA-256 checksums in `dist/`. Use `python build.py --refresh` after editing the runtime to refresh the embedded copy. Run `python tests/smoke.py` to check the package and backup logic in a temporary directory.

Unofficial, experimental project. No game files or third-party skins are included. Please check the rules that apply to your game and account. When reporting an issue, include the version, scan status and steps to reproduce it. Remove personal paths and private mod files.
