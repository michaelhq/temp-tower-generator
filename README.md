# Temperature Tower

Parametric temperature tower (temperature, stringing, bridging and overhang test), published as a static web app on GitHub Pages.
OpenSCAD runs as WebAssembly directly in the browser; no server, no installation.

**Live:** https://michaelhq.github.io/temp-tower-generator/

Four tower designs, all built entirely in OpenSCAD:
- **Round end tower** (MichaelQ): [Parametric Temp Tower](https://www.printables.com/model/1766234-parametric-temp-tower-temperature-test-stringing-a), rebuilt from the FreeCAD model;
  a remix of the towers by [Extrutim](https://www.printables.com/model/154630-temp-tower-temperature-test-stringing-and-bridging) and [FlorinB](https://www.printables.com/model/1445203-temp-tower-temperature-test-stringing-and-bridging)
- **Bridge tower** (fuchsr): [Customizable All-In-One Temperature and Bridging Tower](https://www.printables.com/model/216967-customizable-all-in-one-temperature-and-bridging-t),
  a parametric version of [Tronnic's All in One tower](https://www.printables.com/model/4667-all-in-one-temperature-bridging-tower-pla-petg-gco)
- **Twin towers** (lorez42): [Configurable Temperature Tower](https://www.printables.com/model/177263-configurable-temperature-tower) (OpenSCAD),
  two hollow towers with a bridge, a straight and a curved overhang; based on
  [Temp Tower PLA,ABS,PETG by stoempie](https://www.thingiverse.com/thing:2493504) and the [tower by DockGuy](https://www.printables.com/model/38895)
- **Hexagonal tower** (after HexCalibr): hexagonal tower with 7 mm blocks and one test per face, rebuilt after
  [HexCalibr by Matteo Beretta](https://www.printables.com/model/1870420-temperature-tower-for-prusaslicer-pla-petg-absasa)

## Features
- Number of levels, highest temperature, step per level and position of the hottest level (bottom or top)
- Filament presets (PLA, PETG, ABS, ASA, TPU, PC) that set a suitable range: PLA 230→200 °C, PETG 260→230 °C,
  ABS/ASA 270→240 °C, PC 300→270 °C, TPU 230→200 °C; 7 levels in 5 °C steps, hottest level at the bottom
  (highest temperatures as in the "fine" towers of [HexCalibr](https://www.printables.com/model/1870420-temperature-tower-for-prusaslicer-pla-petg-absasa)).
  Above 250 °C an all-metal hotend is needed.
- Temperature engraved on each level, material and brand engraved (mirrored) on the bottom of the base plate
- Narrow fonts suitable for small text
- **3MF for PrusaSlicer** with a temperature change (`M104` or `M109`) at the start of each level.
  Open it with *File → Open Project* (or *Open as project* when dropping it); printer and filament settings stay unchanged.
- G-code snippet for *After layer change G-code* as an alternative (other slicers, STL)
- Table of levels, heights and temperatures
- **Open in PrusaSlicer**: uploads the 3MF to Prusa's import service and opens it in the installed PrusaSlicer
  (approach and endpoint taken from [Ghost Studio](https://github.com/gzeus/3D-Ghost-Generator), MIT; the endpoint is not publicly documented by Prusa).
  EasyPrint is not offered: it does not apply the temperature changes stored in the 3MF.
- Shareable links: changed parameters are stored in the URL
- Save and load all settings as a JSON file (unknown or invalid values are ignored, numbers are limited to their range)

## Geometry
All designs stand on a 1 mm base plate. MichaelQ and fuchsr have 10 mm levels (level *n* spans `1 + 10·(n−1)` to `1 + 10·n` mm),
lorez42 6.8 mm levels, the hexagonal tower 7 mm blocks and a 0.6 mm ring on top.
- MichaelQ (`round-end-tower.scad`): rebuilt from the sketches and features of the FreeCAD model (`temp_tower_remix_parametric.FCStd`),
  including the bevels at the slot mouths (the bevel of the top slot is lower, so that it ends flush with the slot)
- fuchsr (`bridge-tower.scad`): adapted OpenSCAD code (v1.9.6)
- lorez42 (`twin-towers.scad`): adapted OpenSCAD code; material moved from the first block to the bottom labels. The hollow blocks are closed
  by the pedestal of the next level, so the model contains closed voids, as in the original.
- Hexagonal (`hexagonal-tower.scad`): rebuilt from the geometry of the HexCalibr 3MF (hollow hexagon with 0.9 mm walls; overhang wedges,
  string ladder, snap flag on a 45° ramp, 22 mm bridge between two fins, see-through hole, seven-segment temperature).
  Changes: variable number of blocks, base plate enlarged by 1.5 mm (room for the engraved labels), no speed override (`M220`)

Each design file stacks its levels, engraves the temperatures and the mirrored material and brand on the bottom
(shared code in `common.scad`). Cones and walls that stand on the level below overlap it by 0.01 mm, so the result is one closed body.

## Use in OpenSCAD (desktop)
Each design file works on its own: open `round-end-tower.scad`, `bridge-tower.scad`, `twin-towers.scad` or `hexagonal-tower.scad`, set the values in the
Customizer and export the STL. Requirements:
- An OpenSCAD development snapshot with the experimental feature **textmetrics** enabled (*Edit → Preferences → Features*).
  The stable release 2021.01 does not have `textmetrics()`.
- The whole folder (at least `common.scad`, `fonts.scad` and the folder `fonts/` next to the design file). `fonts.scad`
  registers the font files with `use <fonts/...>`, so they need not be installed. If a font is not found, OpenSCAD uses
  another font without a warning.
- The STL contains no temperature changes. Add them in the slicer, for example with the G-code snippet from the web page
  (*After layer change G-code*), or use the 3MF from the web page.

`model.scad` is the model of the web page (design selection, filament presets, slicer settings); it also runs in OpenSCAD desktop.

## Files
| File | Purpose |
|---|---|
| `model.scad` | Model of the web page: parameters (Customizer syntax; the comment above a parameter is its description) and design selection |
| `round-end-tower.scad`, `bridge-tower.scad`, `twin-towers.scad`, `hexagonal-tower.scad` | The four designs; each can be used on its own in OpenSCAD |
| `common.scad` | Shared code: temperatures, text fitting, engraved numbers and labels |
| `fonts.scad` | Registers the font files for OpenSCAD desktop (replaced by an empty file in the browser) |
| `fonts/` | Font files with their licenses; `fonts/fonts.json` lists the families and styles |
| `vendor/` | OpenSCAD (WebAssembly), three.js and fflate, see `vendor/README.md` |
| `config.js` | Title, file names, font parameter, filament presets, 3MF temperature codes, level table and G-code snippet |
| `index.html`, `app.js`, `style.css` | User interface, preview (three.js), STL and 3MF export |
| `prusa.js` | Upload to Prusa and hand-off to PrusaSlicer |
| `worker.js` | Loads the engine and renders with `-D name=value` (Manifold backend, `textmetrics` enabled) |
| `scripts/update-vendor.ps1` | Downloads the pinned third-party files into `vendor/` and `fonts/` and checks them against `vendor/SHA256SUMS` |
| `scripts/test-local.ps1` | Local test server (PowerShell 7) |
| `.github/workflows/pages.yml` | Checks `vendor/SHA256SUMS` and publishes on every push to `main` |

## Third-party files
The site loads only files from this repository: no CDN, and nothing is downloaded during the deploy.
OpenSCAD (WebAssembly), three.js, fflate and the fonts are kept unchanged in `vendor/` and `fonts/`; versions, sources and
licenses are listed in `vendor/README.md`. To update them, change the version in `scripts/update-vendor.ps1` and run
`.\scripts\update-vendor.ps1 -WriteHashes`.

## Temperature change in the 3MF
The 3MF contains `Metadata/Prusa_Slicer_custom_gcode_per_print_z.xml` with one custom G-code per level at
`print_z = level bottom + 0.01 mm`. PrusaSlicer inserts it before the first layer whose top is at or above that height,
i.e. the first layer of the level. An empty `Metadata/Slic3r_PE.config` marks the file as a project; without it
PrusaSlicer imports the geometry only and ignores the custom G-codes.

## Local testing (Windows, PowerShell 7)
Run from the project folder:

    .\scripts\test-local.ps1         # http://localhost:8000 (Ctrl+C to stop)

`test-local.ps1` serves the files without caching, so a browser reload shows your latest changes. No Python needed.

## Licenses
All four tower designs are modified versions of the originals listed below. The generated STL/3MF files are adaptations
and fall under the license of the design they were made with.

- Generator code (HTML, JavaScript, CSS, scripts, `model.scad`, `common.scad`, `fonts.scad`): MIT License (see `LICENSE`)
- `hexagonal-tower.scad` and the hexagonal towers: [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), modified version of
  [HexCalibr by Matteo Beretta](https://www.printables.com/model/1870420-temperature-tower-for-prusaslicer-pla-petg-absasa).
  The HexCalibr name and logo are not covered by the license; this modified version is called "Hexagonal".
  Changes: rebuilt in OpenSCAD, variable number of blocks, 1 mm base plate, generated temperature, material and brand labels.
- `round-end-tower.scad`, `bridge-tower.scad`, `twin-towers.scad` and the towers made with them: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)
  - MichaelQ design (Round end tower): [Parametric Temp Tower](https://www.printables.com/model/1766234-parametric-temp-tower-temperature-test-stringing-a) by MichaelQ, remix of
    [Temp Tower](https://www.printables.com/model/154630-temp-tower-temperature-test-stringing-and-bridging) by Extrutim and
    [Temp Tower (8 Levels) FIXED](https://www.printables.com/model/1445203-temp-tower-temperature-test-stringing-and-bridging) by FlorinB (all CC BY-NC-SA 4.0).
    Note from Extrutim: no commercial use; selling the files or printed models is not allowed.
    Changes: rebuilt in OpenSCAD from the FreeCAD model, variable number of levels, generated temperatures, material and brand on the base plate.
  - fuchsr design (Bridge tower): [Customizable All-In-One Temperature and Bridging Tower](https://www.printables.com/model/216967-customizable-all-in-one-temperature-and-bridging-t) v1.9.6 by Rainer Fuchs (CC BY-NC-SA 4.0).
    Changes: code adapted, 35°/45° overhang labels removed, temperature numbers resized and centred per level, material and brand on the base plate.
  - lorez42 design (Twin towers): [Configurable Temperature Tower](https://www.printables.com/model/177263-configurable-temperature-tower) by lorez42 (CC BY-NC-SA 4.0),
    based on [Temp Tower PLA,ABS,PETG](https://www.thingiverse.com/thing:2493504) by stoempie and the [tower by DockGuy](https://www.printables.com/model/38895).
    Changes: code adapted, variable number of levels, material and brand on the base plate.
- OpenSCAD (WebAssembly build in `vendor/openscad/`): GPL-2.0-or-later; source code: see `vendor/README.md`
- three.js, fflate (`vendor/`): MIT
- Fonts (`fonts/`): Liberation Sans from the OpenSCAD Playground, all others from [Google Fonts](https://github.com/google/fonts), SIL Open Font License 1.1; the license of each font is in `fonts/`
