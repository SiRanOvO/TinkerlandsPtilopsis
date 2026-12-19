// Use current database rows, not cached labels or IDs from an earlier load.
function TrailCompanion_Item(_key) {
    var _db = variable_global_get("__DB_ITEM"), _i = _key;
    if (is_string(_key)) {
        var _hub = TrailCompanion_Hub();
        if (!variable_struct_exists(_hub, "itemIndex") || _hub.itemCount != array_length(_db)) {
            _hub.itemCount = array_length(_db); _hub.itemIndex = {};
        }
        _i = variable_struct_get(_hub.itemIndex, _key);
        if (is_undefined(_i) || !is_array(_db[_i]) || _db[_i][1] != _key) {
            for (var _j=1; _j<array_length(_db); _j++) {
                var _candidate = _db[_j];
                if (!is_array(_candidate) || _candidate[1] != _key) continue;
                variable_struct_set(_hub.itemIndex, _key, _j);
                _i = _j; break;
            }
        }
    }
    if (!is_real(_i) || _i <= 0 || _i != floor(_i) || _i >= array_length(_db)) return undefined;
    var _row = _db[_i];
    if (!is_array(_row) || (is_string(_key) && _row[1] != _key && _row[0] != _key)) return undefined;
    var _fields = variable_global_get("__STR_E_ITEM_DATA");
    var _label = _row[2];
    if (string_pos("{$refMob}", _label) > 0) {
        var _mob = variable_global_get("__DB_MOB")[_row[_fields.ref_mob]];
        _label = string_replace_all(_label, "{$refMob}", _mob[variable_global_get("__STR_E_MOB_DATA").name]);
    }
    return {id:_row[0], key:_row[1], label:_label, icon:_row[5], stack:_row[_fields.quantity_max],
        tier:_row[_fields.drop_text_color]};
}

function TrailCompanion_BagCount(_key) {
    var _item = TrailCompanion_Item(_key);
    if (is_undefined(_item) || !TrailCompanion_SessionReady()) return undefined;
    var _count = method(undefined, asset_get_index("container_count_item"));
    return _count(variable_global_get("__INVENTORY"), _item.id);
}

// Signed quantities. Insert at most one stack per native call and stop on partial acceptance.
function TrailCompanion_BagChange(_key, _delta) {
    if (!TrailCompanion_SessionReady()) return {status:"unavailable", moved:0};
    var _item = TrailCompanion_Item(_key);
    if (is_undefined(_item)) return {status:"unknown", moved:0};
    if (!is_real(_delta) || _delta == 0 || _delta != floor(_delta)) return {status:"invalid", moved:0};
    if (_item.stack <= 1 || _item.key == "recipe_blueprint" || !is_real(_item.id)) return {status:"unsupported", moved:0};
    var _bag = variable_global_get("__INVENTORY"), _id = _item.id;
    var _count = method(undefined, asset_get_index("container_count_item"));
    var _before = _count(_bag, _id);
    if (_before + _delta < 0) return {status:"insufficient", moved:0};
    if (_before > 0) {
        var _contents = json_parse(Container.Export(_bag)).items;
        for (var _i = 0; _i < array_length(_contents); _i++) {
            var _entry = _contents[_i];
            if (_entry[0] == _id && (_entry[4] != 0 || !is_undefined(_entry[5]) || _entry[6]))
                return {status:"protected", moved:0};
        }
    }
    if (_delta > 0) {
        var _add = method(undefined, asset_get_index("container_item_add"));
        var _left = _delta, _last = _before;
        while (_left > 0) {
            var _batch = min(_left, _item.stack);
            _add(_id, _bag, _batch);
            _left -= _batch;
            if (_left <= 0) break;
            var _total = _count(_bag, _id);
            if (_total - _last != _batch) break;
            _last = _total;
        }
    } else {
        var _remove = method(undefined, asset_get_index("container_item_delete_up_to_quantity"));
        _remove(_bag, _id, -_delta);
    }
    var _changed = _count(_bag, _id) - _before;
    var _result = {status:_changed == _delta ? "ok" : (_changed == 0 && _delta > 0 ? "full" : "partial"),
        moved:_changed, before:_before, after:_before+_changed};
    if (_changed != 0) TrailCompanion_Emit("bag.change", {client:"TrailCompanion", key:_item.key, moved:_changed, after:_result.after});
    return _result;
}

