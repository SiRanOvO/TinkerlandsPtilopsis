// Use an actual NPC conversation, save between the two halves and reopen in English.
function TBM_Native(_name) {return method(undefined,asset_get_index(_name));}
function TBM_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){
    global.TBM={frame:0,tick:0,shot:"",reload:file_exists("@QA_GAME@second-run"),saveAt:0,found:false,tuning:false};
});
OnModUpdate(function(){
    var _q=global.TBM;
    _q.frame++;
    if (_q.frame==25) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TBM_Native("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER, _s=global.TrailCompanion;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    _q.tick++;
    var _t=_q.tick;
    _p.inputAllowed=true; _p.canBeDamaged=false;
    if (_t==60) {
        Entity.SetPosition(_p,1480,1752);
        _p.hp=_p.hpMax;
        if (_q.reload) {
            if (!TBM_Check(instance_exists(_s.actor) && TBM_Native("npc_get_amity")(_s.index)==100,"same follower and full amity on disk")) return;
            TBM_Native("change_language")(0);
        } else {
            var _bag=variable_global_get("__INVENTORY");
            Container.Clear(_bag);
            TBM_Native("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
            TBM_Native("npc_set_amity")(_s.index,100);
        }
    }
    if (!_q.reload && (_t==120 || _t==121)) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==120);
        variable_global_set("__K_USE_ITEM",_t==120);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==121);
    }
    if (_t<220) return;
    if (_q.saveAt>0) {
        if (_t==_q.saveAt) {
            TBM_Native("player_save")(); TBM_Native("world_save")();
        }
        if (_t==_q.saveAt+140) {show_debug_message("QOLPROBE_DONE"); game_end();}
        return;
    }
    var _visit=(_t-220) div 65, _step=(_t-220) mod 65;
    if (_step==0) {
        if (!TBM_Check(instance_exists(_s.actor),"available for visit "+string(_visit))) return;
        Entity.SetPosition(_p,_s.actor.x+13,_s.actor.y+6);
        _s.actor.interact(_p);
    }
    var _d=instance_find(asset_get_index("objGUINPCController"),0);
    if (_step==21) {
        if (!TBM_Check(instance_exists(_d) && _d.npc==_s.actor,"native NPC conversation")) return;
        show_debug_message("BOOKMARK "+string(_visit)+" "+string_replace_all(_d.text,chr(10)," / "));
        if (_q.reload && _visit==0) {
            if (!TBM_Check(string_pos("forty-seven",_d.text)>0,"resumed in English after restarting")) return;
            _q.shot="resume-en";
        } else if (_q.reload) {
            if (!TBM_Check(string_pos("四十七页",_d.text)==0 && string_pos("记一下页码",_d.text)==0,
                "completed interaction stays out of the regular rotation")) return;
            if (string_pos("我还在调弦",_d.text)>0) { _q.shot="tuning"; _q.tuning=true; }
        } else if (string_pos("记一下页码",_d.text)>0) {
            if (!TBM_Check(_visit>=3 && string_pos("四十七页",_d.text)==0,"page number is left unfinished")) return;
            _q.shot="pause-zh";
            _q.found=true;
        }
    }
    if (_visit==0 && _q.reload && _step==25) TBM_Native("change_language")(7);
    if (_visit==0 && _q.reload && _step==40) {
        if (!TBM_Check(instance_exists(_d) && string_pos("四十七页",_d.text)>0,"same answer in Simplified Chinese under Traditional setting")) return;
        _q.shot="resume-zh";
    }
    if (_step==45 || _step==46) variable_global_set("__K_CANCEL_PRESSED",_step==45);
    if (_step!=60) return;
    if (!_q.reload) {
        if (_q.found) _q.saveAt=_t+1;
        else if (_visit>=12) TBM_Check(false,"missing opening");
    } else if (_visit>=13 && _q.tuning) {
        show_debug_message("QOLPROBE_DONE");game_end();
    } else if (_visit>=20) TBM_Check(false,"missing tuning line");
});
OnModDrawGUIEnd(function(){
    var _q=global.TBM;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
