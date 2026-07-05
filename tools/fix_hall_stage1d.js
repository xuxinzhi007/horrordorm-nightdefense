const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function replaceRange(start, end, newLines) { lines.splice(start - 1, end - start + 1, ...newLines); }
replaceRange(801, 820, [
  'func _on_profile_clicked() -> void:',
  '\tUiTheme.pulse(profile_btn)',
  '\tGameAudio.ui_click()',
  '\tSceneTransition.transition_to("res://Scenes/ui/ProfileScene.tscn")',
  '',
  '',
  'func _on_growth_clicked() -> void:',
  '\tUiTheme.pulse(growth_btn)',
  '\tGameAudio.ui_click()',
  '\tif character_build_overlay.has_method("open_panel"):',
  '\t\tcharacter_build_overlay.open_panel()'
]);
replaceRange(444, 445, ['\t# 大厅头像圆框沿用紫色调，并与个人中心保持一致的展示逻辑。']);
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd cleanup pass');
