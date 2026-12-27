// Real QoL menu callback, layout and pointer handling. No account numbers in the output.
function TV_Check(_ok,_message) {
    show_debug_message((_ok ? "QOLPROBE_PASS " : "QOLPROBE_FAIL ")+_message);
    if (!_ok) game_end();
    return _ok;
}
function TV_Fn(_key) {return method(undefined,asset_get_index(_key));}
function TV_Click(_m,_kind,_index,_fraction=-1) {
    var _layout=QOL_Layout(_m);
    for (var _i=0;_i<array_length(_layout.controls);_i++) {
        var _r=_layout.controls[_i];
        if (_r.kind!=_kind || _r.index!=_index) continue;
        var _x=_kind=="row" ? _r.x+_r.w-8 : _r.x+_r.w/2;
        if (_fraction>=0) {
            var _track=QOL_IntegerSliderTrack(_layout,_r);
            _x=_track.x+_track.w*_fraction;
        }
        var _input={x:_x,y:_r.y+_r.h/2,click:true,wheel:0,move:0,now:get_timer(),confirm:false,back:false,
            pointerDown:true,pointerReleased:false,pointerFocused:true,busy:false};
        QOL_Step(_m,_layout,_input);
        _input.click=false;
        _input.pointerDown=false;
        _input.pointerReleased=true;
        QOL_Step(_m,_layout,_input);
        return;
    }
    TV_Check(false,"missing menu control "+_kind);
}
function TV_Playing(_label,_length) {
    var _channel=global.TrailCompanion.channel;
    if (!TV_Check(_channel!=-1 && audio_is_playing(_channel),_label+" live sound instance")) return false;
    var _pos=audio_sound_get_track_position(_channel);
    var _gain=audio_sound_get_gain(_channel);
    show_debug_message("PLAYBACK "+_label+" "+string([_pos,_gain,audio_sound_length(_channel)]));
    if (global.TV.reload && _length>1)
        global.TV.track={id:_channel,length:_length,label:_label,pos:_pos};
    return TV_Check(_pos>0 && _pos<_length && abs(audio_sound_length(_channel)-_length)<.025 &&
        abs(_gain-.72)<.01,_label+" correct recording, advancing at 72 percent");
}
function TV_Finish(_q,_s) {
    var _track=_q.track;
    if (audio_is_playing(_track.id)) {
        var _pos=audio_sound_get_track_position(_track.id);
        if (_s.channel!=_track.id || _pos+.05<_track.pos) {
            show_debug_message("VOICE_POSITION "+string([_s.channel,_track.id,_track.pos,_pos,_track.length,audio_is_playing(_track.id)]));
            TV_Check(false,"line interrupted or restarted: "+_track.label);
        }
        _track.pos=max(_track.pos,_pos);
        return;
    }
    show_debug_message("LAST_POSITION "+_track.label+" "+string([_track.pos,_track.length]));
    TV_Check(_track.pos>_track.length-.15,_track.label+" reached the end without interruption");
    _q.track=undefined;
    _q.ended=get_timer();
}
function TV_Tactics(_t) {
    var _at=_t<514?490:(_t<565?520:600);
    if (_t<_at-4 || _t>_at+12) return;
    variable_global_set("__MOUSE_WINDOW_X__",_at==520?432:522);
    variable_global_set("__MOUSE_WINDOW_Y__",275);
    variable_global_set("__K_MENU_LEFT_CLICK_PRESSED",_t==_at);
    variable_global_set("__K_MENU_LEFT_CLICK",_t>=_at && _t<_at+4);
    variable_global_set("__K_MENU_LEFT_CLICK_RELEASED",_t==_at+4);
}
OnModDraw(function(){TV_Tactics(global.TV.tick);});
OnModLoad(function(){
    global.TV={frame:0,tick:0,shot:"",track:undefined,ended:0,reload:file_exists("@QA_GAME@second-run")};
});
OnModUpdate(function(){
    var _q=global.TV;
    _q.frame++;
    var _f=_q.frame;
    if (_f<80) return;
    var _s=global.TrailCompanion;
    if (_f<240) {
        var _m=QOL_Model();
        if (_f==80) {
            if (!TV_Check(audio_system_is_available(),"active audio engine in the muted copy")) return;
            _m.controller.menus[0].components[0].callback();
        }
        if (_f==104) {
            if (!TV_Check(_m.controller.currentMenuIndex==_m.menuIndex,"opened native Mod Settings entry")) return;
            _q.tab=-1;
            for (var _i=0;_i<array_length(_m.providers);_i++)
                if (_m.providers[_i].id=="siran.ptilopsis") _q.tab=_i+1;
            if (!TV_Check(_q.tab>0,"Ptilopsis tab alongside other installed providers")) return;
            TV_Click(_m,"tab",_q.tab);
        }
        if (_f==113) {
            if (!TV_Check(_m.selected==_q.tab && array_length(_m.values)==3,"volume, chat and automatic voice")) return;
            if (_q.reload) {
                if (!TV_Check(_m.values[0]==72 && !_m.values[1] && !_m.values[2],"all preferences restored after restart")) return;
                _q.shot="settings-restored";
            } else {
                if (!TV_Check(_m.values[0]==70 && _m.values[1] && _m.values[2],"defaults 70 with chat and voice on")) return;
                _q.shot="settings";
            }
        }
        if (!_q.reload) {
            if (_f==122) TV_Click(_m,"row",0,.58);
            if (_f==128) {
                _q.preview=_s.channel;
                _q.pos=audio_sound_get_track_position(_s.channel);
                TV_Click(_m,"row",0,.72);
            }
            if (_f==134 && (!TV_Playing("slider preview",4.287) ||
                !TV_Check(_q.preview==_s.channel && audio_sound_get_track_position(_s.channel)>_q.pos,
                    "nonzero volume change continues the same recording"))) return;
            if (_f==137) TV_Click(_m,"row",0,0);
            if (_f==142 && !TV_Check(_m.values[0]==0 && _s.channel==-1,"setting zero cancels playback")) return;
            if (_f==146) TV_Click(_m,"row",0,.72);
            if (_f==152) TV_Click(_m,"row",1);
            if (_f==158) TV_Click(_m,"row",2);
            if (_f==169) {
                if (!TV_Check(_m.values[0]==72 && !_m.values[1] && !_m.values[2],"slider and both switches applied")) return;
                _q.shot="settings-changed";
            }
            if (_f==175) TV_Fn("change_language")(0);
            if (_f==203) _q.shot="settings-en";
        }
        if (_q.reload && _f==155) TV_Click(_m,"row",2);
        if (_q.reload && _f==169) _q.shot="voice-only";
        if (_f==212) TV_Click(_m,"back",0);
        if (_f==228 && !TV_Check(_m.controller.currentMenuIndex==0,"settings return to title screen")) return;
        return;
    }
    if (!_q.reload) {show_debug_message("QOLPROBE_DONE");game_end();return;}
    if (_f==240) {
        var _info=variable_global_get("__LOAD_INFORMATION");
        _info.player="@QA_PLAYER@";_info.mainIslandName="@QA_WORLD_SLOT@";
        TV_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    if (!is_undefined(_q.track)) TV_Finish(_q,_s);
    if ((_q.tick==320 || _q.tick==410) && (!is_undefined(_q.track) || get_timer()<_q.ended+1050000)) return;
    if ((_q.tick==514 || _q.tick==625) && !is_undefined(_q.track)) return;
    _q.tick++;
    var _t=_q.tick;
    _p.inputAllowed=true;
    if (_t==60) {
        WORLD.daytimeTime=.22; WORLD.daytimeTimeTo=.22;
        var _bag=variable_global_get("__INVENTORY");
        TV_Fn("npc_set_amity")(_s.index,0);
        Container.Clear(_bag);
        TV_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        _p.x=1480;_p.y=1752;_p.phyX=_p.x;_p.phyY=_p.y;
    }
    if (_t==130 || _t==131) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==130);
        variable_global_set("__K_USE_ITEM",_t==130);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==131);
    }
    if (_t==198) {
        if (!TV_Check(_s.channel==-1,"arrival without spoken greeting adds no synthetic cue")) return;
        var _rows=instance_find(asset_get_index("objGUIIngameController"),0).chat.data;
        for (var _i=0;_i<array_length(_rows);_i++) if (string_pos("白面鸮：",_rows[_i].text)==1) {
            TV_Check(false,"suppressed chat was shown");return;
        }
        _q.shot="no-chat";
    }
    if (_t==250) {
        var _n=_s.actor;
        _p.x=_n.x;_p.y=_n.y+16;_p.phyX=_p.x;_p.phyY=_p.y;
        _n.interact(_p);
    }
    if (_t==262) {
        if (!TV_Playing("face-to-face onboarding",10.936)) return;
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TV_Check(instance_exists(_d) && string_pos("莱茵生命",_d.text)>0 && string_pos("命令行",_d.text)>0,
            "onboarding moves to face-to-face when chat is hidden")) return;
    }
    if (_t==284) _q.shot="conversation";
    if (_t==300 || _t==301) variable_global_set("__K_CANCEL_PRESSED",_t==300);
    if (_t==345) _s.actor.interact(_p);
    if (_t==372) {
        if (!TV_Playing("personal greeting",4.287)) return;
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TV_Check(instance_exists(_d) && string_pos("术思染",_d.text)>0 && string_pos("需要什么帮助",_d.text)>0,
            "owner reply follows the introduction with chat disabled")) return;
        _q.shot="second-conversation";
    }
    if (_t==385 || _t==386) variable_global_set("__K_CANCEL_PRESSED",_t==385);
    if (_t==432) _s.actor.interact(_p);
    if (_t==466) {
        if (!TV_Playing("deep sleep",13.96)) return;
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TV_Check(instance_exists(_d) && string_pos("深度睡眠",_d.text)>0,"sleep line during the third conversation")) return;
        _q.sleepChannel=_s.channel;
    }
    TV_Tactics(_t);
    if (_t==514) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        if (!TV_Check(_s.channel==_q.sleepChannel && audio_is_playing(_q.sleepChannel) &&
            instance_exists(_d) && string_pos("治疗模式",_d.text)>0,"tactic changes while sleep line keeps playing"))return;
    }
    if (_t==534) {
        if (!TV_Check(!_s.quiet && get_timer()-_q.ended<900000 &&
            (_s.channel==-1 || !audio_is_playing(_s.channel)),"return to guard in the one-second gap stays silent"))return;
    }
    if (_t==594 && !TV_Check(_s.channel==-1 || !audio_is_playing(_s.channel),"no stale voice queued"))return;
    if (_t==620 && !TV_Playing("heal only",2.431))return;
    if (_t==626 || _t==627) variable_global_set("__K_CANCEL_PRESSED",_t==626);
    if (_t==720) _p.hp=16;
    if (_t==746) {
        if (!TV_Playing("automatic care without chat",2.365)) return;
        var _hud=instance_find(asset_get_index("objGUIIngameController"),0);
        if (!TV_Check(string_pos("医疗进程",string(_hud.chat.data))==0,"treatment text suppressed independently")) return;
    }
    if (_t==790) TV_Fn("npc_set_amity")(_s.index,60);
    if (_t==920) {WORLD.daytimeTime=.72; WORLD.daytimeTimeTo=.72;}
    if (_t==964) {
        Entity.SetPosition(_p,_s.actor.x,_s.actor.y+16);
        _s.actor.interact(_p);
    }
    if (_t==994) {
        var _d=instance_find(asset_get_index("objGUINPCController"),0);
        show_debug_message("EVENING TALK "+(instance_exists(_d)?_d.text:"closed"));
        if (!TV_Check(instance_exists(_d) && string_pos("巡林者先生向我推荐",_d.text)>0,"evening remark reaches the next conversation with chat off")) return;
        _q.shot="evening-talk";
    }
    if (_t==1001 || _t==1002) variable_global_set("__K_CANCEL_PRESSED",_t==1001);
    if (_t==1040) TV_Fn("npc_set_amity")(_s.index,100);
    if (_t>=1080 && get_timer()>=_s.nextCast) {
        if (!variable_struct_exists(_q,"startVisits")) _q.startVisits=_t;
        var _visit=(_t-_q.startVisits) div 60, _step=(_t-_q.startVisits) mod 60;
        if (_step==0) _s.actor.interact(_p);
        if (_step==27) {
            var _d=instance_find(asset_get_index("objGUINPCController"),0);
            if (!TV_Check(instance_exists(_d),"ordinary conversation "+string(_visit))) return;
            if (string_pos("把表格收起来",_d.text)>0) {
                _q.shot="tea";
                _q.tea=true;
            }
        }
        if (_step==42 || _step==43) variable_global_set("__K_CANCEL_PRESSED",_step==42);
        if (_step!=50) return;
        if (!variable_struct_exists(_q,"tea")) {
            if (_visit>7) TV_Check(false,"full amity conversation missing");
            return;
        }
        TV_Check(true,"tea conversation at full amity");
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
OnModDrawGUIEnd(function(){
    var _q=global.TV;
    if (_q.shot!="") {screen_save("@QA_GAME@"+_q.shot+".png");_q.shot="";}
});
