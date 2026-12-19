// A single registry is shared by v1 participants, independent of ZIP load order.
function TrailCompanion_Hub() {
    if (!variable_global_exists("__SiRanLib_v1")) {
        variable_global_set("__SiRanLib_v1", {keys:{}, owner:"", listeners:{}, bridge:"", notices:[]});
    }
    return variable_global_get("__SiRanLib_v1");
}

function TrailCompanion_KeyOwner(_code) {
    return variable_struct_get(TrailCompanion_Hub().keys, string(_code)) ?? "";
}

function TrailCompanion_KeyName(_code) { return _code == 0 ? "-" : "F" + string(_code-111); }

function TrailCompanion_Bind(_p, _code) {
    var _hub = TrailCompanion_Hub();
    if (_code < 112 || _code > 123 || floor(_code) != _code) return false;
    var _owner = TrailCompanion_KeyOwner(_code);
    if (_owner != "" && _owner != "TrailCompanion") return false;
    if (_p.shortcut != 0) variable_struct_remove(_hub.keys, string(_p.shortcut));
    variable_struct_set(_hub.keys, string(_code), "TrailCompanion");
    _p.shortcut = _code;
    return true;
}

function TrailCompanion_RegisterPanel(_p, _preferred) {
    var _hub = TrailCompanion_Hub();
    _p.shortcut = 0; _p.binding = false;
    ini_open("TrailCompanion.ini");
    var _requested = ini_read_real("keyboard", "panel", _preferred);
    ini_close();
    if (TrailCompanion_Bind(_p, _requested)) return;
    // Avoid assigning F6 automatically. The installed QoL uses it for reforging.
    var _choices = [118,119,120,121,112,113,114,115,116,122,123,117];
    for (var _i = 0; _i < array_length(_choices); _i++) if (TrailCompanion_Bind(_p, _choices[_i])) break;
    array_push(_hub.notices, {client:"TrailCompanion", code:_p.shortcut, expiresAt:0, font:undefined});
    show_debug_message("SIRAN_BIND " + json_stringify({client:"TrailCompanion", requested:_requested, owner:TrailCompanion_KeyOwner(_requested), assigned:_p.shortcut}));
}

// Show reassigned keys in sequence after entering the world, not on the title screen.
function TrailCompanion_KeyNotice(_hub) {
    if (array_length(_hub.notices)==0 || !instance_exists(MY_PLAYER) || !MINIMAP.initialized) return;
    var _entry = _hub.notices[0];
    if (_entry.expiresAt == 0) _entry.expiresAt = get_timer() + 5000000;
    if (_entry.expiresAt <= get_timer() || (_entry.code != 0 && TrailCompanion_KeyOwner(_entry.code) != _entry.client)) {
        array_delete(_hub.notices,0,1); return;
    }
    if (_hub.owner != "" || MINIMAP.fullscreen) return;
    var _cn = TrailCompanion_Chinese(), _gw = display_get_gui_width(), _gh = display_get_gui_height();
    var _z = min(_gw/800,_gh/450), _top = round(_gh*0.16);
    var _msg = _entry.client + (_cn ? "   快捷键已改为 " : "   Shortcut changed to ") + TrailCompanion_KeyName(_entry.code);
    if (_entry.code == 0) _msg = _entry.client + (_cn ? "   没有可用快捷键" : "   No free shortcut");
    if (_cn && _entry.font != variable_global_get("__FONTS").normal) {
        var _ensure = method(undefined,asset_get_index("font_ttf_ensure"));
        _ensure(_msg,variable_global_get("__FONTS").normalString);
        _entry.font = variable_global_get("__FONTS").normal;
    }
    var _old = draw_get_color(), _alpha = draw_get_alpha(), _gold = make_color_rgb(255,218,150);
    var _w = min(_gw-16*_z, max(224, 12*string_length(_msg))*_z);
    TrailCompanion_UIFill([(_gw-_w)/2,_top,_w,26*_z],make_color_rgb(43,33,58));
    GUI.DrawText(_gw/2,_top+13*_z,_msg,5,_gold,1,1.18*_z);
    draw_set_color(_old); draw_set_alpha(_alpha);
}

// Call these two functions for custom modal panels that use the same input policy.
function TrailCompanion_AcquireUI() {
    var _hub = TrailCompanion_Hub();
    if (_hub.owner != "" && _hub.owner != "TrailCompanion") return false;
    _hub.owner = "TrailCompanion";
    return true;
}

