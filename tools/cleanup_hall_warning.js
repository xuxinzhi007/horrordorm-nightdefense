const fs = require('fs');
const path = 'Scripts/meta/hall_scene.gd';
let s = fs.readFileSync(path,'utf8');
s = s.replace('var player_bar: PanelContainer = player_info_bar','var _player_bar: PanelContainer = player_info_bar');
fs.writeFileSync(path,s,'utf8');
console.log('hall_scene.gd warning cleanup done');
