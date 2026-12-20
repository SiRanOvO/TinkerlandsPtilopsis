// Use the actual dialogue and skill controls. No screenshots during timed frames.
function TPU_Fn(_key) {return method(undefined,asset_get_index(_key));}
function TPU_Click(_t,_at,_x,_y) {
    if (_t<_at-4||_t>_at+6) return;
    variable_global_set("__MOUSE_WINDOW_X__",_x);
    variable_global_set("__MOUSE_WINDOW_Y__",_y);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=_at&&_t<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==_at+4);
}
function TPU_Input(_t) {
    TPU_Click(_t,920,570,276);
    TPU_Click(_t,1765,620,374);
    if (_t>=970 && _t<1750) {
        variable_global_set("__MOUSE_WINDOW_X__",520);
        variable_global_set("__MOUSE_WINDOW_Y__",_t<1345?228:318);
    }
    if (_t>=1800 && _t<2180) {
        variable_global_set("__MOUSE_WINDOW_X__",635);
        variable_global_set("__MOUSE_WINDOW_Y__",276);
    }
    if (_t==2185||_t==2186) variable_global_set("__K_CANCEL_PRESSED",_t==2185);
}
OnModLoad(function(){
    global.TCP={frame:0,tick:0,entered:0,stage:0,times:array_create(9,0),shot:"",
        names:["field","dialogue","study","materials","training","return"],
        starts:[115,540,980,1370,1810,2240],rows:[]};
});
OnModDraw(function(){TPU_Input(global.TCP.tick);});
OnModUpdate(function(){
    var _q=global.TCP,_now=get_timer();
    _q.frame++;
    if (_q.frame==24){
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";
        show_debug_message("TC_BOOT "+string([_now,display_get_gui_width(),display_get_gui_height()]));
        TPU_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||_p.netRegion!=WORLD.currentRegion)return;
    if (!_q.entered) {
        _q.entered=_now;
        _p.x=1560; _p.y=1752;_p.phyX=_p.x; _p.phyY=_p.y; _p.canBeDamaged=false;
        show_debug_message("TC_READY "+string(_now));
    }
    if (_now-_q.entered<5000000)return;
    _q.tick++;
    _p.inputAllowed=true;
    var _t=_q.tick,_s=global.TrailCompanion;
    if (_t==2){
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        var _add=TPU_Fn("container_item_add_position");
        _add(0,0,"TrailCompanion@bell",_bag,1);
        _add(1,0,1624,_bag,7); _add(2,0,2779,_bag,2);
        TPU_Fn("npc_set_amity")(_s.index,100);
    }
    if (_t==45||_t==46) {
        variable_global_set("__MOUSE_WINDOW_X__",566);variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==45);variable_global_set("__K_USE_ITEM",_t==45);variable_global_set("__K_USE_ITEM_RELEASED",_t==46);
    }
    if (_t==497){
        var _n=_s.actor;
        _p.x=_n.x+13;_p.y=_n.y+6;_p.phyX=_p.x;_p.phyY=_p.y;
        _n.interact(_p);
    }
    TPU_Input(_t);
    var _first=_q.starts[_q.stage], _name=_q.names[_q.stage];
    if (_t==_first-11) _q.shot=_name;
    if (_t==_first) {
        _q.start=_now;
        _q.rows=[];
    }
    if (_t>_first&&_t<=_first+360){
        array_push(_q.rows,[_now-_q.last,_q.elapsed,false,_q.frameTimes]);
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        var _ok=_q.stage==0||_q.stage==5 ? !instance_exists(_d) : instance_exists(_d)&&_d.npc==_s.actor;
        if (_ok&&_q.stage>=1&&_q.stage<=4) _ok=_d.visible==(_q.stage==1||_q.stage==4);
        if (_q.stage==3) _ok=_ok&&_s.hover==1;
        if (_q.stage==4) _ok=_ok&&_s.hover==2;
        if (!_ok||!instance_exists(_s.actor)) {show_debug_message("QOLPROBE_FAIL UI phase "+_name+" "+string(_t));game_end();return;}
    }
    _q.last=_now;
    if (_t==_first+360){
        show_debug_message("TC_PERF "+json_stringify({name:_name,start:_q.start,finish:_now,rows:_q.rows}));
        _q.stage++;
        if (_q.stage==array_length(_q.names)){
            show_debug_message("QOLPROBE_PASS all UI phases, including both previews and a return to play");
            show_debug_message("QOLPROBE_DONE");game_end();
        }
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TCP;
    if (_q.tick>0) _q.elapsed=get_timer()-_q.last;
    _q.frameTimes=_q.times;
    _q.times=array_create(9,0);
    if (_q.shot!=""){screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
