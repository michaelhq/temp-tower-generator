// Parametric temperature tower (temperature test, stringing, bridging, overhangs)
//
// Generator model: parameters for the web page and selection of the design. Each design is in its own file,
// which can also be opened on its own in OpenSCAD (desktop):
//  - round-end-tower.scad: after "Parametric Temp Tower" by MichaelQ - CC BY-NC-SA 4.0
//  - bridge-tower.scad:    after "Customizable All-In-One Temperature and Bridging Tower" by fuchsr - CC BY-NC-SA 4.0
//  - twin-towers.scad:     after "Configurable Temperature Tower" by lorez42 - CC BY-NC-SA 4.0
//  - hexagonal-tower.scad: after "HexCalibr" by Matteo Beretta - CC BY-SA 4.0
// Shared code: common.scad; fonts for OpenSCAD desktop: fonts.scad and the folder fonts/.
// This file and common.scad: MIT. A generated tower has the license of its design file.

include <fonts.scad>
include <common.scad>
use <round-end-tower.scad>
use <bridge-tower.scad>
use <twin-towers.scad>
use <hexagonal-tower.scad>

/* [Tower] */
// Tower design (authors and licenses: see the page footer)
tower_model = "michaelq"; // [michaelq:Round end tower, fuchsr:Bridge tower, lorez:Twin towers, hex:Hexagonal tower]
// Filament type: sets a suitable temperature range (highest temperature, step, levels) and the material label
filament = "PETG"; // [PLA, PETG, ABS, ASA, TPU, PC, custom]
// Number of levels (one temperature per level; 10 mm each, 6.8 mm for lorez42, 7 mm for the hexagonal tower)
levels = 7; // [2:1:15]
// Highest temperature in °C
temp_high = 260; // [150:1:320]
// Temperature difference between two levels in °C
temp_step = 5; // [1:1:20]
// Position of the hottest level. Bottom (hot to cold) avoids clogging when the lowest temperature is too cold
hottest = "bottom"; // [bottom, top]

/* [Labels] */
// Material name, engraved on the bottom of the base plate
material = "PETG";
// Brand name, engraved on the bottom of the base plate
brand = "Prusament";

/* [Font] */
// Font for all texts. Narrow fonts fit best
font_family = "PT Sans Narrow"; // [Anton, Asap Condensed, Barlow, Barlow Condensed, Barlow Semi Condensed, Bebas Neue, Encode Sans Condensed, Fira Sans, Fira Sans Condensed, Fira Sans Extra Condensed, IBM Plex Sans Condensed, Liberation Sans, PT Sans Narrow, Saira Condensed, Saira Extra Condensed]
// Font style (only the styles of the selected font are offered)
font_style = "bold"; // [regular, bold]
// Hexagonal tower only: style of the temperature numbers. Segments = seven-segment digits as in the original
hex_digits = "font"; // [font, segments]
// Size of the temperature numbers in percent of the design's default
temp_text_size = 100; // [50:5:150]
// Depth of the temperature numbers in mm
temp_text_depth = 0.4; // [0.2:0.1:1]
// Size of material and brand text in percent of the design's default
label_text_size = 100; // [50:5:150]
// Depth of material and brand text in mm (engraved into the bottom, mirrored)
label_text_depth = 0.4; // [0.2:0.1:0.8]

/* [Slicer] */
// Temperature command written to the 3MF for each level. M104 = set and continue, M109 = set and wait
gcode_command = "M104"; // [M104, M109]

/* [Colors] */
// Preview color
tower_color = "#F07D1E"; // color

/* [Hidden] */
part = "all";

with_settings() {
  echo(str("TEMPS=", temps()));
  color(tower_color)
    if (tower_model == "fuchsr") fuchsr_tower();
    else if (tower_model == "lorez") lorez_tower();
    else if (tower_model == "hex") hex_tower(hex_digits);
    else michaelq_tower();
}
