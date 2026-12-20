// Observe the native beach track and the footsteps the player can hear.
// Move only the follower first. End with a player walk as a positive control.
function TM_Fn(_name) {return method(undefined,asset_get_index(_name));}
function TM_Check(_ok,_label) {
    show_debug_message((_ok?"QOLPROBE_PASS ":"QOLPROBE_FAIL ")+_label);
    if (!_ok) game_end();
    return _ok;
}
OnModLoad(function(){global.TM={frame:0,tick:0,feet:[],distance:0,steps:0,peak:0};});
OnModUpdate(function(){
    var _q=global.TM;_q.frame++;
    if (_q.frame==24) {
        var _options=variable_global_get("__USER_OPTIONS");
        if (!TM_Check(audio_system_is_available() && _options.volumeMaster==1 && _options.volumeMusic==1 &&
            _options.volumeSFX==1 && audio_get_master_gain(0)==0,"music and SFX at full volume, listener muted")) return;
        var _sounds=asset_get_ids(asset_sound);
        for (var _i=0;_i<array_length(_sounds);_i++)
            if (string_pos("sndPlayerFootsteps",audio_get_name(_sounds[_i]))==1) array_push(_q.feet,_sounds[_i]);
        _q.track=asset_get_index("musBeach");
        var _load=variable_global_get("__LOAD_INFORMATION");
        _load.player="@QA_PLAYER@";_load.mainIslandName="@QA_WORLD_SLOT@";
        TM_Fn("game_load_save")("@QA_WORLD@");
    }
    var _p=MY_PLAYER;
    if (!instance_exists(_p)||!MINIMAP.initialized||WORLD.currentRegion!=_p.netRegion) return;
    _q.tick++;
    var _t=_q.tick,_bag=variable_global_get("__INVENTORY"),_s=global.TrailCompanion;
    if (_t<50) return;
    _p.inputAllowed=true;_p.canBeDamaged=false;
    if (_t==50) {
        Container.Clear(_bag);
        TM_Fn("container_item_add_position")(0,0,"TrailCompanion@bell",_bag,1);
        Entity.SetPosition(_p,1480,1752); _p.hp=_p.hpMax;
    }
    var _level=audio_sound_get_gain(_q.track);
    if (_t mod 60==0)
        show_debug_message("MIX "+string([_t,_level,_s.channel!=-1 && audio_is_playing(_s.channel),_q.steps]));
    if (_t==430) {
        _q.before=_level;
        if (!TM_Check(audio_is_playing(_q.track) && _level>.22,"beach music audible before summon"))return;
    }
    if (_t==440 || _t==441) {
        variable_global_set("__MOUSE_WINDOW_X__",566);
        variable_global_set("__MOUSE_WINDOW_Y__",270);
        variable_global_set("__K_USE_ITEM_PRESSED",_t==440);
        variable_global_set("__K_USE_ITEM",_t==440);
        variable_global_set("__K_USE_ITEM_RELEASED",_t==441);
    }
    var _n=_s.actor;
    if (_t==540) {
        if (!TM_Check(instance_exists(_n) && audio_is_playing(_s.channel) &&
            abs(audio_sound_get_gain(_s.channel)-.70)<.01,"onboarding plays at default gain"))return;
        _q.x=_n.x;
    }
    if (_t==550 || _t==810) Entity.SetPosition(_p,1656,1752);
    if (_t==680) Entity.SetPosition(_p,1480,1752);
    if (_t>=540 && _t<=925) {
        _q.distance+=abs(_n.x-_q.x);_q.x=_n.x;
        if (!audio_is_playing(_s.channel)) {TM_Check(false,"shortened greeting");return;}
        _q.peak=max(_q.peak,_level);
    }
    if ((_t>=540 && _t<=925) || _t>=1620) {
        for(var _i=0;_i<array_length(_q.feet);_i++)
            if(audio_is_playing(_q.feet[_i])) {_q.steps++;break;}
    }
    if (_t==925) {
        show_debug_message("FOLLOW "+string([_q.distance,_q.steps,_q.before,_q.peak]));
        if (!TM_Check(_q.distance>370 && _q.steps==0,"follower crosses sand without rapid footstep sounds"))return;
        if (!TM_Check(_q.peak>0 && _q.peak<_q.before*.50,"live music softens throughout the recorded line"))return;
    }
    if (_t==1620) {
        show_debug_message("RESTORED "+string([_q.before,_q.peak,_level]));
        if (!TM_Check((_s.channel==-1 || !audio_is_playing(_s.channel)) && audio_is_playing(_q.track) &&
            _level>=_q.before*.90 && variable_global_get("__USER_OPTIONS").volumeMusic==1,
            "music recovered after playback with original setting")) return;
        _q.start=_p.x;
        method(_p,asset_get_index("entity_goto"))(1480,1752);
    }
    if (_t==1770) {
        show_debug_message("WALK "+string([_q.start,_p.x,_q.steps]));
        if (!TM_Check(abs(_p.x-_q.start)>60 && _q.steps>0,"player still has normal walking sounds"))return;
        show_debug_message("QOLPROBE_DONE");game_end();
    }
});
