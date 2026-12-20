function TCT_Call(_key) {return method(undefined,asset_get_index(_key));}
function TCT_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
function TCT_Companion(_label) {
    var _db=variable_global_get("__DB_NPC"), _p=MY_PLAYER, _obj=asset_get_index("objNPC");
    var _count=0, _distance=-1, _region=-1;
    for (var _i=0;_i<instance_number(_obj);_i++) {
        var _n=instance_find(_obj,_i);
        if (_db[_n.npcID][1]!="TrailCompanion@partner") continue;
        _count++;
        _distance=point_distance(_n.x,_n.y,_p.x,_p.y);
        _region=_n.netRegion;
        show_debug_message("TERRAIN "+string([_label,_p.onWater,_n.onWater,_n.x,_n.y]));
    }
    show_debug_message("TRAVEL "+string([_label,WORLD.name,WORLD.islandID,_p.netRegion,_region,_count,_distance,_p.x,_p.y]));
    var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
    var _rows=_hud.chat.data;
    for (var _i=0;_i<array_length(_rows);_i++) {
        if (string_pos("白面鸮：",_rows[_i].text)==1) show_debug_message("TRAVEL_LINE "+_label+" "+_rows[_i].text);
    }
    return TCT_Check(_count==1 && _region==_p.netRegion && _distance<=75,_label);
}
function TCT_Change(_q,_region) {
    _q.stage++;
    _q.wait=60;
    TCT_Call("world_change_region")(_region,true,undefined,undefined,undefined,undefined);
}
OnWorldGenerationEnd(function(){ global.TCT.loadCount++; });
OnModLoad(function(){global.TCT={frame:0,wait:0,stage:0,loadCount:0,shot:""};});
OnModUpdate(function() {
    var _q=global.TCT;
    _q.frame++;
    if (_q.frame==25) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@"; _info.mainIslandName="@QA_WORLD_SLOT@";
        TCT_Call("game_load_save")("@QA_WORLD@");
    }
    if (_q.frame>3500) {TCT_Check(false,"travel timed out "+string(_q.stage));return;}
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion || !_q.loadCount) return;
    if (_q.stage<=2) _p.inputAllowed=true;
    if (_q.stage==4 && _p.netRegion==2 && _q.wait>0) {
        var _n=global.TrailCompanion.actor;
        if (instance_exists(_n) && _n.netRegion==2) {
            var _blocked=TCT_Call("world_get_solid_ij")(floor(_n.x/16),floor(_n.y/16));
            if (_blocked) { TCT_Check(false,"companion spawned inside cave wall");return; }
        }
    }
    if (_q.stage==2 && _q.wait==60) {
        variable_global_set("__K_USE_ITEM_PRESSED",false);
        variable_global_set("__K_USE_ITEM",false);
        variable_global_set("__K_USE_ITEM_RELEASED",true);
    }
    if (_q.stage==5 || _q.stage==9 || _q.stage==11) {
        if (_q.wait==112) {
            var _actor=global.TrailCompanion.actor;
            _p.inputAllowed=true;
            method(_p,asset_get_index("entity_goto"))(_actor.x,_actor.y);
        }
        if (_q.wait==84) {
            var _actor=global.TrailCompanion.actor;
            method(_p,asset_get_index("entity_goto_stop"))();
            _p.inputAllowed=true;
            show_debug_message("TALK_REACH "+string([_q.stage,point_distance(_p.x,_p.y,_actor.x,_actor.y),_p.hp,_p.in_cutscene,_p.onWater]));
            _actor.interact(_p);
        }
        if (_q.wait==60) {
            var _menu=instance_find(asset_get_index("objGUINPCController"),0);
            var _expected=_q.stage==5 ? "磁盘列阵" : (_q.stage==9 ? "敌人坐标" : "初始化完成");
            show_debug_message("TALK_RESULT "+(instance_exists(_menu) ? _menu.text : "menu closed"));
            if (!TCT_Check(instance_exists(_menu) && string_pos(_expected,_menu.text)>0,
                "conversation at stage "+string(_q.stage)+" "+_expected)) return;
            _q.shot="talk-"+string(_q.stage);
        }
        if (_q.wait==48 || _q.wait==47) variable_global_set("__K_CANCEL_PRESSED",_q.wait==48);
    }
    _q.wait--;
    if (_q.wait>0) return;
    var _region=WORLD.currentRegion, _bag=variable_global_get("__INVENTORY");
    switch (_q.stage) {
        case 0:
            if (_q.wait>-60) return;
            Container.Clear(_bag);
            TCT_Call("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
            _q.stage=1;
            _q.wait=110;
            break;
        case 1:
            if (!TCT_Check(!is_undefined(_p.equippedItem) && Item.GetProperty(_p.equippedItem,E_ITEM_DATA.id)=="TrailCompanion@bell","manual equipped before travelling")) return;
            show_debug_message("TRAVEL input "+string([_p.canUseActions,_p.inputAllowed,_p.in_cutscene,_p.isDead,_p.onShowingItem]));
            variable_global_set("__MOUSE_X__",_p.x+64);
            variable_global_set("__MOUSE_Y__",_p.y);
            variable_global_set("__MOUSE_WINDOW_X__",566);
            variable_global_set("__MOUSE_WINDOW_Y__",270);
            variable_global_set("__K_USE_ITEM_PRESSED",true);
            variable_global_set("__K_USE_ITEM",true);
            _q.stage=2;
            _q.wait=60;
            break;
        case 2:
            if (!TCT_Companion("main island summon")) return;
            _q.voice=global.TrailCompanion.channel;
            if (!TCT_Check(_q.voice!=-1 && audio_is_playing(_q.voice) &&
                abs(audio_sound_length(_q.voice)-10.936)<.025,"arrival line started on the surface")) return;
            _q.position=audio_sound_get_track_position(_q.voice);
            _p.x=1472; _p.y=1744; _p.phyX=_p.x; _p.phyY=_p.y;
            _q.stage=3; _q.wait=110;
            break;
        case 3:
            if (!TCT_Companion("regroup after long teleport")) return;
            TCT_Change(_q,2); break;
        case 4:
            if (_region!=2) return;
            if (!TCT_Companion("caves")) return;
            if (!TCT_Check(global.TrailCompanion.channel==_q.voice && audio_is_playing(_q.voice) &&
                audio_sound_get_track_position(_q.voice)>_q.position,"same arrival recording continues underground")) return;
            _q.shot="caves";
            _q.stage=5; _q.wait=120; break;
        case 5:
            TCT_Change(_q,0); break;
        case 6:
            if (_region!=0) return;
            if (!TCT_Companion("surface after caves")) return;
            _q.shot="surface"; _q.stage=14; _q.wait=105; break;
        case 14:
            _q.stage=7; _q.before=_q.loadCount;
            TCT_Call("saveload_test_sailregion_voyage")();
            break;
        case 7:
            if (_q.loadCount<=_q.before || !WORLD.isRandomIsland) return;
            _q.wait=60; _q.stage=8; break;
        case 8:
            if (!TCT_Check(WORLD.islandID!=0 && _region==1,"native voyage reached ship")) return;
            if (!TCT_Companion("aboard ship at outer island")) return;
            _q.shot="aboard";
            _q.wait=120; _q.stage=9; break;
        case 9:
            TCT_Change(_q,0); break;
        case 10:
            if (_region!=0) return;
            if (!TCT_Companion("outer island after disembarking")) return;
            _q.shot="ashore"; _q.wait=145; _q.stage=11; break;
        case 11:
            _q.stage=12; _q.before=_q.loadCount;
            TCT_Call("world_goto_main_island")();
            break;
        case 12:
            if (_q.loadCount<=_q.before || WORLD.isRandomIsland) return;
            _q.stage=13; _q.wait=75; break;
        case 13:
            if (!TCT_Companion("returned to home island")) return;
            if (!TCT_Check(TCT_Call("container_count_item")(_bag,"TrailCompanion@bell")==1,"manual travels with player")) return;
            var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
            if (!TCT_Check(string_pos("逻辑推论",string(_hud.chat.data))>0,"homecoming line after voyage")) return;
            _q.shot="home";
            _q.stage=15;_q.wait=10;break;
        case 15:
            show_debug_message("QOLPROBE_DONE"); game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TCT;
    if (_q.shot!="") {
        screen_save("@QA_GAME@"+_q.shot+".png");
        _q.shot="";
    }
});
