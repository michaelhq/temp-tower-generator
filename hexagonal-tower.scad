// Hexagonal temperature tower block, rebuilt in OpenSCAD after
// "HexCalibr" by Matteo Beretta - https://www.printables.com/model/1870420 - CC BY-SA 4.0
// Modified version (OpenSCAD rebuild, variable number of blocks, 1 mm base plate, generated labels).
// The HexCalibr name and logo are not covered by the license; this design is called "Hexagonal" here.
// This file: CC BY-SA 4.0.
//
// Use in OpenSCAD (desktop): open this file; the Customizer shows its parameters. Needs a development snapshot
// with the experimental feature "textmetrics" enabled (Edit > Preferences > Features), and the folder fonts/
// next to this file. The temperature changes per level are not in the STL: add them in the slicer (see README.md).
// The generator (model.scad) loads this file with use <...>: then only the modules are used, not the parameters
// and not the tower at the end of the parameter section.
//
// Block coordinates: hexagon centred on the origin (circumradius 13 mm, vertex on +x), z 0 .. 7.
// One feature group per face / corner:
//   face  30 deg: four overhang wedges (56, 66, 76 and 80 deg from vertical)
//   corner 120 deg: string ladder - two posts, joined to the tower by a 1 mm strip at the bottom of each block
//   face 150 deg: 45 deg ramp carrying a 0.45 mm snap flag (layer adhesion)
//   corners 180/240 deg: two fins with a 22 mm bridge near the top of each block, see-through hole in a fin
//   face 270 deg: engraved temperature (seven-segment digits, or the generator's font)
//   faces 90 and 330 deg: smooth faces
// The blocks are hollow (0.9 mm walls); the base plate is solid.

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
// Style of the temperature numbers. Segments = seven-segment digits as in the original
hex_digits = "font"; // [font, segments]
// Size of the temperature numbers in percent of the design's default
temp_text_size = 100; // [50:5:150]
// Depth of the temperature numbers in mm (at most 1 mm)
temp_text_depth = 0.4; // [0.2:0.1:1]
// Size of material and brand text in percent of the design's default
label_text_size = 100; // [50:5:150]
// Depth of material and brand text in mm (engraved into the bottom, mirrored)
label_text_depth = 0.4; // [0.2:0.1:0.8]

with_settings() color("#F07D1E") hex_tower(hex_digits);

/* [Hidden] */
hx_num = [0, -13 * cos(30), 3.8, 5, 10.5, -1];   // temperature number, see temp_number() in common.scad (13 = hex_r)
hx_lab = [0, 4, 20];                             // material and brand, see base_labels()

// digits: "font" (generator font) or "segments" (seven-segment digits)
module hex_tower(digits = "font") {
  difference() {
    union() {
      linear_extrude(base_h) hex_base_2d();
      for (i = [0 : $levels - 1]) translate([0, 0, base_h + i * hex_h]) difference() {
        hex_block(temp_of(i), min($temp_text_depth, 1), number = digits == "segments");
        if (digits != "segments") temp_number(i, hx_num, 1);   // label wall is 1.8 mm thick
      }
      translate([0, 0, base_h + $levels * hex_h]) linear_extrude(hex_cap_h) hex_ring_2d();
    }
    base_labels(hx_lab);
  }
}

hex_r = 13;          // circumradius
hex_h = 7;           // block height

function hex_v(i) = hex_r * [cos(60 * i), sin(60 * i)];
module hex_2d() { polygon([for (i = [0 : 5]) hex_v(i)]); }
// the blocks are hollow: 0.9 mm walls, 1.8 mm on the label face (270 deg)
hex_wall = 0.9;
hex_wall_label = 1.8;
module hex_ring_2d() {
  difference() {
    hex_2d();
    intersection() {
      offset(delta = -hex_wall) hex_2d();
      translate([-hex_r, -hex_r * cos(30) + hex_wall_label]) square([2 * hex_r, 2 * hex_r]);
    }
  }
}

// prism from a 2D shape between z0 and z1
module zprism(z0, z1) { translate([0, 0, z0]) linear_extrude(z1 - z0) children(); }

