function TCI_Fn(_key) { return method(undefined, asset_get_index(_key)); }

function TCI_Record(_db, _row) {
    var _fields = variable_global_get("__STR_E_" + _db + "_DATA");
    var _keys = variable_struct_get_names(_fields), _values = {};
    for (var _i = 0; _i < array_length(_keys); _i++) {
        var _name = _keys[_i], _v = _row[variable_struct_get(_fields,_name)];
        if (!is_undefined(_v) && _v != 0) variable_struct_set(_values,_name,_v);
    }
    show_debug_message("TCI " + _db + " " + json_stringify(_values));
}
OnModLoad(function() { global.TCI = {frame:0,tick:0}; });
OnModUpdate(function() {
    var _q = global.TCI;
    _q.frame++;
    if (_q.frame == 24) {
        var _items = variable_global_get("__DB_ITEM"), _npcs = variable_global_get("__DB_NPC");
        var _ammo = variable_global_get("__DB_AMMO"), _mob = variable_global_get("__DB_MOB");
        show_debug_message("TCI NPCcount " + string(array_length(_npcs)));
        for (var _i=0; _i<array_length(_items); _i++) {
            var _row = _items[_i];
            if (!is_array(_row)) continue;
            if (_row[1]=="pocket_merchant" || _row[1]=="ghost_whistle") TCI_Record("ITEM",_row);
            if (array_get_index(["wood","string","feather","copper_bar","copper_ingot","fiber","iron_bar","shell"],_row[1])>=0) show_debug_message("TCI material " + string([_i,_row[1],_row[2]]));
        }
        for (var _i=0; _i<array_length(_npcs); _i++) {
            var _row=_npcs[_i];
            if (!is_array(_row)) continue;
            if (array_get_index(["fisherman","nurse","wandering_merchant","wandering_merman","scientist","librarian"],_row[1])>=0) TCI_Record("NPC",_row);
        }
        for (var _i=0; _i<array_length(_ammo); _i++) {
            var _row=_ammo[_i];
            if (!is_array(_row)) continue;
            if (string_pos("magic",_row[1]) || string_pos("bolt",_row[1]) || string_pos("arrow",_row[1]) || string_pos("feather",_row[1])) show_debug_message("TCI ammo " + string([_i,_row[1]]));
        }
        for (var _i=0; _i<array_length(_mob); _i++) {
            var _row=_mob[_i];
            if (is_array(_row) && (_i<22 || string_pos("rabbit",_row[1]))) show_debug_message("TCI mob " + string([_i,_row[1]]));
        }
        var _info = variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@";
        _info.mainIslandName="@QA_WORLD_SLOT@";
        TCI_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    if (_q.tick == 60) {
        show_debug_message("TCI player " + string([_p.x,_p.y,_p.netRegion,WORLD.islandID,_p.team,_p.canUseActions]));
        var _obj = asset_get_index("objNPC");
        for (var _i=0; _i<instance_number(_obj); _i++) {
            var _n=instance_find(_obj,_i);
            show_debug_message("TCI npc " + string([_n.npcID, _n.x,_n.y,_n.hp,_n.team,_n.netRegion]));
            if (_i==0) show_debug_message("TCI nvars " + json_stringify(variable_instance_get_names(_n)));
        }
        for (var _i=0; _i<min(3,instance_number(objMob)); _i++) {
            var _m=instance_find(objMob,_i);
            show_debug_message("TCI nearby " + string([_m.mobID,_m.team,_m.isDead,_m.hp,_m.isCritter,_m.netRegion]));
        }
        var _keys = ["__NPCS","__NPC","__NPC_ARRAY","__DICTIONARY_DB_NPC__","__NPC_DATA","__PLAYER_NPC","__DB_NPC","__NPCS_DATA","__NPC_STRUCT","__NPC_PLAYER_DATA"];
        for (var _i=0; _i<array_length(_keys); _i++) {
            var _key=_keys[_i]; if (!variable_global_exists(_key)) continue;
            var _v=variable_global_get(_key);
            show_debug_message("TCI globals " + string([_key, typeof(_v), is_array(_v) ? array_length(_v) : 0]));
            if (is_array(_v) && array_length(_v)>0) show_debug_message("TCI row " + string_copy(json_stringify(_v[0]),1,420));
        }
        show_debug_message("QOLPROBE_DONE");
        game_end();
    }
});
