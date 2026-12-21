// Run on the 500 HP / 300 MP fixture. No player attack, minion or damage override.
function TCA_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TCA_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TCA_Target(_p,_key) {
    var _db=variable_global_get("__DB_MOB");
    for (var _i=1;_i<array_length(_db);_i++) {
        if (!is_array(_db[_i]) || _db[_i][1]!=_key) continue;
        var _mob=TCA_Fn("create_mob")(_p.x+80,_p.y,_i);
        _mob.canMove=false;
        _mob.aiUpdateEnabled=false;
        _mob.despawnEnabled=false;
        return _mob;
    }
    return noone;
}
OnModLoad(function(){global.TCA={frame:0,tick:0,hits:[],shot:""};});
OnModUpdate(function(){
    var _q=global.TCA;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TCA_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick,_bag=variable_global_get("__INVENTORY"),_s=global.TrailCompanion;
    if (_t<50) return;
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    if (_t==50) {
        if (!TCA_Check(_p.hpMax==500 && _p.mpMax==300 && !_s.active && !_s.quiet &&
            TCA_Fn("npc_get_amity")(_s.index)<60,"500 HP / 300 MP before the first promotion")) return;
        var _book="TrailCompanion@bell";
        if (!TCA_Check(TCA_Fn("container_count_item")(_bag,_book)==1,"one saved token in the original bag")) return;
        var _slot=variable_global_get("__QUICKSLOT");
        show_debug_message("QUICK "+string(variable_struct_get_names(_slot)));
        for(var _i=0;_i<10;_i++) {
            var _item=Container.GetItem(_bag,_i,0);
            if (!is_undefined(_item) && Item.GetProperty(_item,E_ITEM_DATA.id)==_book) {
                _slot.selected=_i;_slot.selectedShow=_i;
                show_debug_message("BOOK "+string([_i,Item.GetProperty(_item,E_ITEM_DATA.name)]));
                break;
            }
        }
        Entity.SetPosition(_p,1480,1752);
        _p.hp=_p.hpMax; _p.mp=_p.mpMax;
    }
    if (_t==110 || _t==111) {
        if (_t==110 && !TCA_Check(Item.GetProperty(_p.equippedItem,E_ITEM_DATA.id)=="TrailCompanion@bell",
            "previously saved token equipped without crafting a replacement"))return;
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t==190 && !TCA_Check(instance_exists(_s.actor),"the existing token summoned Ptilopsis"))return;
    if (_t>=200 && _t<920) {
        var _part=(_t-200) div 360, _phase=(_t-200) mod 360;
        if (_phase==0) {
            _q.name=_part==0?"salamander":"sun_lion";
            _q.enemy=TCA_Target(_p,_q.name);
            if (!TCA_Check(instance_exists(_q.enemy) && _q.enemy.defense==(_part==0?40:50),
                "native target "+_q.name+" with original defence")) return;
            _q.last=_q.enemy.hp; _q.defence=_q.enemy.defense; _q.hits=[];
        }
        if (instance_exists(_q.enemy) && _q.enemy.hp>0 && _q.enemy.hp<_q.last) {
            array_push(_q.hits,_q.last-_q.enemy.hp);
            _q.last=_q.enemy.hp;
            if (array_length(_q.hits)==2) _q.shot=_q.name;
        }
        if (_phase==359) {
            show_debug_message("DAMAGE "+string([_q.name,_q.defence,_q.hits]));
            var _ok=array_length(_q.hits)>=4;
            for (var _i=0;_i<array_length(_q.hits);_i++) if (_q.hits[_i]<=1) _ok=false;
            if (!TCA_Check(_ok,"multiple hits above chip damage against "+_q.name))return;
            if (instance_exists(_q.enemy)) instance_destroy(_q.enemy);
        }
    }
    if (_t==990) {_p.hp=250;_p.mp=120;_q.last=250;_q.notes=0;}
    if (_t>=990) {
        method(_p,asset_get_index("entity_regen_stop_all"))();
        if (_p.hp!=_q.last) {
            _q.notes++; _q.last=_p.hp;
            show_debug_message("AID "+string([_q.notes,_p.hp,_p.mp]));
            if (_q.notes==3) _q.shot="aid";
        }
    }
    if (_t==1130) {
        if (!TCA_Check(_q.notes==3 && _p.hp==500 && _p.mp==240,"first aid restores 250 HP and 120 MP in three pulses")) return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TCA;
    if (_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
