function TCB_Call(_key) {return method(undefined,asset_get_index(_key));}
function TCB_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TCB_Freeze(_mob) {
    _mob.aiUpdateEnabled=false;
    _mob.canMove=false;
    _mob.hSpeed=0; _mob.vSpeed=0;
    _mob.despawnEnabled=false;
}
OnModLoad(function(){global.TCB={frame:0,tick:0,shot:"",changed:0};});
OnModUpdate(function(){
    var _q=global.TCB;
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        TCB_Call("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick;
    if (_t<50) return;
    _p.inputAllowed=true;
    _p.canBeDamaged=false;
    if (_t==50) {
        _p.x=1480; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TCB_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        var _wall=TCB_Call("world_set_block_ij");
        for (var _j=105;_j<=113;_j++) _wall(95,_j,1,true,_p.netRegion);
    }
    if (_t==115) {
        var _make=TCB_Call("create_mob");
        _q.rabbit=_make(1448,1704,145);
        _q.toad=_make(1592,1752,1);
        TCB_Freeze(_q.toad);
        TCB_Freeze(_q.rabbit);
        _q.rabbitHP=_q.rabbit.hp;
        _q.toadHP=_q.toad.hp;
        show_debug_message("BOUNDARY setup "+string([_q.rabbit.isCritter,_q.toad.team,_q.rabbitHP,_q.toadHP,_q.toad.x,_q.toad.y]));
        if (!TCB_Check(_q.rabbit.isCritter && _q.toad.team==E_TEAMS.enemy && TCB_Call("world_get_solid_ij")(95,109),"real critter and hostile target on opposite sides of a solid wall")) return;
    }
    if (_t==190) {
        if (!TCB_Check(_q.toad.hp==_q.toadHP,"idle player does no damage before summoning")) return;
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",true);
        variable_global_set("__K_USE_ITEM",true);
    }
    if (_t==191) {
        variable_global_set("__K_USE_ITEM_PRESSED",false);
        variable_global_set("__K_USE_ITEM",false);
        variable_global_set("__K_USE_ITEM_RELEASED",true);
    }
    if (_t==334) _q.shot="wall";
    if (_t>360 && _t<540 && !variable_struct_exists(_q,"projectile")) {
        var _ammo=asset_get_index("objArrow");
        for (var _i=0;_i<instance_number(_ammo);_i++) {
            var _a=instance_find(_ammo,_i);
            if (_a.ammoID!=E_AMMOS.magic_fairy_straight || _a.x<1500 || _a.x>1555) continue;
            _q.projectile=true;
            _q.shot="shot";
            show_debug_message("BOUNDARY projectile "+string([_t,_a.x,_a.y,_a.team]));
        }
    }
    if (_t==360) {
        var _a=global.TrailCompanion.actor;
        if (!TCB_Check(instance_exists(_a) && _a.x<1520,"companion stays on player's side")) return;
        if (!TCB_Check(instance_exists(_q.rabbit) && _q.rabbit.hp==_q.rabbitHP,"nearby rabbit ignored")) return;
        if (!TCB_Check(instance_exists(_q.toad) && _q.toad.hp==_q.toadHP,"wall blocks attacks")) return;
        var _clear=TCB_Call("world_set_block_ij");
        for (var _j=105;_j<=113;_j++) _clear(95,_j,0,true,_p.netRegion);
        if (!TCB_Check(!TCB_Call("world_get_solid_ij")(95,109),"wall removed from the same lane")) return;
    }
    if (_t>360 && _t<540 && instance_exists(_q.toad) && _q.toad.hp<_q.toadHP && !_q.changed) {
        _q.changed=_t;
        show_debug_message("BOUNDARY attack "+string([_t,_q.toadHP,_q.toad.hp,_q.rabbit.hp]));
        _q.shot="open";
    }
    if (_t==540) {
        if (!TCB_Check(variable_struct_exists(_q,"projectile"),"native magic bolt crosses cleared lane")) return;
        if (!TCB_Check(_q.changed>0 && instance_exists(_q.rabbit) && _q.rabbit.hp==_q.rabbitHP,"same enemy damaged after wall removal, rabbit unharmed")) return;
        show_debug_message("QOLPROBE_DONE"); game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TCB;
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
});
