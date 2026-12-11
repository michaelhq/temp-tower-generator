// Round end tower (michaelq) - temperature tower with stringing, bridging, overhang and slot tests
// "Parametric Temp Tower" by MichaelQ, https://www.printables.com/model/1766234 - CC BY-NC-SA 4.0
// (remix of "Temp Tower" by Extrutim, https://www.printables.com/model/154630, and "Temp Tower (8 Levels) FIXED"
// by FlorinB, https://www.printables.com/model/1445203, both CC BY-NC-SA 4.0).
// Modified version: rebuilt in OpenSCAD from the FreeCAD model (temp_tower_remix_parametric.FCStd), variable number
// of levels, generated temperatures, material and brand on the base plate.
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

with_settings() color("#F07D1E") michaelq_tower();

/* [Hidden] */
mq_level_h = 10;                              // height of one level
mq_num = [17, -5, 6, 4, 9, -1];               // temperature number, see temp_number() in common.scad
mq_lab = [0.4, 5, 60];                        // material and brand, see base_labels()

module michaelq_tower() {
  difference() {
    union() {
      michaelq_base();
      for (i = [0 : $levels - 1]) translate([0, 0, base_h + i * mq_level_h]) michaelq_level(i);
    }
    base_labels(mq_lab);
  }
}

module michaelq_base() {
  // rounded rectangle x -32.6 .. 33.4, y -8 .. 8, r = 3
  linear_extrude(base_h) translate([0.4, 0]) offset(r = 3) square([66 - 6, 16 - 6], center = true);
}
module michaelq_level(i) {
  difference() {
    mq_level_body();
    temp_number(i, mq_num, 0.6);                // 1 mm walls
  }
}

// Level, rebuilt from the FreeCAD model. Level coordinates: x along the tower, y depth (front y = -5), z 0 .. 10.
// Differences to the FreeCAD model: the V groove has a sharp tip (chamfer 1.2 instead of 1.199 mm); the top slot
// also gets the bevel (in the FreeCAD model it keeps the sketch profile).
mq_w = 10;              // depth of the level (y -5 .. 5)
mq_h = 10;              // level height
mq_r = mq_w / 2;        // round end (left), centre x = mq_xl
mq_xl = -22;            // centre of the round end
mq_xr = 18;             // start of the 45 degree overhang at z = 0
mq_xt = 27.8;           // right end at the top

// Sketch001: side profile (XZ), extruded over the full depth
module mq_profile() {
  union() {
    polygon([[mq_xl, 0], [mq_xr, 0], [mq_xt, mq_h - 0.2], [mq_xt, mq_h], [mq_xl, mq_h]]);
    translate([mq_xl, mq_h / 2]) circle(r = mq_r);
  }
}
module xz(y0, y1) {   // extrude an XZ profile from y0 to y1
  translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
}

// Sketch (Extrude009): through cavity with the bridge on top (z 8.5 .. 10)
module mq_cavity() {
  translate([0, 0, -1]) linear_extrude(8.5 + 1)
    polygon([[-17, 5 + eps], [12, 5 + eps], [12, -5 - eps], [-21.5, -5 - eps], [-17, 4], [-17, 5 + eps]]);
}

// Sketch002 (Extrude002): hollow under the 45 degree overhang, 1 mm side walls, open at the top
module mq_overhang_hollow() {
  xz(-4, 4) polygon([[14, mq_h + 1], [14, 1], [17.586, 1], [26.586, mq_h], [26.586 + 1, mq_h + 1]]);
}