function TrailCompanion_ReleaseUI() {
    var _hub = TrailCompanion_Hub();
    if (_hub.owner == "TrailCompanion") _hub.owner = "";
}

function TrailCompanion_BindLayout(_p) {
    var _z = _p.z;
    _p.keyButton = [_p.x+190*_z, _p.y+11*_z, 41*_z, 22*_z];
    _p.keyCells = [];
    for (var _i = 0; _i < 12; _i++) {
        array_push(_p.keyCells, [_p.x+(16+71*(_i mod 4))*_z,_p.y+(66+36*(_i div 4))*_z,66*_z,30*_z]);
    }
}

function TrailCompanion_EditBinding(_p, _escape) {
    var _u = _p.pointer;
    if (_escape || TrailCompanion_UIClick(_u, _p.cancel)) { _p.binding = false; return; }
    for (var _i = 0; _i < 12; _i++) {
        var _code = 112 + _i;
        if (TrailCompanion_UIClick(_u, _p.keyCells[_i]) || keyboard_check_pressed(_code)) {
            _p.conflict = TrailCompanion_KeyOwner(_code);
            if (_p.conflict == "" || _p.conflict == "TrailCompanion") {
                _p.pendingKey = _code; _p.binding = false; _p.conflict = "";
            }
            return;
        }
    }
}

function TrailCompanion_DrawBinding(_p) {
    var _cn = _p.lang == 1, _z = _p.z, _x = _p.x+16*_z, _u = _p.pointer;
    var _gold = make_color_rgb(251,209,137), _muted = make_color_rgb(210,195,221);
    var _title = _cn ? "窗口快捷键" : "Panel shortcut";
    var _hint = _cn ? "选择按键，返回后点保存生效" : "Choose a key, then Save on the panel";
    GUI.DrawText(_x, _p.y+22*_z, _title, 4, _gold, 1, 1.46*_z);
    GUI.DrawText(_x, _p.y+45*_z, _hint, 4, _muted, 1, 1.07*_z);
    var _status = _p.conflict;
    for (var _i = 0; _i < 12; _i++) {
        var _code = 112+_i, _owner = TrailCompanion_KeyOwner(_code), _rect = _p.keyCells[_i];
        var _free = _owner == "" || _owner == "TrailCompanion";
        if (!_free && TrailCompanion_Hit(_u.mx, _u.my, _rect)) _status = _owner;
        TrailCompanion_UIButton(_u, _rect, TrailCompanion_KeyName(_code), 1.28*_z, _free);
        if (_p.pendingKey == _code) TrailCompanion_UIFill([_rect[0], _rect[1]+_rect[3]-3*_z, _rect[2], 3*_z], _gold);
    }
    var _msg = _status == "" ? ("TrailCompanion   /   " + TrailCompanion_KeyName(_p.pendingKey)) : ((_cn ? "已占用  " : "In use by  ") + _status);
    GUI.DrawText(_x, _p.y+190*_z, _msg, 4, _status == "" ? _muted : _gold, 1, 1.16*_z);
    TrailCompanion_UIButton(_u, _p.cancel, _cn ? "返回" : "Back", 1.16*_z);
}

// Gameplay reads panel.saved, while the open panel edits a separate draft.
function TrailCompanion_CreatePanel(_titles, _hints, _options, _preferred = 118) {
    var _p = {open:false, font:undefined, locale:-1, skin:asset_get_index("sprGUI9SliceShop"),
        titles:_titles, hints:_hints, options:_options, saved:{}};
    TrailCompanion_ReadSettings(_p, _options);
    TrailCompanion_RegisterPanel(_p, _preferred);
    TrailCompanion_PublishChoices(_p);
    return _p;
}

function TrailCompanion_PublishChoices(_p) {
    for (var _i = 0; _i < array_length(_p.options); _i++) {
        var _o = _p.options[_i];
        variable_struct_set(_p.saved, _o.key, _o.value);
    }
}

function TrailCompanion_Layout(_p) {
    var _z = _p.z;
    _p.bounds = [_p.x, _p.y, _p.w, _p.h];
    _p.title = [_p.x, _p.y, _p.w, 38*_z];
    _p.field = [_p.x+16*_z, _p.y+40*_z, 280*_z, 27*_z];
    _p.view = [_p.x+16*_z, _p.y+75*_z, 280*_z, 130*_z];
    _p.reset = [_p.x+16*_z, _p.y+216*_z, 92*_z, 27*_z];
    _p.cancel = [_p.x+128*_z, _p.y+216*_z, 79*_z, 27*_z];
    _p.save = [_p.x+217*_z, _p.y+216*_z, 79*_z, 27*_z];
    TrailCompanion_BindLayout(_p);
}

