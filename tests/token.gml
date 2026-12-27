// savegame01: one favorited token in (6,0), free space in (0,1).
// Load before ModList completes, then restart normally with the saved pair.
OnModLoad(function() {
    global.TokenQA={frame:0,tick:0,reload:file_exists("@QA_GAME@second-run"),hover:"",shot:""};
});

function TokenQA_Hover() {
    var _slot=global.TokenQA.hover;
    if (_slot=="") return;
    variable_global_set("__MOUSE_WINDOW_X__",_slot=="old"?577:334);
    variable_global_set("__MOUSE_WINDOW_Y__",_slot=="old"?330:389);
}

function TokenQA_Check(_bag,_old,_language) {
    var _x=_old?6:0, _y=_old?0:1;
    var _item=Container.GetItem(_bag,_x,_y);
    var _zh=_language==7 || _language==8;
    var _name=_zh?"白面鸮的信物":"Ptilopsis's Token";
    var _desc=_zh?"召唤白面鸮或让她离队。":"Summon or dismiss Ptilopsis.";
    var _key="TrailCompanion@bell";
    var _db=method(undefined,asset_get_index("db_item"));
    var _icon=_db(_key,E_ITEM_DATA.icon);
    var _ok=variable_global_get("__LANG_ENUM")==_language && !is_undefined(_item) &&
        Item.GetProperty(_item,E_ITEM_DATA.id)==_key &&
        Item.GetProperty(_item,E_ITEM_DATA.name)==_name && _db(_key,E_ITEM_DATA.name)==_name &&
        Item.GetProperty(_item,E_ITEM_DATA.description)==_desc && _db(_key,E_ITEM_DATA.description)==_desc &&
        _icon==global.TrailCompanion.art.manual && Item.GetProperty(_item,E_ITEM_DATA.icon)==_icon &&
        Item.GetProperty(_item,E_ITEM_DATA.ingame_sprite)==_icon;
    var _items=json_parse(Container.Export(_bag)).items, _found=false;
    for (var _i=0; _i<array_length(_items); _i++) {
        var _entry=_items[_i];
        if (_entry[0]!=_key || _entry[1]!=_x || _entry[2]!=_y) continue;
        _found=_entry[3]==1 && _entry[6]==_old;
        show_debug_message("TOKEN_SLOT "+string([_entry[0],_x,_y,_entry[3],_entry[6]]));
    }
    show_debug_message((_ok && _found?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+"token "+
        string([global.TokenQA.tick,_x,_y,_language,_name,_desc]));
}

OnModDraw(function(){TokenQA_Hover();});
OnModDrawGUIEnd(function(){
    var _q=global.TokenQA;
    if (_q.shot=="") return;
    var _queue=variable_global_get("__CONTAINER_SURFACE_ITEM_QUEUE");
    var _bag=variable_global_get("__INVENTORY");
    var _x=_q.hover=="old"?6:0, _y=_q.hover=="old"?0:1;
    var _target=Container.GetItem(_bag,_x,_y);
    var _match=is_struct(_queue) && _queue.itemMap==_target;
    show_debug_message((_match?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+"hover "+_q.shot);
});

OnModUpdate(function(){
    var _q=global.TokenQA;
    _q.frame++;
    if (_q.frame==(_q.reload?24:9)) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        method(undefined,asset_get_index("game_load_save"))("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _p.canBeDamaged=false;
    _q.tick++;
    var _t=_q.tick, _bag=variable_global_get("__INVENTORY");
    if (_t==10 || _t==65) TokenQA_Check(_bag,true,8);
    if (_t==70) {
        if (!_q.reload) method(undefined,asset_get_index("container_item_add_position"))(0,1,"TrailCompanion@bell",_bag,1);
        TokenQA_Check(_bag,false,8);
        method(undefined,asset_get_index("container_open"))(_bag);
    }
    if (_t<90) return;
    // The native tooltip is drawn after the final mod GUI callback.
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
    var _phases=_q.reload?[8]:[8,0,7,1,2,3,4,5,6,9,8];
    var _index=floor((_t-90)/88), _part=(_t-90) mod 88;
    if (_index>=array_length(_phases)) {
        if (_part==0 && _index==array_length(_phases)) {
            _q.hover="";
            method(undefined,asset_get_index("container_close_all"))();
            if (!_q.reload) method(undefined,asset_get_index("player_save"))();
        }
        if (_q.reload || _index>array_length(_phases)) {
            show_debug_message("QOLPROBE_DONE");game_end();
        }
        return;
    }
    // Keep the pointer on the new token while a later mod changes language.
    if (_index>0 && _part==0) method(undefined,asset_get_index("change_language"))(_phases[_index]);
    _q.hover=(_part<3 || _part>=46)?"new":"old";
    TokenQA_Hover();
    if (_part==43 || _part==85) {
        var _label=_q.reload?"reload":string(_index)+"-"+string(_phases[_index]);
        if (_phases[_index]==8 || _phases[_index]==0 || _phases[_index]==7) _q.shot=_label+"-"+_q.hover;
        TokenQA_Check(_bag,_q.hover=="old",_phases[_index]);
    }
});
