// Bridge tower (fuchsr) - temperature tower with bridges, overhangs and test cutouts
// "Customizable All-In-One Temperature and Bridging Tower" v1.9.6 by Rainer Fuchs (fuchsr),
// https://www.printables.com/model/216967 - CC BY-NC-SA 4.0
// Modified version: OpenSCAD code adapted, 35/45 degree labels removed, temperature numbers resized and centred
// per level, material and brand on the base plate.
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
// Depth of the temperature numbers in mm (at most 1 mm)
temp_text_depth = 0.4; // [0.2:0.1:1]
// Size of material and brand text in percent of the design's default
label_text_size = 100; // [50:5:150]
// Depth of material and brand text in mm (engraved into the bottom, mirrored)
label_text_depth = 0.4; // [0.2:0.1:0.8]

with_settings() color("#F07D1E") fuchsr_tower();

/* [Hidden] */
fu_level_h = 10;                              // height of one level
fu_num = [14.5, 5, 5, 5, 16, 1];              // temperature number, see temp_number() in common.scad
fu_lab = [0, 6, 80];                          // material and brand, see base_labels()

module fuchsr_tower() {
  difference() {
    union() {
      fuchsr_base();
      for (i = [0 : $levels - 1]) translate([0, 0, base_h + i * fu_level_h]) fuchsr_tier(i);
    }
    base_labels(fu_lab);
  }
}

// ---------- fuchsr (adapted from "Customizable Temp Tower" v1.9.6 by Rainer Fuchs, CC BY-NC-SA 4.0) ----------
// Changes: filament type and brand moved to the engraved bottom labels, temperature numbers via temp_number()
// (5 mm, centred on the level), no 35/45 degree labels,
// no console G-code output (the generator writes the temperature changes into the 3MF).
gBaseLength = 89.3; gBaseWidth = 20; gBaseFillet = 4;
gTierLength = 79; gTierWidth = 10; gTierHeight = fu_level_h;
_min = 0.01;

module fuchsr_base() {
  translate([-gBaseLength / 2, -gBaseWidth / 2, 0]) linear_extrude(base_h) hull() {
    for (p = [[gBaseFillet, gBaseFillet], [gBaseLength - gBaseFillet, gBaseFillet],
              [gBaseFillet, gBaseWidth - gBaseFillet], [gBaseLength - gBaseFillet, gBaseWidth - gBaseFillet]])
      translate(p) circle(r = gBaseFillet);
  }
}

module fuchsr_tier(tier) {
  l45degX = 10; l35degX = 14.281;
  lCenterCutoutLen = 30; lCenterCutoutHeight = 9; lCenterCutoutOffset = 15;
  lConeHeight = 5; lSmConeDiam = 3; lSmConeOffset = 5; lLgConeDiam = 5; lLgConeOffset = 25;
  lHoleDiam = 3; l45HoleOffset = 3.671; l35HoleOffset = 75; lHorizHoleLen = 5;

  difference() {
    translate([-gTierLength / 2, -gTierWidth / 2, 0]) union() {
      difference() {
        cube([gTierLength, gTierWidth, gTierHeight]);
        // 45 degrees overhang
        translate([-_min, gTierWidth + _min, -_min]) rotate([90, 0, 0]) linear_extrude(gTierWidth + 2 * _min)
          polygon([[0, 0], [l45degX + 2 * _min, 0], [0, gTierHeight + 2 * _min]]);
        // 35 degrees overhang
        translate([gTierLength - l35degX - _min, gTierWidth + _min, -_min]) rotate([90, 0, 0]) linear_extrude(gTierWidth + 2 * _min)
          polygon([[0, 0], [l35degX + 2 * _min, 0], [l35degX + 2 * _min, gTierHeight + 2 * _min]]);
        // central cutout (bridge)
        translate([lCenterCutoutOffset, -_min, -_min]) cube([lCenterCutoutLen, gTierWidth + 2 * _min, lCenterCutoutHeight + _min]);
        // vertical holes on the overhangs
        translate([l45HoleOffset, gTierWidth / 2, gTierHeight / 4]) cylinder(h = gTierHeight, r = lHoleDiam / 2);
        translate([l35HoleOffset, gTierWidth / 2, gTierHeight / 4]) cylinder(h = gTierHeight, r = lHoleDiam / 2);
        fuchsr_test_cutouts();
        // horizontal hole in the test cutout
        translate([lCenterCutoutOffset + lCenterCutoutLen - _min, gTierWidth / 2, gTierHeight / 2]) rotate([0, 90, 0])
          cylinder(h = lHorizHoleLen, r = lHoleDiam / 2);
      }
      fuchsr_test_protrusions();
      // cones (they stand on the level below; ov makes them overlap it)
      translate([lCenterCutoutOffset + lSmConeOffset, gTierWidth / 2, -ov]) cylinder(h = lConeHeight + ov, r1 = lSmConeDiam / 2, r2 = 0);
      translate([lCenterCutoutOffset + lLgConeOffset, gTierWidth / 2, -ov]) cylinder(h = lConeHeight + ov, r1 = lLgConeDiam / 2, r2 = 0);
    }
    temp_number(tier, fu_num, 1);
  }
}

module fuchsr_test_cutouts() {
  translate([47, 8, 0.3]) rotate([90, 0, 0]) linear_extrude(8 + _min)
    translate([6, 1.7, 0]) difference() {
      union() { circle(r = 6); square([10, 6]); }
      translate([0, -6, 0]) square(12, center = true);
      translate([10, 5, 0]) difference() { circle(r = 4); translate([0, 4, 0]) square(8, center = true); }
    }
}

module fuchsr_test_protrusions() {
  translate([47, _min, 0.3]) rotate([90, 0, 0]) linear_extrude(0.5 + _min) square([16, 0.7]);
}
