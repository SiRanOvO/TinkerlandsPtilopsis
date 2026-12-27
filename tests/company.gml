// Scripted encounters on a disposable world. Observe damage, chat and the native Codex.
function TCX_Fn(_name) { return method(undefined,asset_get_index(_name)); }
function TCX_Check(_ok,_message) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_message);
    if (!_ok) game_end();
    return _ok;
}
function TCX_Enemy(_dx,_dy,_id) {
    var _enemy=TCX_Fn("create_mob")(MY_PLAYER.x+_dx,MY_PLAYER.y+_dy,_id);
    _enemy.aiUpdateEnabled=false;
    _enemy.canMove=false;
    _enemy.despawnEnabled=false;
    _enemy.hpMax=3000;
    _enemy.hp=3000;
    return _enemy;
}
function TCX_Clock(_time) {
    WORLD.daytimeTime=_time;
    WORLD.daytimeTimeTo=_time;
}
function TCX_Chat(_text) {
    var _rows=instance_find(asset_get_index("objGUIIngameController"),0).chat.data;
    var _count=0;
    for (var _i=0;_i<array_length(_rows);_i++) {
        if (string_pos(_text,_rows[_i].text)>0) _count++;
    }
    return _count;
}
OnModLoad(function(){ global.TCX={frame:0,tick:0,shot:"",deadAt:0}; });
OnPlayerDeath(function(){global.TCX.deadAt=global.TCX.tick;});
OnModUpdate(function(){
    var _q=global.TCX;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";
        _load.mainIslandName="@QA_WORLD_SLOT@";
        TCX_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick,_s=global.TrailCompanion;
    if (_t<50) return;
    if (_t<960) {_p.inputAllowed=true; _p.canBeDamaged=false;}
    if (_t==50) {
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TCX_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        TCX_Fn("npc_set_amity")(_s.index,100);
        Entity.SetPosition(_p,1480,1752);
        _p.hp=_p.hpMax;
        TCX_Clock(.22);
    }
    if (_t==110 || _t==111) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==110);
        variable_global_set("__K_USE_ITEM",_t==110);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==111);
    }
    if (_t==270) TCX_Clock(.72);
    if (_t==309) {
        if (!TCX_Check(TCX_Chat("巡林者先生向我推荐")==1,"nightfall at high amity")) return;
        _q.shot="night";
    }
    if (_t==420) TCX_Clock(.22);
    if (_t==451) {
        if (!TCX_Check(TCX_Chat("天空是什么颜色")==1,"sunrise at high amity")) return;
        _q.shot="dawn";
    }
    if (_t==470) {
        variable_struct_remove(variable_global_get("__PLAYER_INFO").codex.mobDefeated,"56");
        _q.boss=TCX_Enemy(124,0,56);
        _q.mob=TCX_Enemy(0,-82,1);
        if (!TCX_Check(_q.boss.isBoss && _q.boss.canBeDamaged,"native Frog Prince and nearer regular enemy")) return;
    }
    if (_t==610) {
        show_debug_message("TCX HP "+string([_q.boss.hp,_q.mob.hp]));
        if (!TCX_Check(_q.boss.hp<3000 && _q.mob.hp==3000,"boss takes priority over distant minion")) return;
        Entity.SetPosition(_q.mob,_p.x,_p.y-34);
    }
    if (_t==740) {
        if (!TCX_Check(_q.mob.hp<3000,"attack switches to a close threat")) return;
        instance_destroy(_q.mob);
        _q.boss.hp=0;
        method(_q.boss,asset_get_index("entity_die"))();
    }
    if (_t==770) {
        if (!TCX_Check(TCX_Chat("哪一步开始有把握")==1,"first boss victory on the HUD")) return;
        _q.shot="victory";
    }
    if (_t==800) {
        var _boss=TCX_Enemy(124,0,56);
        _boss.hp=0;
        method(_boss,asset_get_index("entity_die"))();
    }
    if (_t==828) {
        if (!TCX_Check(TCX_Chat("哪一步开始有把握")==1,"repeat kill has no second first-win line")) return;
        _p.hp=4;
    }
    if (_t==865) {
        if (!TCX_Check(_p.hp>4 && TCX_Chat("请保持清醒")==1,"critical care")) return;
        _q.shot="critical";
    }
    if (_t==960) {
        _p.canBeDamaged=true;
        _q.attacker=TCX_Fn("create_mob")(_p.x+20,_p.y,1);
    }
    if (_t>=960 && !_q.deadAt && _p.hp>0) _p.hp=.01;
    if (_q.deadAt) {
        var _since=_t-_q.deadAt;
        if (_since==120 && instance_exists(_q.attacker)) instance_destroy(_q.attacker);
        if (_since==180 && _p.hp<=0) method(_p,asset_get_index("player_respawn"))();
        if (_since==320) {
            if (!TCX_Check(_p.hp>0 && TCX_Chat("检查的一部分")==1,"one reunion after actual death and respawn")) return;
            _q.shot="reunion";
        }
        if (_since==335) {show_debug_message("QOLPROBE_DONE");game_end();}
    }
    if (_t>1800) TCX_Check(false,"death and respawn timed out");
});
OnModDrawGUIEnd(function(){
    var _q=global.TCX;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
