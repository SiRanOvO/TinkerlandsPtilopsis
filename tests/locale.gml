OnModLoad(function() { global.TCL={frame:0,language:-1,count:0}; });
OnModUpdate(function() {
    var _q=global.TCL;
    _q.frame++;
    if (_q.frame==45) {
        var _list=ModInstance.Find("ModList");
        if (ModInstance.Exists(_list)) _list.mlOpen=true;
    }
    if (_q.frame<60) return;
    var _phase=(_q.frame-60) mod 25;
    if (_phase==0) {
        _q.language++;
        if (_q.language>=10) {
            show_debug_message("QOLPROBE_DONE");
            game_end();return;
        }
        method(undefined,asset_get_index("change_language"))(_q.language);
    }
    if (_phase!=18) return;
    var _zh=_q.language==7 || _q.language==8;
    var _npc=variable_global_get("__DB_NPC"), _items=variable_global_get("__DB_ITEM");
    var _n=0, _b=0, _name="", _text="", _bell="", _desc="", _id=-1;
    var _fields=variable_global_get("__STR_E_NPC_DATA");
    for (var _i=0; _i<array_length(_npc); _i++) {
        var _v=_npc[_i];
        if (!is_array(_v) || _v[1]!="TrailCompanion@partner") continue;
        _n++; _name=_v[_fields.name]; _text=_v[_fields.first_dialogue];
    }
    for (var _i=0; _i<array_length(_items); _i++) {
        var _v=_items[_i];
        if (!is_array(_v) || _v[1]!="TrailCompanion@bell") continue;
        _b++; _bell=_v[2]; _desc=_v[E_ITEM_DATA.description]; _id=_i;
    }
    var _recipes=variable_global_get("__DB_RECIPE"), _r=0;
    for (var _i=0;_i<array_length(_recipes);_i++) {
        var _v=_recipes[_i];
        if (is_array(_v) && _v[1]=="TrailCompanion@make_bell" && _v[2]=="TrailCompanion@bell" &&
            ds_map_find_value(variable_global_get("__DICTIONARY_DB_ITEM__"),_v[2])==_id) _r++;
    }
    var _art=global.TrailCompanion.art;
    var _ok=_q.language==variable_global_get("__LANG_ENUM") && _n==1 && _b==1 && _r==1 &&
        _items[_id][E_ITEM_DATA.icon]==_art.manual && _items[_id][E_ITEM_DATA.ingame_sprite]==_art.manual &&
        _name==(_zh?"白面鸮":"Ptilopsis") && _bell==(_zh?"白面鸮的信物":"Ptilopsis's Token") &&
        string_pos(_zh?"莱茵生命":"Rhine Lab",_text)>0 && string_pos(_zh?"离队":"dismiss",_desc)>0 &&
        string_pos(_name,_desc)>0;
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+"locale "+string([_q.language,_n,_b,_r,_name,_bell,_text,_desc]));
    if (!_ok) game_end();
});
OnModDrawGUIEnd(function() {
    var _q=global.TCL;
    if (_q.frame!=78 && _q.frame!=278) return;
    var _list=ModInstance.Find("ModList");
    if (!ModInstance.Exists(_list)) return;
    var _matches=0;
    for (var _i=0;_i<array_length(_list.mlLabels);_i++) {
        if (string_pos("Ptilopsis_",_list.mlLabels[_i])==1 && string_pos("Ptilopsis_Among_the_Clouds_",_list.mlFiles[_i])==1) _matches++;
    }
    show_debug_message((_matches==1 ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+"one named companion package on ModList");
    screen_save("@QA_GAME@mod-list-"+string(_q.language)+".png");
});