function TrailCompanion_Resize(_p) {
    _p.gw = display_get_gui_width(); _p.gh = display_get_gui_height();
    _p.z = min(_p.gw / 800, _p.gh / 450);
    _p.w = 312*_p.z; _p.h = 259*_p.z;
    _p.list.bar = 9*_p.z;
    TrailCompanion_PlacePanel(_p, _p.gw, _p.gh);
    TrailCompanion_Layout(_p);
}

function TrailCompanion_Open(_p) {
    if (!TrailCompanion_AcquireUI()) return false;
    _p.pendingKey = _p.shortcut; _p.binding = false; _p.conflict = "";
    for (var _i = 0; _i < array_length(_p.options); _i++) {
        var _o = _p.options[_i];
        _o.value = variable_struct_get(_p.saved, _o.key);
    }
    _p.pointer = TrailCompanion_UIPointer();
    _p.list = TrailCompanion_UIList("choices", 5, 9); _p.search = TrailCompanion_Search();
    _p.lang = TrailCompanion_Chinese() ? 1 : 0;
    TrailCompanion_Resize(_p);
    _p.open = true;
    return true;
}

function TrailCompanion_Handle(_p, _outside, _escape) {
    var _u = _p.pointer, _s = _p.search;
    if (_u.closing) return;
    if (_p.binding) { TrailCompanion_EditBinding(_p, _escape); return; }
    var _editing = TrailCompanion_UISearch(_s, _u, _p.field, _outside, _escape);
    _p.lang = TrailCompanion_Chinese() ? 1 : 0;
    var _rows = TrailCompanion_Filter(_s, _p.list, _p.options, _p.lang);
    if (_editing) { _u.press = false; _u.wheel = 0; }
    if (TrailCompanion_UIClick(_u, _p.keyButton)) { _p.binding = true; _p.conflict = ""; return; }
    if (!_editing && (_escape || TrailCompanion_UIClick(_u, _p.cancel))) { _u.closing = true; return; }
    if (TrailCompanion_UIClick(_u, _p.save)) {
        if (_p.pendingKey != _p.shortcut && !TrailCompanion_Bind(_p, _p.pendingKey)) {
            _p.binding = true; _p.conflict = TrailCompanion_KeyOwner(_p.pendingKey); return;
        }
        TrailCompanion_WriteSettings(_p, _p.options);
        TrailCompanion_PublishChoices(_p);
        _u.closing = true; return;
    }
    if (TrailCompanion_UIClick(_u, _p.reset)) {
        TrailCompanion_ResetSettings(_p, _p.options);
        _s.query = ""; _p.list.first = 0;
        _rows = TrailCompanion_Filter(_s, _p.list, _p.options, _p.lang);
        TrailCompanion_Layout(_p);
    }
    TrailCompanion_UIDragWindow(_u, _p, _p.title, _p.gw, _p.gh);
    if (_p.bounds[0] != _p.x || _p.bounds[1] != _p.y) TrailCompanion_Layout(_p);
    var _chosen = TrailCompanion_UIScroll(_u, _p.list, _p.view, array_length(_rows));
    if (_chosen >= 0) {
        var _item = _p.options[_rows[_chosen]];
        _item.value = !_item.value;
    }
}

function TrailCompanion_Step(_p, _toggle) {
    var _player = MY_PLAYER;
    if (!instance_exists(_player) || _player.isDead || !MINIMAP.initialized || MINIMAP.fullscreen
        || instance_exists(objGUIMenuController) || instance_exists(objGUICodexController)
        || instance_exists(objGUIShopController) || instance_exists(objGUICraftingController)) {
        if (_p.open) { TrailCompanion_BlurSearch(_p.search); _p.open = false; TrailCompanion_ReleaseUI(); }
        return;
    }
    if (!_p.open) {
        if (!_toggle || instance_exists(objGUITextInput) || !TrailCompanion_Open(_p)) return;
    } else if (_toggle && !_p.binding && !instance_exists(objGUITextInput)) _p.pointer.closing = true;
    if (_p.gw != display_get_gui_width() || _p.gh != display_get_gui_height()) TrailCompanion_Resize(_p);
    var _esc = keyboard_check_pressed(vk_escape);
    if (_esc || keyboard_check(vk_escape) || keyboard_check_released(vk_escape)) {
        TrailCompanion_ClearActions(["__K_PAUSE_PRESSED"]);
        if (_p.pointer.closing) return;
    }
    _p.open = TrailCompanion_UIMouse(_p.pointer, _p.bounds);
    if (!_p.open) { TrailCompanion_ReleaseUI(); return; }
    var _outside = !_p.pointer.press && (mouse_check_button_pressed(mb_left) || mouse_check_button_pressed(mb_right));
    TrailCompanion_Handle(_p, _outside, _esc);
}