// --- overhang wedges on the 30 deg face (from vertex 0 towards vertex 1) ---
hx_wedge_s = [0.8, 3.9, 7.0, 10.1];                // start along the face (mm from vertex 0)
hx_wedge_top = [4.501, 3.332, 2.340, 1.882];        // top height; the underside rises from z 1.0 at the face
hx_wedge_w = 2.3;                                    // width along the face
hx_wedge_d = 5.0;                                    // depth (outwards from the face; starts 0.2 mm inside)
hx_wedge_z0 = 1.0;
module hx_wedges() {
  a = hex_v(0); t = (hex_v(1) - hex_v(0)) / norm(hex_v(1) - hex_v(0)); n = [cos(30), sin(30)];
  for (k = [0 : 3]) {
    p = a + hx_wedge_s[k] * t;
    // cross-section in (outwards, z): (0, z0) - (0, top) - (d, top), extruded along the face
    multmatrix([[n[0], t[0], 0, p[0]], [n[1], t[1], 0, p[1]], [0, 0, 1, 0]])
      rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(hx_wedge_w)
        polygon([[-0.2, hx_wedge_z0], [-0.2, hx_wedge_top[k]], [hx_wedge_d, hx_wedge_top[k]]]);
  }
}

// --- string ladder at the 120 deg corner ---
hx_post_t = [4.5, 10.3];      // post positions along the corner direction (mm from the corner)
hx_post_r = 0.9238;           // hexagonal posts, 1.6 mm across flats
hx_strip = [-0.5, 11.1, 1.602, 1.0]; // strip: from, to (along the corner direction), width (1.6 + 0.002, so that the
                                     // post corners do not lie exactly on its edges), height
module hx_ladder(z0, z1) {
  c = hex_v(2); d = [cos(120), sin(120)];
  for (t = hx_post_t) translate([c[0] + t * d[0], c[1] + t * d[1], 0]) zprism(z0, z1) rotate(90) circle(r = hx_post_r, $fn = 6);
  zprism(z0, hx_strip[3]) hx_bar_2d(c, d, hx_strip[0], hx_strip[1], hx_strip[2]);
}
// bar along direction d from point c, from t0 to t1, width w
module hx_bar_2d(c, d, t0, t1, w) {
  nn = [-d[1], d[0]] * w / 2;
  polygon([c + t0 * d - nn, c + t1 * d - nn, c + t1 * d + nn, c + t0 * d + nn]);
}

