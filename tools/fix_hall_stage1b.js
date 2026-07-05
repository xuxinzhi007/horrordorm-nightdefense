const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function replaceRange(start, end, newLines) { lines.splice(start - 1, end - start + 1, ...newLines); }
replaceRange(182, 189, [
  'func _on_button_hover_enter(btn: Button) -> void:',
  '\tvar s := 1.03',
  '\tif btn == enter_world_btn or btn == cloud_world_btn:',
  '\t\ts = 1.01',
  '\telif btn == recent_btn or btn == friends_btn or btn == notice_btn:',
  '\t\t# 快捷按钮面积较小，悬停时不再额外放大。',
  '\t\ts = 1.0',
  '\tvar tween := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)',
  '\ttween.tween_property(btn, "scale", Vector2(s, s), 0.16)'
]);
replaceRange(769, 795, [
  'func _on_recent_clicked() -> void:',
  '\tUiTheme.pulse(recent_btn)',
  '\tvar uname := _saved_username()',
  '\tif uname.is_empty():',
  '\t\tuname = "萌新旅者"',
  '\tvar room := cloud_room_edit.text.strip_edges()',
  '\tif room.is_empty():',
  '\t\troom = "default"',
  '\tvar mins: int = int(floor(float(_online_time_seconds) / 60.0))',
  '\t_open_info_panel(',
  '\t\t"最近访问",',
  '\t\t"玩家：%s\\n本次在线：%d 分钟\\n推荐联机房间：%s\\n最近路线：大厅 / 大世界 / 试炼" % [uname, mins, room],',
  '\t)',
  '',
  '',
  'func _on_friends_clicked() -> void:',
  '\tUiTheme.pulse(friends_btn)',
  '\tvar invite := _build_invite_code()',
  '\t_open_info_panel(',
  '\t\t"好友与组队",',
  '\t\t"邀请码：%s\\n和好友输入同一个联机房间名即可会合。\\n示例：输入 party_%s 后一起进入云端世界。" % [invite, invite],',
  '\t)'
]);
replaceRange(444, 444, ['\t# 大厅头像圆框沿用紫色调，并与个人中心保持一致的展示逻辑。']);
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd repatched');