function TrailCompanion_Draw(_p) {
    var _z = _p.z, _list = _p.list, _v = _p.view, _rows = _p.search.matches, _cn = _p.lang == 1;
    var _fonts = variable_global_get("__FONTS"), _locale = variable_global_get("__LANG_ENUM");
    if (_cn && (_p.font != _fonts.normal || _p.locale != _locale)) {
        var _glyphs = _p.titles[1] + _p.hints[1] + "没有匹配项重置取消保存窗口快捷键选择按键，返回后点保存生效已占用";
        for (var _i = 0; _i < array_length(_p.options); _i++) _glyphs += _p.options[_i].labels[1];
        var _ensure = method(undefined, asset_get_index("font_ttf_ensure"));
        _ensure(_glyphs, _fonts.normalString); _p.font = _fonts.normal;
    }
    _p.locale = _locale;
    var _old = draw_get_color(), _alpha = draw_get_alpha();
    draw_set_color(c_white); draw_set_alpha(1);
    GUI.DrawContainer(_p.x, _p.y, _p.w, _p.h, _p.skin, _z, false);
    if (_p.binding) {
        TrailCompanion_DrawBinding(_p); draw_set_color(_old); draw_set_alpha(_alpha); return;
    }
    TrailCompanion_UIButton(_p.pointer, _p.keyButton, TrailCompanion_KeyName(_p.pendingKey), 1.08*_z);
    var _gold = make_color_rgb(251,209,137), _mint = make_color_rgb(158,248,209), _muted = make_color_rgb(198,183,215);
    var _done = 0, _n = array_length(_p.options);
    for (var _i = 0; _i < _n; _i++) if (_p.options[_i].value) _done++;
    var _title = _p.titles[_p.lang], _progress = string(_done) + " / " + string(_n);
    GUI.DrawText(_v[0], _p.y+22*_z, _title, 4, _gold, 1, 1.54*_z);
    GUI.DrawText(_v[0]+_v[2], _p.y+22*_z, _progress, 6, _mint, 1, 1.2*_z);
    TrailCompanion_UIDrawSearch(_p.search, _p.field, _p.hints[_p.lang], _z);
    TrailCompanion_UIFill(_v, make_color_rgb(46,36,62));
    if (array_length(_rows) == 0) GUI.DrawText(_v[0]+140*_z, _v[1]+65*_z, _cn ? "没有匹配项" : "No matches", 5, _muted, 1, 1.2*_z);
    var _width = is_undefined(_list.thumb) ? 280 : 267;
    for (var _i = 0; _i < min(_list.visible, array_length(_rows)-_list.first); _i++) {
        var _index = _list.first+_i, _option = _p.options[_rows[_index]], _top = _v[1]+26*_z*_i;
        if (_list.hovered == _index) TrailCompanion_UIFill([_v[0],_top,_width*_z,26*_z], make_color_rgb(80,63,101));
        else if (_i mod 2 == 1) TrailCompanion_UIFill([_v[0],_top,_width*_z,26*_z], make_color_rgb(52,41,70));
        var _label = _option.labels[_p.lang];
        GUI.DrawText(_v[0]+10*_z, _top+13*_z, _label, 4, _option.value ? _mint : c_white, 1, 1.2*_z);
        TrailCompanion_UIDrawSwitch(_v[0]+(_width-33)*_z, _top+7*_z, _z, _option.value);
    }
    TrailCompanion_UIDrawScroll(_list);
    TrailCompanion_UIButton(_p.pointer, _p.reset, _cn ? "重置" : "Reset", 1.16*_z);
    TrailCompanion_UIButton(_p.pointer, _p.cancel, _cn ? "取消" : "Cancel", 1.16*_z);
    TrailCompanion_UIButton(_p.pointer, _p.save, _cn ? "保存" : "Save", 1.16*_z);
    draw_set_color(_old); draw_set_alpha(_alpha);
}

