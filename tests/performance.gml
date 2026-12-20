function TCP_Fn(_name) {return method(undefined,asset_get_index(_name));}

function TCP_Require(_ok,_label) {
    if (!_ok) {
        show_debug_message("QOLPROBE_FAIL "+_label);
        game_end();
    }
    return _ok;
}

function TCP_Count() {
    var _o=asset_get_index("objNPC"), _db=variable_global_get("__DB_NPC"), _alive=0;
    for (var _i=0;_i<instance_number(_o);_i++) {
        var _a=instance_find(_o,_i);
        if (_db[_a.npcID][1]=="TrailCompanion@partner") _alive++;
    }
    return _alive;
}

function TCP_Use(_down) {
    variable_global_set("__MOUSE_WINDOW_X__",566);
    variable_global_set("__MOUSE_WINDOW_Y__",270);
    variable_global_set("__K_USE_ITEM_PRESSED",_down);
    variable_global_set("__K_USE_ITEM",_down);
    variable_global_set("__K_USE_ITEM_RELEASED",!_down);
}

function TCP_Foes(_q,_p,_amount) {
    var _spawn=TCP_Fn("create_mob");
    for (var _i=0;_i<_amount;_i++) {
        var _m=_spawn(_p.x+72+(_i mod 8)*7,_p.y-40+(_i div 8)*16,1);
        _m.aiUpdateEnabled=false;
        _m.canMove=false;
        _m.despawnEnabled=false;
        _m.hpMax=1000;
        _m.hp=1000;
        array_push(_q.foes,_m);
    }
}

function TCP_Total(_q) {
    var _hp=0;
    for (var _i=0;_i<array_length(_q.foes);_i++) {
        if (!instance_exists(_q.foes[_i])) return -1;
        _hp+=_q.foes[_i].hp;
    }
    return _hp;
}

function TCP_Wall(_p,_id) {
    var _set=TCP_Fn("world_set_block_ij");
    for (var _j=101;_j<=117;_j++) _set(95,_j,_id,true,_p.netRegion);
}

function TCP_Begin(_q,_p,_name) {
    _q.start=get_timer(); _q.moved=0;
    _q.x=_p.x; _q.y=_p.y; _q.rows=[];
    if (_name=="call" && _q.present) {
        var _bag=variable_global_get("__INVENTORY");
        Container.Clear(_bag);
        TCP_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
    }
    if (_name=="one") TCP_Foes(_q,_p,1);
    if (_name=="blocked") {
        TCP_Wall(_p,1);
        TCP_Foes(_q,_p,47);
    }
    if (_name=="crowd") TCP_Wall(_p,0);
    if (_name=="care") {
        for (var _i=0;_i<array_length(_q.foes);_i++) instance_destroy(_q.foes[_i]);
        _q.foes=[];
        _p.hp=16; _p.mp=4;
    }
    if (_name=="depart") {
        _p.hp=_p.hpMax;
        _p.mp=_p.mpMax;
    }
    _q.hp=TCP_Total(_q);
    _q.tick=0;
}

function TCP_Measure(_q,_p,_name) {
    var _t=_q.tick;
    if (_name=="walk") {
        if (_t mod 180==8) {
            var _right=(_t div 180) mod 2==0;
            method(_p,asset_get_index("entity_goto"))(_right ? 1624 : 1480,1752);
        }
        _q.moved+=point_distance(_p.x,_p.y,_q.x,_q.y);
        _q.x=_p.x;_q.y=_p.y;
    }
    if (_name=="one" && _t==1) {
        method(_p,asset_get_index("entity_goto_stop"))();
        _p.x=1480; _p.phyX=1480; _p.y=1752; _p.phyY=1752;
    }
    if (_name=="care") method(_p,asset_get_index("entity_regen_stop_all"))();
    if (!_q.present) return;
    if (_name=="call" && (_t==62 || _t==63)) TCP_Use(_t==62);
    if (_name=="depart" && (_t==5 || _t==6)) TCP_Use(_t==5);
    if (_name=="cycle") {
        var _edge=_t mod 82;
        if (_edge==5 || _edge==6) TCP_Use(_edge==5);
        if (_edge==74) {
            var _want=1-((_t div 82) mod 2);
            if (!TCP_Require(TCP_Count()==_want,"cycle "+string(_t)+" actor count")) return;
            if (_q.audio) {
                var _channel=global.TrailCompanion.channel;
                if (_want && _channel!=-1 && _channel!=_q.playing && audio_is_playing(_channel)) {
                    _q.playing=_channel;
                    _q.greetings++;
                }
                if (!_want && _q.playing!=-1 && audio_is_playing(_q.playing)) {
                    if (!TCP_Require(_channel==_q.playing,"dismissal replaced a playing line")) return;
                    _q.carried++;
                }
            }
            _q.edges++;
        }
    }
}

