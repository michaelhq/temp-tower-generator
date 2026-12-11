# Third-party files

The generator uses only files from this repository. These files are copied unchanged from the sources below by
`scripts/update-vendor.ps1`, which also checks them against `SHA256SUMS` (the deploy workflow checks them again).

| Folder | Source | License |
|---|---|---|
| `openscad/` | `openscad.js` and `openscad.wasm` from the npm package [openscad-playground](https://www.npmjs.com/package/openscad-playground) 2.4.0: OpenSCAD 2025.03.25 (git `ce5039f8a`) compiled to WebAssembly | GPL-2.0-or-later, see `openscad/COPYING` |
| `three/` | `build/three.module.js` and three addons (`OrbitControls`, `STLLoader`, `RoomEnvironment`) from the npm package [three](https://www.npmjs.com/package/three) 0.170.0 | MIT, see `three/LICENSE` |
| `fflate/` | `esm/browser.js` from the npm package [fflate](https://www.npmjs.com/package/fflate) 0.8.2 | MIT, see `fflate/LICENSE` |
| `../fonts/` | font files from [github.com/google/fonts](https://github.com/google/fonts) (commit `0971bed9eb`); `fonts.conf` and Liberation Sans from openscad-playground 2.4.0 | SIL Open Font License 1.1, see the `*-OFL.txt` files and `LICENSE-Liberation-Noto.txt` |

## Source code of OpenSCAD

`openscad/openscad.wasm` is a binary build of OpenSCAD. Its source code:

- OpenSCAD: <https://github.com/openscad/openscad/tree/ce5039f8a> (license in `COPYING` of that tree)
- WebAssembly build (scripts and patches): <https://github.com/openscad/openscad-playground>

## Updating

Change the version in `scripts/update-vendor.ps1`, run `.\scripts\update-vendor.ps1 -WriteHashes`, test the
generator and commit the changed files together with `SHA256SUMS`.
