// Twin towers (lorez) - two hollow towers with a bridge and two overhangs per level
// "Configurable Temperature Tower" by lorez42, https://www.printables.com/model/177263 - CC BY-NC-SA 4.0
// (based on "Temp Tower PLA,ABS,PETG" by stoempie, https://www.thingiverse.com/thing:2493504, and the tower by
// DockGuy, https://www.printables.com/model/38895).
// Modified version: OpenSCAD code adapted, variable number of levels, material and brand on the base plate.
// This file: CC BY-NC-SA 4.0 - no commercial use.
//
// Use in OpenSCAD (desktop): open this file; the Customizer shows its parameters. Needs a development snapshot
// with the experimental feature "textmetrics" enabled (Edit > Preferences > Features), and the folder fonts/
// next to this file. The temperature changes per level are not in the STL: add them in the slicer (see README.md).
// The generator (model.scad) loads this file with use <...>: then only the modules are used, not the parameters
// and not the tower at the end of the parameter section.

include <fonts.scad>
include <common.scad>

/* [Tower] */
// Number of levels (one temperature per level)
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
// Font for all texts (the fonts in the fonts folder are registered by fonts.scad)
font_family = "PT Sans Narrow"; // [Anton, Asap Condensed, Barlow, Barlow Condensed, Barlow Semi Condensed, Bebas Neue, Encode Sans Condensed, Fira Sans, Fira Sans Condensed, Fira Sans Extra Condensed, IBM Plex Sans Condensed, Liberation Sans, PT Sans Narrow, Saira Condensed, Saira Extra Condensed]
// Font style (Anton and Bebas Neue have regular only)
font_style = "bold"; // [regular, bold]
// Size of the temperature numbers in percent of the design's default
temp_text_size = 100; // [50:5:150]
// Depth of the temperature numbers in mm (at most 0.6 mm)
temp_text_depth = 0.4; // [0.2:0.1:0.6]
// Size of material and brand text in percent of the design's default
label_text_size = 100; // [50:5:150]
// Depth of material and brand text in mm (engraved into the bottom, mirrored)
label_text_depth = 0.4; // [0.2:0.1:0.8]

with_settings() color("#F07D1E") lorez_tower();

/* [Hidden] */
lz_level_h = 6.8;                             // height of one level
lz_num = [-15, -5, 3.8, 4, 9, -1];            // temperature number, see temp_number() in common.scad
lz_lab = [0, 3, 36];                          // material and brand, see base_labels()

module lorez_tower() {
  difference() {
    union() {
      lorez_base();
      for (i = [0 : $levels - 1]) translate([0, 0, base_h + i * lz_level_h]) difference() {
        lorez_level(i);
        temp_number(i, lz_num, 0.6);            // 1 mm walls
      }
    }
    base_labels(lz_lab);
  }
}

// ---------- lorez (adapted from "Configurable Temperature Tower" by lorez42, CC BY-NC-SA 4.0) ----------
// Changes: number of levels and temperatures from the generator, temperature numbers via temp_number(),
// material on the engraved bottom labels instead of the first right block, 1 mm base plate.
// Unused parameters of the original (overhangL/R, overhangZTop, bridgeL/R) are left out.
lz_base = [40, 10];            // base plate
lz_pedestal = [9.2, 9.2, 0.8]; // pedestal under each block
lz_block = [10, 10, 6];        // hollow block, 1 mm walls
lz_overhang = [4, 3, 4.6];     // overhangs under the bridge: length, width, height
lz_bridge_t = 0.6;             // bridge thickness
lz_x = lz_base[0] / 2 - lz_block[0] / 2;    // tower centres at x = -15 / 15

module lorez_base() { translate([-lz_base[0] / 2, -lz_base[1] / 2, 0]) cube([lz_base[0], lz_base[1], base_h]); }

module lorez_level(i) {
  top = lz_pedestal[2] + lz_block[2];
  for (x = [-lz_x, lz_x]) translate([x, 0, 0]) {
    translate([0, 0, lz_pedestal[2] / 2]) cube(lz_pedestal, center = true);
    difference() {
      translate([0, 0, lz_pedestal[2] + lz_block[2] / 2]) cube(lz_block, center = true);
      translate([0, 0, lz_pedestal[2] + lz_block[2] / 2]) cube([lz_block[0] - 2, lz_block[1] - 2, lz_block[2] + 1], center = true);
    }
  }
  pts = [[0, 0], [0, -lz_overhang[2]], [lz_overhang[0], 0]];
  // straight overhang on the inner side of the left tower
  translate([-lz_x + lz_block[0] / 2, lz_overhang[1] / 2, top]) rotate([90, 0, 0]) linear_extrude(lz_overhang[1]) polygon(pts);
  // curved overhang on the inner side of the right tower
  difference() {
    translate([lz_x - lz_block[0] / 2, -lz_overhang[1] / 2, top]) rotate([90, 0, 180]) linear_extrude(lz_overhang[1]) polygon(pts);
    r = lz_overhang[0];
    // centre moved 0.05 mm away from the block: in the original the circle touches the block face exactly
    // at the tip of the wedge, which leaves a zero-thickness edge
    translate([lz_x - lz_block[0] / 2 - r - 0.05, lz_overhang[1], top - r - lz_bridge_t]) rotate([90, 0, 0])
      cylinder(h = 2 * lz_overhang[1], r = r, $fn = 20);
  }
  // bridge
  translate([0, 0, top - lz_bridge_t / 2]) cube([lz_base[0] - 2 * lz_block[0], lz_overhang[1], lz_bridge_t], center = true);
}
