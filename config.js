// Generator settings (independent of the OpenSCAD model)

const levelH = (v) => ({ hex: 7, lorez: 6.8 })[v.tower_model] ?? 10;   // height of one level in mm (model.scad: level_h)
const BASE_H = 1;    // base plate thickness in mm (model.scad: base_h)
// Short design names for file names (the option keys in model.scad are author names)
const designName = (v) => ({ michaelq: "round-end", fuchsr: "bridge", lorez: "twin", hex: "hexagonal" })[v.tower_model] ?? v.tower_model;

const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
const fmt = (x) => (Math.round(x * 100) / 100).toString();

// Level i (0 = bottom): z range and temperature
// Temperature of level i (0 = bottom), same rule as temp_of() in model.scad
const levelCount = (v) => Math.max(1, Math.round(v.levels || 1));
function tempOf(v, i) {
  const n = levelCount(v);
  return Math.round(v.hottest === "top" ? v.temp_high - v.temp_step * (n - 1 - i) : v.temp_high - v.temp_step * i);
}
function levelList(v) {
  return Array.from({ length: levelCount(v) }, (_, i) => ({
    level: i + 1,
    z0: BASE_H + i * levelH(v),
    z1: BASE_H + (i + 1) * levelH(v),
    temp: tempOf(v, i),
  }));
}

// PrusaSlicer "After layer change G-code" (alternative to the codes embedded in the 3MF)
function layerChangeSnippet(v) {
  const n = levelCount(v);
  const first = tempOf(v, 0), last = tempOf(v, n - 1);
  const step = v.hottest === "top" ? ` + ${v.temp_step}` : ` - ${v.temp_step}`;
  return `; Temperature tower: ${first} C at the bottom to ${last} C at the top, ${n} levels of ${levelH(v)} mm above a ${BASE_H} mm base\n` +
    `{if layer_z > ${BASE_H}}${v.gcode_command} S{${first}${step} * min(${n - 1}, int((layer_z - ${BASE_H} - 0.001) / ${levelH(v)}))}{endif}`;
}

