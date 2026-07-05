const fs = require('fs');
const path = 'Scripts/meta/profile_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
lines[151] = '\ttab_profile.pressed.connect(_select_tab.bind("profile"))';
lines[152] = '\ttab_achievements.pressed.connect(_select_tab.bind("achievements"))';
lines[153] = '\ttab_collections.pressed.connect(_select_tab.bind("collections"))';
lines[154] = '\ttab_settings.pressed.connect(_select_tab.bind("settings"))';
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('profile_scene.gd tab callables fixed');
