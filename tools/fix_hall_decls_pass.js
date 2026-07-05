const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function setLine(n, text){ lines[n-1] = text; }
setLine(114, '\t_set_gradient(col1, col2)');
setLine(354, '\tvar off_style := UiTheme.modern_glass_card(24, 0.88)');
setLine(364, '\tvar cloud_style := UiTheme.modern_glass_card(24, 0.88)');
setLine(374, '\tbadge_style.bg_color = Color(0.616, 0.306, 0.867, 0.3)');
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd theme declarations restored');