export default {
  title: "Temperature Tower",
  subtitle: "Choose a tower design, the highest temperature, the step and the number of levels. The 3MF already contains the temperature change for each level (PrusaSlicer).",
  // Base for download file names
  fileName: "temp-tower",
  // No list parameter: one model per run; name of the object / file
  listParam: null,
  listGap: 5,
  // Object / file name: tower design (short name, not the author), material, brand, temperature range
  itemName: (v) => {
    const n = levelCount(v);
    return [designName(v), v.material, v.brand, `${tempOf(v, 0)}-${tempOf(v, n - 1)}`]
      .map((s) => String(s ?? "").trim()).filter(Boolean).join(" ");
  },
  // Text shown in the font picker preview
  previewText: (v) => [v.material, v.brand].filter(Boolean).join(" ") || "220 225 230",
  // Parameter with the font family; the worker loads only the font files of this family
  fontParam: "font_family",
  styleParam: "font_style",
  // Hidden parameter in model.scad used to render individual parts
  partParam: "part",
  parts: [
    { id: "all", label: "Tower", colorParam: "tower_color", extruder: 1 },
  ],
  maxExtruders: 1,
  // Filament presets: choosing a filament sets these parameters (5 °C steps from hot to cold, 7 levels.
  // Highest temperatures as in the "fine" towers of HexCalibr by Matteo Beretta, TPU 230 -> 200 °C)
  presets: {
    param: "filament",
    values: {
      PLA: { temp_high: 230, temp_step: 5, levels: 7, hottest: "bottom", material: "PLA" },
      PETG: { temp_high: 260, temp_step: 5, levels: 7, hottest: "bottom", material: "PETG" },
      ABS: { temp_high: 270, temp_step: 5, levels: 7, hottest: "bottom", material: "ABS" },
      ASA: { temp_high: 270, temp_step: 5, levels: 7, hottest: "bottom", material: "ASA" },
      TPU: { temp_high: 230, temp_step: 5, levels: 7, hottest: "bottom", material: "TPU" },
      PC: { temp_high: 300, temp_step: 5, levels: 7, hottest: "bottom", material: "PC" },
    },
  },
  // Extra lines for the tooltip of a select parameter, one per option
  optionHelp: {
    filament: {
      PLA: "230 → 200 °C", PETG: "260 → 230 °C", ABS: "270 → 240 °C", ASA: "270 → 240 °C", TPU: "230 → 200 °C",
      PC: "300 → 270 °C (all-metal hotend needed above 250 °C)", custom: "keeps the current values",
    },
    tower_model: {
      michaelq: "Compact all-round test: bridge, 45° and round overhang, stringing cone, thin wall, and fine grooves and slots that show loss of detail and oozing.",
      fuchsr: "Wide all-in-one tower: 30 mm bridge, 45° and steep overhang, two stringing cones, holes and curved cut-outs. Good overview of everything at once.",
      lorez: "Simple and fast: two hollow towers joined by a bridge with a straight and a curved overhang; stringing on every travel between the towers. Least material.",
      hex: "One test per face on 7 mm blocks: overhang wedges up to 80°, string ladder, snap flag for layer adhesion, 22 mm bridge and see-through hole. For a systematic evaluation.",
    },
  },
  dependencies: {
    // MichaelQ design: the numbers sit on a 1 mm wall
    temp_text_depth: { max: (v) => (["michaelq", "lorez"].includes(v.tower_model) ? 0.6 : 1) },
    hex_digits: { enabled: (v) => v.tower_model === "hex" },
  },
  labels: {
    tower_model: "Tower design",
    filament: "Filament",
    temp_high: "Highest temperature (°C)",
    temp_step: "Step per level (°C)",
    hottest: "Hottest level",
    temp_text_size: "Temperature text size (%)",
    label_text_size: "Label text size (%)",
    hex_digits: "Number style",
    gcode_command: "Temperature command",
  },

  // Additional files in the 3MF: temperature change per level for PrusaSlicer.
  // print_z slightly above the bottom of a level: PrusaSlicer runs the code before the first layer
  // whose top is at or above print_z, i.e. the first layer of that level.
  // The empty Slic3r_PE.config marks the file as a project, otherwise PrusaSlicer imports the geometry
  // only and drops the custom G-codes. Being empty, it does not change any printer or filament settings.
  extra3mf: (v) => {
    const codes = levelList(v).map((l) => {
      const g = esc(`${v.gcode_command} S${l.temp}`);
      return ` <code print_z="${fmt(l.z0 + 0.01)}" type="4" extruder="1" color="" extra="${g}" gcode="${g}"/>`;
    });
    return {
      "Metadata/Prusa_Slicer_custom_gcode_per_print_z.xml": `<?xml version="1.0" encoding="utf-8"?>
<custom_gcodes_per_print_z bed_idx="0">
${codes.join("\n")}
 <mode value="SingleExtruder"/>
</custom_gcodes_per_print_z>
`,
      "Metadata/Slic3r_PE.config": "",
    };
  },

  // Information below the buttons (HTML), updated after each render
  info: (v) => {
    const rows = levelList(v).slice().reverse().map((l) =>
      `<tr><td>${l.level}</td><td>${fmt(l.z0)} – ${fmt(l.z1)}</td><td>${l.temp} °C</td></tr>`).join("");
    return `<h2>Levels</h2>
<table class="levels"><thead><tr><th>Level</th><th>Height (mm)</th><th>Temperature</th></tr></thead><tbody>${rows}</tbody></table>
<p class="hint small">Base plate (0 – ${BASE_H} mm) prints with the filament temperature from the slicer profile.
Open the 3MF in PrusaSlicer with <em>File → Open Project</em> (or <em>Open as project</em> when dropping it) so the temperature changes are loaded.
Your printer and filament settings stay as they are.</p>
<h2>Alternative: G-code snippet</h2>
<p class="hint small">For other slicers or an STL: paste into <em>Printer Settings → Custom G-code → After layer change G-code</em> (PrusaSlicer syntax). Remove it again after the test print.</p>
<div class="snippet"><pre id="snippet">${esc(layerChangeSnippet(v))}</pre><button type="button" class="copy" data-copy="snippet" title="Copy the snippet to the clipboard">Copy</button></div>`;
  },
};