// Sketch004 + Chamfer (1.199 mm, here 1.2 mm with a sharp tip): V groove around the round end, 1 mm deep, 2 mm wide at the surface.
// Inner edge: tangent line - arc r = 4 - tangent line
mq_ga0 = 2.2165681500327983 * 180 / PI;   // arc start (deg)
mq_ga1 = 4.066617157146788 * 180 / PI;    // arc end (deg)
module mq_v(n = 3) {   // groove cross-section: x = distance outwards from the inner edge, y = depth direction
  polygon([[0, 0], [1.2, -1.2], [n, -1.2], [n, 1.2], [1.2, 1.2]]);
}
module mq_groove() {
  c = [mq_xl, mq_h / 2];
  // arc part: revolve around the axis through the centre of the round end (parallel to y)
  translate([c[0], 0, c[1]]) rotate([90, 0, 0]) rotate([0, 0, mq_ga0])
    rotate_extrude(angle = mq_ga1 - mq_ga0) translate([4, 0]) mq_v();
  // tangent lines from the arc ends outwards past the level (to z = 11.89 / -1.89 in the sketch)
  for (s = [[mq_ga0, 1], [mq_ga1, -1]]) {
    a = s[0];
    p = c + 4 * [cos(a), sin(a)];          // tangent point
    n = [cos(a), sin(a)];                  // outward normal
    t = s[1] * [sin(a), -cos(a)];          // line direction
    hull() for (l = [-0.05, 7])   // starts slightly inside the arc part (clean union)
      multmatrix([[n[0], 0, t[0], p[0] + l * t[0]],
                  [0,    1, 0,    0],
                  [n[1], 0, t[1], p[1] + l * t[1]]])
        linear_extrude(0.001) mq_v();
  }
}

// Sketch005: five test grooves (1 mm wide, 0.8 mm deep) in the slanted cavity wall, increasing height
mq_gw_p = [-15.2, 7.6, 0];                       // sketch origin
mq_gw_u = [0.4472135955, 0.894427191, 0];        // along the wall
mq_gw_n = [0.894427191, -0.4472135955, 0];       // wall normal (pointing into the cavity)
mq_gr_u0 = -13.024922470314674;                  // left edge of the first groove
mq_gr_h0 = 0.9242016673088099;                   // height of the first groove (left edge)
mq_gr_k = 0.8417554497718812;                    // slope of the groove tops
mq_gr_max = 7.9;                                 // maximum height
mq_gr_uend = -4.024922018302727;                 // end of the wall (corner at x -17, y 4)
module mq_wall_grooves() {
  multmatrix([[mq_gw_u[0], 0, mq_gw_n[0], mq_gw_p[0]],
              [mq_gw_u[1], 0, mq_gw_n[1], mq_gw_p[1]],
              [0,          1, 0,          0]])
    translate([0, 0, -0.8]) linear_extrude(0.8 + 0.2)
      for (g = [0 : 4]) let(a = mq_gr_u0 + 2 * g, b = min(a + 1, mq_gr_uend - 0.01))
        intersection() {
          polygon([[a, -1], [b, -1], [b, mq_gr_h0 + mq_gr_k * (b - mq_gr_u0)], [a, mq_gr_h0 + mq_gr_k * (a - mq_gr_u0)]]);
          translate([a - 1, 0]) square([3, mq_gr_max]);
        }
}

