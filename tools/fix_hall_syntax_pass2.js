const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function replaceRange(start, end, newLines){ lines.splice(start - 1, end - start + 1, ...newLines); }
replaceRange(354, 369, [
  '\tvar off_style := UiTheme.modern_glass_card(24, 0.88)',
  '\toff_style.border_color = Color(0.616, 0.306, 0.867, 0.8)',
  '\toff_style.border_width_left = 2',
  '\toff_style.border_width_top = 2',
  '\toff_style.border_width_right = 2',
  '\toff_style.border_width_bottom = 2',
  '\toffline_card.add_theme_stylebox_override("panel", off_style)',
  '\toffline_card.clip_contents = true',
  '',
  '\t# 游戏模式卡片：联机',
  '\tvar cloud_card: PanelContainer = cloud_mode_card',
  '\tvar cloud_style := UiTheme.modern_glass_card(24, 0.88)',
  '\tcloud_style.border_color = Color(0.0, 0.831, 1.0, 0.8)',
  '\tcloud_style.border_width_left = 2',
  '\tcloud_style.border_width_top = 2',
  '\tcloud_style.border_width_right = 2'
]);
replaceRange(370, 375, [
  '\tcloud_style.border_width_bottom = 2',
  '\tcloud_card.add_theme_stylebox_override("panel", cloud_style)',
  '\tcloud_card.clip_contents = true',
  '',
  '\t# 状态徽章',
  '\tvar badge_style := StyleBoxFlat.new()'
]);
replaceRange(915, 920, [
  '\t\tvar image := Image.new()',
  '\t\t# 先尝试 JPG，再回退到 PNG 和 WEBP，避免头像格式不一致导致失败。',
  '\t\tvar err := image.load_jpg_from_buffer(body)',
  '\t\tif err != OK:',
  '\t\t\terr = image.load_png_from_buffer(body)',
  '\t\tif err != OK:',
  '\t\t\terr = image.load_webp_from_buffer(body)'
]);
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd syntax pass 2 written');
