// Compare HP/MP deltas and real time across successive casts in one save.
function TL_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TL_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TL_Offer(_q) {
    if (!_q.between || _q.rank<1 || _q.rank>3) return;
    var _t=_q.between;
    if (_t>=33 && _t<=51) {
        variable_global_set("__MOUSE_WINDOW_X__",633);
        variable_global_set("__MOUSE_WINDOW_Y__",275);
        variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==41);
        variable_global_set("__K_MENU_LEFT_CLICK",_t>=41&&_t<45);
        variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==45);
    }
    if (_t>=70 && _t<=79) {
        variable_global_set("__MOUSE_WINDOW_X__",_q.rank==3?660:558);
        variable_global_set("__MOUSE_WINDOW_Y__",276);
        variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==73);
        variable_global_set("__K_MENU_LEFT_CLICK",_t>=73&&_t<77);
        variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==77);
    }
    // Hover Enkephalin after each training, including the final rank.
    if (_t>=84 && _t<=96) {
        variable_global_set("__MOUSE_WINDOW_X__",display_get_gui_width()/2+13);
        variable_global_set("__MOUSE_WINDOW_Y__",display_get_gui_height()/2+59);
    }
    if (_t==100||_t==101||_t==121||_t==122) variable_global_set("__K_CANCEL_PRESSED",_t==100||_t==121);
}
OnModDraw(function(){TL_Offer(global.TL);});
OnModLoad(function(){
    global.TL={frame:0,tick:0,shot:"",rank:0,between:0,notes:0,prev:0,first:0,
        names:["59","60","M1","M2","M3"],amounts:[20,28,32,36,40],mana:[8,11,13,15,18],
        firstHP:[7,7,8,9,10],counts:[3,12,13,14,20],beats:[.5,.3,.3,.3,.25],cooldowns:[12,16,14,12,10]};
});
OnModUpdate(function(){
    var _q=global.TL; _q.frame++;
    if (_q.frame==25) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@";_info.mainIslandName="@QA_WORLD_SLOT@";TL_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    _q.tick++;
    var _t=_q.tick,_rank=_q.rank,_now=get_timer()/1000000;
    if (_t<50)return;
    _p.inputAllowed=true;_p.canBeDamaged=false;
    var _bag=variable_global_get("__INVENTORY"),_set=TL_Fn("npc_set_amity"),_id=global.TrailCompanion.index;
    if (_t==50) {
        Container.Clear(_bag);
        var _add=TL_Fn("container_item_add_position");
        _add(0,0,"TrailCompanion@bell",_bag,1);
        _add(1,0,1624,_bag,6);_add(2,0,2779,_bag,3);
        _add(3,0,1228,_bag,8);_add(4,0,1945,_bag,6);
        _add(5,0,1327,_bag,1);_add(6,0,1232,_bag,1);_add(7,0,1233,_bag,1);_add(8,0,1234,_bag,1);
        _p.x=1560;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
        _set(_id,59);
    }
    if (_t==110||_t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);variable_global_set("__K_USE_ITEM",_t==110);variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t<220)return;
    if (_t==220) {
        if (!TL_Check(TL_Fn("npc_get_amity")(_id)==59&&_p.hpMax==40&&_p.mpMax==20,"59 amity, 40 HP and 20 MP fixture"))return;
        _p.hp=1;_p.mp=2;_q.last=1;_q.start=_now;
    }
    if (_now-_q.start>142){TL_Check(false,"treatment sequence timeout at "+string(_rank));return;}
    method(_p,asset_get_index("entity_regen_stop_all"))();
    if (_q.between) {
        var _step=_q.between;
        if (_step==1 && _rank==0) _set(_id,60);
        if (_step==1 && _rank==1) { _set(_id,100); TL_Fn("change_language")(0); }
        if (_rank>=1&&_rank<=3) {
            if (_step==12) {
                var _n=global.TrailCompanion.actor;
                _p.x=_n.x+13;_p.y=_n.y+6;_p.phyX=_p.x;_p.phyY=_p.y;
                _n.interact(_p);
            }
            TL_Offer(_q);
            if (_step==39) _q.shot="preview-"+string(_rank);
            if (_step==70) {
                var _groups=[[],[1624,2779],[1228,1945],[1327,1232,1233,1234]];
                var _remaining=0;
                for (var _i=0;_i<array_length(_groups[_rank]);_i++)
                    _remaining+=TL_Fn("container_count_item")(_bag,_groups[_rank][_i]);
                if (!TL_Check(_remaining==0,"English training button consumed all materials for rank "+string(_rank)))return;
                _q.shot="learned-"+string(_rank);
            }
            if (_step==93) {
                var _dialog=instance_find(asset_get_index("objGUINPCController"),0);
                if (!TL_Check(instance_exists(_dialog)&&!_dialog.visible,"open trained Enkephalin rank "+string(_rank)))return;
                _q.shot="rank-"+string(_rank);
            }
        }
        if (_step==152) {
            _q.rank++;_q.between=0;_q.prev=_q.first;_q.first=0;_q.notes=0;
            _p.hp=1;_p.mp=2;_q.last=1;
        } else _q.between++;
        return;
    }
    if (_p.hp!=_q.last) {
        _q.notes++;_q.last=_p.hp;_q.finalNote=_now;
        if (_q.notes==1) {
            _q.first=_now;
            if (_rank>0) {
                var _gap=_now-_q.prev, _want=_q.cooldowns[_rank-1];
                show_debug_message("LEVEL gap "+string([_q.names[_rank-1],_gap]));
                if (!TL_Check(_gap>=_want-.05&&_gap<_want+.65,"previous cast keeps "+string(_want)+" s cooldown")) return;
            }
            if (_rank==5){show_debug_message("QOLPROBE_DONE");game_end();return;}
            if (!TL_Check(_p.hp==1+_q.firstHP[_rank],"first note at "+_q.names[_rank]+" restores "+string(_p.hp-1))) return;
        }
    }
    if (_q.first>0&&_now-_q.first>6) {
        var _duration=_q.finalNote-_q.first;
        show_debug_message("LEVEL result "+string([_q.names[_rank],TL_Fn("npc_get_amity")(_id),_p.hp,_p.mp,_q.notes,_duration]));
        if (!TL_Check(_p.hp==min(40,1+_q.amounts[_rank])&&_p.mp==2+_q.mana[_rank]&&_q.notes==_q.counts[_rank],
            "complete treatment and mana at "+_q.names[_rank]))return;
        if (!TL_Check(abs(_duration-(_q.notes-1)*_q.beats[_rank])<.7,"observed note spacing at "+_q.names[_rank]))return;
        _p.hp=40;_q.between=1;
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TL;
    if (_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
