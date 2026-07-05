const fs = require('fs');
const path = 'Scripts/meta/profile_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
lines[147] = '\t\tbtn.mouse_entered.connect(func() -> void: _on_button_hover_enter(btn))';
lines[148] = '\t\tbtn.mouse_exited.connect(func() -> void: _on_button_hover_exit(btn))';
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('profile_scene.gd lambda syntax fixed');
