const fs = require('fs');
const path = 'Scripts/meta/profile_scene.gd';
let text = fs.readFileSync(path, 'utf8');

const readyFrom = `func _ready() -> void:
\t_setup_avatar_texture_node()`;
const readyTo = `func _ready() -> void:
\t_ensure_viewport_scroller()
\t_setup_avatar_texture_node()`;
if (!text.includes(readyFrom)) throw new Error('ready insertion point not found');
text = text.replace(readyFrom, readyTo);

const insertBefore = `func _process(delta: float) -> void:`;
const helper = `func _ensure_viewport_scroller() -> void:
\tif $MainContainer.get_parent() is ScrollContainer:
\t\treturn
\tvar container: VBoxContainer = $MainContainer
\tvar original_index := container.get_index()
\tremove_child(container)
\tvar scroller := ScrollContainer.new()
\tscroller.name = "MainScroller"
\tscroller.set_anchors_preset(Control.PRESET_FULL_RECT)
\tscroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
\tscroller.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
\tscroller.size_flags_horizontal = Control.SIZE_EXPAND_FILL
\tscroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
\tadd_child(scroller)
\tmove_child(scroller, original_index)
\tscroller.add_child(container)
\tcontainer.set_anchors_preset(Control.PRESET_FULL_RECT)
\tcontainer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
\tcontainer.size_flags_vertical = Control.SIZE_EXPAND_FILL

`;
if (!text.includes(insertBefore)) throw new Error('process insertion point not found');
text = text.replace(insertBefore, helper + insertBefore);

const resizeFrom = `\tcontainer.offset_left = margins["left"]
\tcontainer.offset_right = margins["right"]
\tcontainer.offset_top = margins["top"]
\tcontainer.offset_bottom = margins["bottom"]`;
const resizeTo = `\tcontainer.offset_left = margins["left"]
\tcontainer.offset_right = margins["right"]
\tcontainer.offset_top = margins["top"]
\tcontainer.offset_bottom = margins["bottom"]
\tcontainer.custom_minimum_size = Vector2(maxf(320.0, screen_size.x - float(margins["left"]) - absf(float(margins["right"]))), 0.0)`;
if (!text.includes(resizeFrom)) throw new Error('resize insertion point not found');
text = text.replace(resizeFrom, resizeTo);

fs.writeFileSync(path, text, { encoding: 'utf8' });
