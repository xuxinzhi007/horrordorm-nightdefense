const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
const lines = fs.readFileSync(path, 'utf8').split(/\r?\n/);
function replaceRange(start, end, newLines) { lines.splice(start - 1, end - start + 1, ...newLines); }
replaceRange(445, 445, ['\t# 大厅头像圆框沿用紫色调，并与个人中心保持一致的展示逻辑。']);
replaceRange(784, 805, [
  'func _on_friends_clicked() -> void:',
  '\tUiTheme.pulse(friends_btn)',
  '\tvar invite := _build_invite_code()',
  '\t_open_info_panel(',
  '\t\t"好友与组队",',
  '\t\t"邀请码：%s\\n和好友输入同一个联机房间名即可会合。\\n示例：输入 party_%s 后一起进入云端世界。" % [invite, invite],',
  '\t)',
  '',
  '',
  'func _on_notice_clicked() -> void:',
  '\tUiTheme.pulse(notice_btn)',
  '\t_open_info_panel(',
  '\t\t"世界观与版本公告",',
  '\t\t"【世界背景】\\n%s\\n\\n【当前版本重点】\\n- 优先完成大厅、个人中心与主线入口的首轮优化\\n- 云端联机入口保留调试状态，便于联调后端数据\\n- 成长面板继续作为后续迭代重点" % STORY_BRIEF,',
  '\t)',
  '',
  '',
  'func _on_profile_clicked() -> void:',
  '\tUiTheme.pulse(profile_btn)',
  '\tGameAudio.ui_click()',
  '\tSceneTransition.transition_to("res://Scenes/ui/ProfileScene.tscn")',
  '',
  '',
  'func _on_growth_clicked() -> void:'
]);
fs.writeFileSync(path, lines.join('\r\n'), 'utf8');
console.log('hall_scene.gd final pass');