// --- 45 deg ramp with snap flag on the 150 deg face ---
hx_ramp = [1.0, 12.0, 3.4, -0.6, 2.8];      // along the face from vertex 3: start, end; depth (starts 0.2 mm inside); z bottom, z top
hx_flag = [3.175, 0.45, 2.6, 7.0, 2.5, 10.5]; // flag: distance from the face (centre), thickness, z0, z1, along the face from, to
module hx_ramp_flag() {
  a = hex_v(3); t = (hex_v(2) - hex_v(3)) / norm(hex_v(2) - hex_v(3)); n = [cos(150), sin(150)];
  multmatrix([[n[0], t[0], 0, a[0]], [n[1], t[1], 0, a[1]], [0, 0, 1, 0]]) {
    // ramp: cross-section (outwards, z) (0, z0) - (0, z1) - (depth, z1)
    translate([0, hx_ramp[0], 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(hx_ramp[1] - hx_ramp[0])
      polygon([[-0.2, hx_ramp[3]], [-0.2, hx_ramp[4]], [hx_ramp[2], hx_ramp[4]]]);
    // snap flag
    translate([hx_flag[0] - hx_flag[1] / 2, hx_flag[4], hx_flag[2]]) cube([hx_flag[1], hx_flag[5] - hx_flag[4], hx_flag[3] - hx_flag[2]]);
  }
}

// --- fins with bridge and see-through hole (corners 180 and 240 deg) ---
hx_fin = [-0.8, 10.039, 0.9];         // from, to (along the corner direction), thickness
hx_fin_thick = [1.8, 7.1, 1.8];       // thicker part of the 240 deg fin (carries the hole)
hx_hole = [4.44, 2.25, 1.75];          // hole: position along the fin, z, radius
hx_bridge = [[-23.387, 0.203], [-21.828, 1.103], [-9.959, -19.455], [-11.518, -20.355]];   // 1.8 mm wide strip
hx_bridge_z = [5.0, 6.2];
module hx_fins_2d() {
  hx_bar_2d(hex_v(3), [-1, 0], hx_fin[0], hx_fin[1], hx_fin[2]);
  hx_bar_2d(hex_v(4), [cos(240), sin(240)], hx_fin[0], hx_fin[1], hx_fin[2]);
  hx_bar_2d(hex_v(4), [cos(240), sin(240)], hx_fin_thick[0], hx_fin_thick[1], hx_fin_thick[2]);
}
module hx_hole() {
  c = hex_v(4) + hx_hole[0] * [cos(240), sin(240)];
  translate([c[0], c[1], hx_hole[1]]) rotate([0, 0, 240 - 90]) rotate([0, 90, 0])
    cylinder(h = hx_fin_thick[2] + 0.2, r = hx_hole[2], center = true, $fn = 48);
}

// --- engraved temperature, seven-segment digits on the 270 deg face ---
hx_digit = [3, 5, 0.6, 3.8, 1.3];    // width, height, segment width, pitch, z bottom
hx_seg = [[1,1,1,1,1,1,0], [0,1,1,0,0,0,0], [1,1,0,1,1,0,1], [1,1,1,1,0,0,1], [0,1,1,0,0,1,1],
          [1,0,1,1,0,1,1], [1,0,1,1,1,1,1], [1,1,1,0,0,0,0], [1,1,1,1,1,1,1], [1,1,1,1,0,1,1]];   // a b c d e f g
module hx_digit_2d(n) {
  w = hx_digit[0]; h = hx_digit[1]; s = hx_digit[2]; m = h / 2;
  segs = [[0, h - s, w, s], [w - s, m, s, m], [w - s, 0, s, m], [0, 0, w, s], [0, 0, s, m], [0, m, s, m], [0, m - s / 2, w, s]];
  for (i = [0 : 6]) if (hx_seg[n][i] == 1) translate([segs[i][0], segs[i][1]]) square([segs[i][2], segs[i][3]]);
}
module hx_number(t, depth) {
  s = str(t); n = len(s);
  x0 = -((n - 1) * hx_digit[3] + hx_digit[0]) / 2;
  translate([0, -hex_r * cos(30) + depth, hx_digit[4]]) rotate([90, 0, 0]) linear_extrude(depth + 0.05)
    for (i = [0 : n - 1]) translate([x0 + i * hx_digit[3], 0]) hx_digit_2d(ord(s[i]) - 48);
}

// one block; ov: overlap with the block below
// number = false: no seven-segment digits (the caller engraves the temperature with its own font)
module hex_block(t, depth, ov = 0.01, number = true) {
  difference() {
    union() {
      zprism(-ov, hex_h) hex_ring_2d();
      zprism(-ov, hex_h) hx_fins_2d();
      translate([0, 0, hx_bridge_z[0]]) linear_extrude(hx_bridge_z[1] - hx_bridge_z[0]) polygon(hx_bridge);
      hx_ladder(-ov, hex_h);
      hx_wedges();
      hx_ramp_flag();
    }
    hx_hole();
    if (number) hx_number(t, depth);
  }
}

// base plate: footprint of the blocks (hexagon, fins, ladder strip and posts), enlarged by hex_base_margin
hex_base_margin = 1.5;
module hex_base_2d() { offset(r = hex_base_margin) hex_footprint_2d(); }
module hex_footprint_2d() {
  hex_2d();
  hx_fins_2d();
  c = hex_v(2); d = [cos(120), sin(120)];
  hx_bar_2d(c, d, hx_strip[0], hx_strip[1], hx_strip[2]);
  for (t = hx_post_t) translate(c + t * d) rotate(90) circle(r = hx_post_r, $fn = 6);
}

hex_cap_h = 0.6;   // ring on top of the last block (same cross-section as the blocks)
