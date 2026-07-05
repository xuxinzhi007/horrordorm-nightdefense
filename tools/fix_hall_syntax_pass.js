const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function setLine(n, text){ lines[n-1] = text; }
setLine(111, '\t# 深紫到深蓝的缓动渐变，维持大厅的沉浸氛围。');
setLine(112, '\tvar col1 := _lerp_color(Color(0.059, 0.039, 0.118), Color(0.051, 0.122, 0.239), t)');
setLine(113, '\tvar col2 := _lerp_color(Color(0.051, 0.122, 0.239), Color(0.059, 0.039, 0.118), t)');
setLine(349, '\t# 玩家信息卡');
setLine(350, '\tvar player_bar: PanelContainer = player_info_bar');
setLine(352, '\t# 游戏模式卡片：单机');
setLine(353, '\tvar offline_card: PanelContainer = offline_mode_card');
setLine(362, '\t# 游戏模式卡片：联机');
setLine(363, '\tvar cloud_card: PanelContainer = cloud_mode_card');
setLine(372, '\t# 状态徽章');
setLine(373, '\tvar badge_style := StyleBoxFlat.new()');
setLine(916, '\t\t# 先尝试 JPG，再回退到 PNG 和 WEBP，避免头像格式不一致导致失败。');
setLine(917, '\t\tvar err := image.load_jpg_from_buffer(body)');
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd syntax pass written');