function TCP_End(_q,_p,_name) {
    var _actors=TCP_Count(), _hp=TCP_Total(_q);
    var _expected=_q.present && array_get_index(["call","idle","walk","one","blocked","crowd","care"],_name)>=0;
    if (!TCP_Require(_actors==(_expected ? 1 : 0),"actor count in "+_name+" got "+string(_actors))) return;
    if (_q.present && _q.audio && _name=="idle") {
        var _channel=global.TrailCompanion.channel;
        if (!TCP_Require(_channel!=-1 && audio_is_playing(_channel),"introduction playback during idle")) return;
    }
    if (!TCP_Require(!variable_global_get("__PAUSE_ENTITIES") && !_p.isDead && _hp>=0,"uninterrupted "+_name)) return;
    if (_name=="walk" && !TCP_Require(_q.moved>490,"incomplete walk "+string(_q.moved))) return;
    if (_name=="blocked" && !TCP_Require(_hp==_q.hp,"wall was bypassed")) return;
    if (_q.present && (_name=="crowd" || _name=="one") && !TCP_Require(_hp<_q.hp,"no enemy damage in "+_name)) return;
    if (_q.present && _name=="care") {
        // Same 150 gameplay frames as the original benchmark. The new skill continues beyond this sample.
        var _healed=(_p.hp==22 && _p.mp==7) || (_p.hp==21 && _p.mp==5) || (_p.hp==22 && _p.mp==6);
        if (!TCP_Require(_healed,"healing in first 2.5 seconds: "+string([_p.hp,_p.mp]))) return;
    }
    show_debug_message("TC_PERF "+json_stringify({name:_name,start:_q.start,finish:get_timer(),actors:_actors,
        mobs:instance_number(objMob),staged:array_length(_q.foes),distance:_q.moved,damage:_q.hp-_hp,
        hp:_p.hp,mp:_p.mp,edges:_q.edges,rows:_q.rows}));
    _q.phase++;
    if (_q.phase==array_length(_q.plan)) {
        if (_q.present && !TCP_Require(_q.edges==_q.cycles*2 && TCP_Fn("container_count_item")(variable_global_get("__INVENTORY"),"TrailCompanion@bell")==1,"stable call/dismiss lifecycle")) return;
        if (_q.present && _q.audio) {
            if (!TCP_Require(_q.greetings>0 && _q.carried>0,"no full-length greeting across a dismissal")) return;
            var _s=global.TrailCompanion;
            if (!TCP_Require(_s.channel==-1 && array_length(variable_struct_get_names(_s.voiceBank))==0,
                "voice or its cached audio survived the final rest")) return;
            show_debug_message("QOLPROBE_PASS "+string(_q.greetings)+" distinct greetings, still playing after "+string(_q.carried)+" dismissals");
            show_debug_message("QOLPROBE_PASS no channel or cached clips after the last line");
        }
        show_debug_message("QOLPROBE_PASS complete performance replay");
        show_debug_message("QOLPROBE_DONE");
        game_end();
    }
}

OnModLoad(function() {
    var _cycles=real(environment_get_variable("TC_PERF_CYCLES"));
    var _plan=[["absent",300,60],["call",64,60],["idle",360,60],["walk",720,0],
        ["one",360,45],["blocked",360,60],["crowd",360,60],["care",150,0],["depart",82,0]];
    repeat (_cycles) array_push(_plan,["cycle",164,0]);
    array_push(_plan,["rest",360,60]);
    global.TCP={frame:0,tick:-1,phase:0,entered:0,last:0,rows:[],times:array_create(9,0),plan:_plan,
        present:false,foes:[],edges:0,cycles:_cycles,ritual:false,
        audio:environment_get_variable("TC_PERF_AUDIO")=="1",playing:-1,greetings:0,carried:0};
});

OnModUpdate(function() {
    var _q=global.TCP, _now=get_timer();
    _q.frame++;
    if (_q.frame==24) {
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@"; _load.mainIslandName="@QA_WORLD_SLOT@";
        _q.present=variable_global_exists("__TrailCompanion_Content");
        show_debug_message("TC_BOOT "+string([_now,_q.present,display_get_gui_width(),display_get_gui_height()]));
        TCP_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || WORLD.currentRegion!=_p.netRegion) return;
    if (!_q.entered) {
        _q.entered=_now;
        _p.x=1480; _p.y=1752; _p.phyX=_p.x; _p.phyY=_p.y;
        _p.canBeDamaged=false;
        show_debug_message("TC_READY "+string(_now));
    }
    if (_now-_q.entered<5000000 || _q.phase>=array_length(_q.plan)) return;
    _p.inputAllowed=true;
    var _stage=_q.plan[_q.phase], _name=_stage[0];
    if (_q.tick<0) TCP_Begin(_q,_p,_name);
    if (_q.tick>_stage[2]) array_push(_q.rows,[_now-_q.last,_q.elapsed,_q.ritual,_q.frameTimes]);
    _q.ritual=_q.present && !is_undefined(global.TrailCompanion.ritual);
    _q.last=_now;
    if (_q.tick>=_stage[1]+_stage[2]) {
        TCP_End(_q,_p,_name);
        _q.tick=-1;
        return;
    }
    _q.tick++;
    TCP_Measure(_q,_p,_name);
});

OnModDrawGUIEnd(function() {
    var _q=global.TCP;
    _q.elapsed=get_timer()-_q.last;
    _q.frameTimes=_q.times;
    _q.times=array_create(9,0);
});
