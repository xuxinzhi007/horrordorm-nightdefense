const fs = require('fs');

function edit(path, replacers) {
  let text = fs.readFileSync(path, 'utf8');
  for (const [from, to] of replacers) {
    if (!text.includes(from)) {
      throw new Error(`Pattern not found in ${path}: ${from.slice(0, 120)}`);
    }
    text = text.replace(from, to);
  }
  fs.writeFileSync(path, text, { encoding: 'utf8' });
}

edit('Scenes/ui/ProfileScene.tscn', [
  [
`[node name="BodyShell" type="HBoxContainer" parent="MainContainer"]
layout_mode = 2
size_flags_vertical = 3
theme_override_constants/separation = 18`,
`[node name="BodyShell" type="BoxContainer" parent="MainContainer"]
layout_mode = 2
size_flags_horizontal = 3
size_flags_vertical = 3
theme_override_constants/separation = 18`
  ],
  [
`[node name="IdentityCard" type="PanelContainer" parent="MainContainer/BodyShell"]
custom_minimum_size = Vector2(360, 0)
layout_mode = 2
size_flags_vertical = 3`,
`[node name="IdentityCard" type="PanelContainer" parent="MainContainer/BodyShell"]
custom_minimum_size = Vector2(420, 0)
layout_mode = 2
size_flags_vertical = 3`
  ],
  [
`[node name="QuickStats" type="GridContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent"]
layout_mode = 2
columns = 2`,
`[node name="QuickStats" type="GridContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent"]
layout_mode = 2
size_flags_horizontal = 3
theme_override_constants/h_separation = 10
theme_override_constants/v_separation = 10
columns = 2`
  ],
]);

const statCards = ['Coins', 'SignIn', 'Friends', 'VipState'];
let scene = fs.readFileSync('Scenes/ui/ProfileScene.tscn', 'utf8');
for (const name of statCards) {
  const card = `[node name="${name}Card" type="PanelContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats"]\nlayout_mode = 2`;
  const cardTo = `[node name="${name}Card" type="PanelContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats"]\ncustom_minimum_size = Vector2(132, 82)\nlayout_mode = 2\nsize_flags_horizontal = 3`;
  scene = scene.replace(card, cardTo);
  const box = `[node name="${name}Box" type="VBoxContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/${name}Card"]\nlayout_mode = 2\nalignment = 1`;
  const boxTo = `[node name="${name}Box" type="VBoxContainer" parent="MainContainer/BodyShell/IdentityCard/IdentityMargin/IdentityContent/QuickStats/${name}Card"]\nlayout_mode = 2\nsize_flags_horizontal = 3\nalignment = 1`;
  scene = scene.replace(box, boxTo);
}
fs.writeFileSync('Scenes/ui/ProfileScene.tscn', scene, { encoding: 'utf8' });

edit('Scripts/meta/profile_scene.gd', [
  ['@onready var body_shell: HBoxContainer = $MainContainer/BodyShell', '@onready var body_shell: BoxContainer = $MainContainer/BodyShell'],
  [
`\tif screen_size.x < 1080.0:
\t\tbody_shell.vertical = true
\t\tidentity_card.custom_minimum_size = Vector2(0, 0)
\telse:
\t\tbody_shell.vertical = false
\t\tidentity_card.custom_minimum_size = Vector2(360, 0)`,
`\tvar compact_layout := screen_size.x < 1080.0
\tbody_shell.vertical = compact_layout
\tif compact_layout:
\t\tidentity_card.custom_minimum_size = Vector2(0, 0)
\t\tidentity_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
\telse:
\t\tidentity_card.custom_minimum_size = Vector2(420, 0)
\t\tidentity_card.size_flags_horizontal = 0
\tdetail_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL`
  ],
  ['\t\tvar err := image.load_png_from_buffer(body)', '\t\tvar err := image.load_jpg_from_buffer(body)'],
  ['\t\tif err != OK:\n\t\t\terr = image.load_jpg_from_buffer(body)', '\t\tif err != OK:\n\t\t\terr = image.load_png_from_buffer(body)'],
]);
