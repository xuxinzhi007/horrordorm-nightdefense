const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function setLine(n, text){ lines[n-1] = text; }
setLine(376, '\tbadge_style.border_color = Color(0.616, 0.306, 0.867, 0.7)');
setLine(377, '\tbadge_style.set_border_width_all(1)');
setLine(378, '\tbadge_style.corner_radius_top_left = 14');
setLine(379, '\tbadge_style.corner_radius_top_right = 14');
setLine(380, '\tbadge_style.corner_radius_bottom_left = 14');
setLine(381, '\tbadge_style.corner_radius_bottom_right = 14');
setLine(382, '\tbadge_style.content_margin_left = 14');
setLine(383, '\tbadge_style.content_margin_top = 8');
setLine(384, '\tbadge_style.content_margin_right = 14');
setLine(385, '\tbadge_style.content_margin_bottom = 8');
setLine(1235, '\tif sb != null:');
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd status guard adjusted');