// Sketch006 + Sketch007 (Common): six slanted slots, swept diagonally through the round end
// x range of the slot profiles on the front face (y = -5). In the sketch the right edge lies on the cavity wall
// (x -21.5); it is extended 0.01 mm into the cavity so that the slots are open towards the cavity.
mq_sl_x = [-22.394427490234374, -21.49];
mq_sl_z0 = 0.3468558192253113;                          // bottom of the first slot (left edge)
mq_sl_pitch = 1.307071876525879;
mq_sl_h = 0.867259681224823;
mq_sl_rise = 0.33670228719711304 / 0.894427 * (mq_sl_x[1] - mq_sl_x[0]);   // right edge is higher (slope from the sketch)
mq_sl_dir = [4.105651, 8.211304, 7.72775];             // sweep (Extrude006: direction (3.834, 7.668, 7.216), 12 mm)
// Bevel001 (vertex bevel 0.3 mm): the slots are 0.5 mm thick (perpendicular to the slot) instead of the 0.66 mm
// of the sketch profile, and the upper edge of each slot mouth on the front face is bevelled.
mq_sl_t = 0.65359 + 0.002;   // vertical height of the slot profile for 0.5 mm thickness (+0.002 so that the bevel edges lie inside the slot)
// bevel at the slot mouth, relative to the slot's lower left corner on the front face (from the FreeCAD model);
// below its lower face it continues 0.3 mm down into the slot, and its side on the cavity wall is moved 0.01 mm into
// the cavity, so that it overlaps the slot and the cavity (clean result)
mq_sl_bevel_pts = [
    [-22.39443, -5.0, 0.65359],
    [-22.39443, -5.0, 0.86726],
    [-21.78077, -5.0, 1.09827],
    [-21.49106, -5.00447, 1.50396],
    [-21.49106, -5.00447, 0.9903],
    [-21.38765, -4.79764, 1.18494],
    [-21.51906, -4.83654, 1.10619],
    [-22.3127, -4.83654, 0.80743],
    [-21.38765, -4.79764, 0.88494],
    [-21.49106, -5.00447, 0.6903],
    [-22.39443, -5.0, 0.35359],
    [-22.3127, -4.83654, 0.50743],
    [-21.51906, -4.83654, 0.80619]];
mq_sl_be = 0.6903;     // upper slot edge on the cavity side (bevel point 9)
mq_sl_bt = 1.50396;    // top of the bevel (bevel point 3)
mq_sl_bevel_faces = [[0, 1, 2, 3, 4], [3, 5, 4], [3, 2, 6, 5], [6, 2, 1, 7], [1, 0, 7], [12, 11, 10, 9, 8], [8, 9, 4, 5], [9, 10, 0, 4], [10, 11, 7, 0], [11, 12, 6, 7], [12, 8, 5, 6]];
module mq_slots() {
  intersection() {
    multmatrix([[1, 0, mq_sl_dir[0], 0], [0, 0, mq_sl_dir[1], -5], [0, 1, mq_sl_dir[2], 0]])
      linear_extrude(1) for (i = [0 : 5]) let(z = mq_sl_z0 + i * mq_sl_pitch)
        polygon([[mq_sl_x[0], z], [mq_sl_x[1], z + mq_sl_rise], [mq_sl_x[1], z + mq_sl_rise + mq_sl_t], [mq_sl_x[0], z + mq_sl_t]]);
    translate([-23.27077, -5 - eps, 0.01]) cube([23.27077 - 17.30042, 10 + 2 * eps, 7.9]);
  }
  // bevels outside the 7.9 mm limit of the slots, so that the top slot gets its bevel too; the top bevel is scaled down
  // vertically (around the upper slot edge on the cavity side) so that it ends flush with the slot limit at z 7.91
  for (i = [0 : 5]) let(z = mq_sl_z0 + i * mq_sl_pitch, k = i < 5 ? 1 : (7.91 - z - mq_sl_be) / (mq_sl_bt - mq_sl_be))
    translate([0, 0, z + mq_sl_be]) scale([1, 1, k]) translate([0, 0, -mq_sl_be])
      polyhedron(mq_sl_bevel_pts, mq_sl_bevel_faces);
}

// Cone001: stringing cone; Sketch016 (Extrude019): thin wall with a notch on top
module mq_cone() { translate([-9.5, 0, -ov]) cylinder(h = 6.03 + ov, r1 = 1.5, r2 = 0.1); }   // ov: overlap with the level below
module mq_thin_wall() {
  xz(-0.4, 0.4) difference() {
    translate([-2.4, -ov]) square([10, 6.03 + ov]);
    translate([2.6, 5.03]) { circle(r = 1); translate([-1, 0]) square([2, 2]); }
  }
}

module mq_level_body() {
  difference() {
    xz(-mq_r, mq_r) mq_profile();
    mq_cavity();
    mq_overhang_hollow();
    mq_groove();
    mq_wall_grooves();
    mq_slots();
  }
  mq_cone();
  mq_thin_wall();
}