// SiRanLib palette for the native drop_text_color labels.
function TrailCompanion_ItemColor(_tier) {
    switch (_tier) {
        case "Tier 1": return make_color_rgb(116,223,166);
        case "Tier 2": return make_color_rgb(112,197,255);
        case "Tier 3": return make_color_rgb(199,152,250);
        case "Tier 4": return make_color_rgb(255,137,162);
        case "Tier 5": return make_color_rgb(253,205,108);
    }
    return make_color_rgb(214,203,224);
}

function TrailCompanion_ItemSlot(_item, _amount, _r, _mx, _my) {
    var _hot = TrailCompanion_Hit(_mx, _my, _r), _z = min(_r[2], _r[3])/44;
    var _old = draw_get_color(), _a = draw_get_alpha();
    draw_set_alpha(1); draw_set_color(c_white);
    TrailCompanion_UIFill(_r, _hot ? make_color_rgb(255,222,155) : TrailCompanion_ItemColor(_item.tier));
    TrailCompanion_UIFill([_r[0]+2*_z, _r[1]+2*_z, _r[2]-4*_z, _r[3]-4*_z],
        _hot ? make_color_rgb(92,76,111) : make_color_rgb(48,38,65));
    var _sprite = _item.icon;
    if (sprite_exists(_sprite)) {
        var _w = sprite_get_width(_sprite), _h = sprite_get_height(_sprite), _s = 24*_z/max(_w,_h);
        var _cx = _r[0]+_r[2]/2+(sprite_get_xoffset(_sprite)-_w/2)*_s;
        var _cy = _r[1]+_r[3]/2-4*_z+(sprite_get_yoffset(_sprite)-_h/2)*_s;
        draw_sprite_ext(_sprite,0,_cx,_cy,_s,_s,0,c_white,1);
    }
    var _text = string(_amount);
    GUI.DrawText(_r[0]+_r[2]-5*_z, _r[1]+_r[3]-8*_z, _text, 6, c_white, 1, 1.08*_z);
    draw_set_color(_old); draw_set_alpha(_a);
    return _hot;
}

function TrailCompanion_ItemTip(_item, _amount, _mx, _my, _z) {
    var _fonts = variable_global_get("__FONTS"), _cn = TrailCompanion_Chinese();
    var _label = _item.label, _info = (_cn ? "数量  " : "Count  ") + string(_amount)
        + (_cn ? "    堆叠上限  " : "    Stack limit  ") + string(_item.stack);
    if (_cn) {
        var _ensure = method(undefined, asset_get_index("font_ttf_ensure"));
        _ensure(_label + _info, _fonts.normalString);
    }
    var _measure = method(undefined, asset_get_index("scribble"));
    var _scale = method(undefined, asset_get_index("draw_get_text_scale"));
    var _width = 0, _lines = [_label, _info], _scales = [1.31*_z, 1.1*_z];
    for (var _i=0; _i<2; _i++) {
        var _line = _measure("["+_fonts.normalString+"]"+_lines[_i]);
        _line.starting_format(_fonts.normalString, c_white);
        var _pixels = _line.get_width()*_scale(_scales[_i]);
        _scales[_i] *= min(1,(display_get_gui_width()-24*_z)/max(1,_pixels));
        _width = max(_width,_pixels);
    }
    var _r = TrailCompanion_UITipRect(_mx,_my,_width+22*_z,46*_z,display_get_gui_width(),display_get_gui_height(),12*_z);
    var _old = draw_get_color(), _alpha = draw_get_alpha();
    var _ink = TrailCompanion_ItemColor(_item.tier);
    TrailCompanion_UIFill(_r, _ink);
    TrailCompanion_UIFill([_r[0]+1,_r[1]+1,_r[2]-2,_r[3]-2],make_color_rgb(32,24,44));
    GUI.DrawText(_r[0]+10*_z,_r[1]+14*_z,_label,4,_ink,1,_scales[0]);
    GUI.DrawText(_r[0]+10*_z,_r[1]+32*_z,_info,4,c_white,1,_scales[1]);
    draw_set_color(_old); draw_set_alpha(_alpha);
}
