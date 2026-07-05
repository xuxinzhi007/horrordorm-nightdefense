const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function replaceRange(start, end, newLines) { lines.splice(start - 1, end - start + 1, ...newLines); }
replaceRange(806, 822, [
  'func _on_growth_clicked() -> void:',
  '\tUiTheme.pulse(growth_btn)',
  '\tGameAudio.ui_click()',
  '\tif character_build_overlay.has_method("open_panel"):',
  '\t\tcharacter_build_overlay.open_panel()',
  '',
  '',
  'func _on_logout_clicked() -> void:',
  '\tonline_time_label.text = "在线: 0 分钟"',
  '\tWorldNetwork.leave_session()',
  '\tUserStorage.clear_runtime_session()',
  '\tUserStorage.clear_session_file()',
  '\t_online_time_seconds = 0',
  '\t_refresh_player_info()'
]);
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd deduped');
