// Shared code of the temperature tower designs (round-end-tower.scad, bridge-tower.scad, twin-towers.scad, hexagonal-tower.scad, model.scad).
// License: MIT (see LICENSE).
//
// The settings reach the design modules as special variables ($levels, $font, ...). Special variables are passed on
// through use <...>, so the same modules work in a design file on its own and in the generator (model.scad).
// with_settings() sets them from the parameters of the file that includes this file.

base_h = 1;       // thickness of the base plate
eps = 0.01;
ov = 0.01;        // overlap between stacked parts, so that the union is one closed body

style_names = [["regular", "Regular"], ["bold", "Bold"]];
function font_name(family, style) = let(i = search([style], style_names)[0])
  i == [] ? family : str(family, ":style=", style_names[i][1]);

// Sets the special variables from the parameters of the including file and $fn = 64
module with_settings() {
  let($levels = levels, $temp_high = temp_high, $temp_step = temp_step, $hottest = hottest,
      $material = material, $brand = brand, $font = font_name(font_family, font_style),
      $temp_text_size = temp_text_size, $temp_text_depth = temp_text_depth,
      $label_text_size = label_text_size, $label_text_depth = label_text_depth, $fn = 64)
    children();
}

// Temperature of level i (0 = bottom)
function temp_of(i) = $hottest == "bottom" ? $temp_high - $temp_step * i : $temp_high - $temp_step * ($levels - 1 - i);
function temps() = [for (i = [0 : $levels - 1]) temp_of(i)];

// Font size for a given capital height
function cap_ratio() = textmetrics("H", size = 10, font = $font).size.y / 10;
function size_for(h) = h / cap_ratio();

// Text, scaled down if it is wider than max_w
module fit_text(s, h, max_w, valign) {
  sz = size_for(h);
  w = textmetrics(s, size = sz, font = $font, halign = "center").size.x;
  k = w > max_w ? max_w / w : 1;
  scale([k, k]) text(s, size = sz, font = $font, halign = "center", valign = valign);
}

// Engraved temperature number of level i (level coordinates, z = 0 at the bottom of the level)
//   num: [x, y of the face, z within the level, capital height, max width, face (-1 = front, 1 = back)]
//   max_depth: limit for $temp_text_depth (wall thickness of the design)
module temp_number(i, num, max_depth) {
  d = min($temp_text_depth, max_depth);
  translate([num[0], num[1] - num[5] * d, num[2]])
    rotate(num[5] < 0 ? [90, 0, 0] : [90, 0, 180])
      linear_extrude(d + eps)
        fit_text(str(temp_of(i)), num[3] * $temp_text_size / 100, num[4], "center");
}

// Material (upper line) and brand (lower line), mirrored: readable from below
//   lab: [x centre, capital height, max width]
module base_labels(lab) {
  h = lab[1] * $label_text_size / 100;
  translate([lab[0], 0, -eps]) linear_extrude($label_text_depth + eps) mirror([0, 1, 0]) {
    if ($material != "") translate([0, 1]) fit_text($material, h, lab[2], "baseline");
    if ($brand != "") translate([0, -1]) fit_text($brand, h, lab[2], "top");
  }
}
