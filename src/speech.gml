// Surface conversations follow the world's own day/night cycle. With chat
// hidden, keep just the latest encounter for the next face-to-face visit.
function TrailCompanion_Moment(_s,_event) {
    var _close=TrailCompanion_HighAmity(_s.amity(_s.index),variable_global_get("__CONF__").npc.AmityMax);
    var _key=_close ? _event+"Close" : _event;
    if (_s.chatEnabled) TrailCompanion_Say(_s,_key,0);
    else {
        _s.recentTopic=_key;
        _s.recentUntil=get_timer()+60000000;
    }
}

function TrailCompanion_FirstWin(_mob) {
    var _s=global.TrailCompanion;
    if (!_s.active || !instance_exists(_s.actor) || !instance_exists(MY_PLAYER) || MY_PLAYER.isDead ||
        _mob.netRegion!=MY_PLAYER.netRegion || !TrailCompanion_Boss(_mob)) return;
    var _record=variable_struct_get(variable_global_get("__PLAYER_INFO").codex.mobDefeated,string(_mob.mobID));
    if (is_struct(_record) && _record.defeated==1) TrailCompanion_Moment(_s,"victory");
}

function TrailCompanion_TimeGreeting(_s,_p) {
    var _day=_s.isDay();
    if (_day==_s.daylight) return;
    _s.daylight=_day;
    if (_p.netRegion!=0 || _s.pulses>0 || instance_exists(_s.npcUI) || _p.hp*2<=_p.hpMax) return;
    var _now=get_timer()/1000000;
    if (_now>=_s.nextAmbient && _now-_s.lastBolt>=8) {
        TrailCompanion_Moment(_s,_day?"dawn":"night");
    }
}

// Roll only for a new eligible line. Dialogue and chat share the last
// aside so the two channels cannot echo the same one back to back.
function TrailCompanion_Aside(_s) {
    var _points=_s.amity(_s.index), _cap=variable_global_get("__CONF__").npc.AmityMax;
    if (!TrailCompanion_HighAmity(_points,_cap) || irandom(9)!=0) return "";
    var _pool=["asideBook","asideNap","asideChess","asideRecord"];
    var _previous=array_get_index(_pool,_s.lastAside);
    if (_previous>=0) array_delete(_pool,_previous,1);
    _s.lastAside=_pool[irandom(array_length(_pool)-1)];
    return _s.lastAside;
}

// Relocalize the rows we added, without re-posting or refreshing the fade.
function TrailCompanion_RefreshChat(_s) {
    var _hud=instance_find(_s.hud,0);
    if (!instance_exists(_hud)) return;
    var _rows=_hud.chat.data;
    for (var _i=0;_i<array_length(_rows);_i++) {
        var _row=_rows[_i], _tag=variable_struct_get(_row,"TrailCompanion@voice");
        if (!is_undefined(_tag)) _row.text=_s.lines.prefix+variable_struct_get(_s.lines,_tag[0])[_tag[1]];
    }
}

// The HUD revives all old rows on every write. Retain up to two recent
// replies to give the next line context, and leave all non-companion rows alone.
function TrailCompanion_TrimChat(_chat) {
    var _keep=_chat.alpha>0 ? 2 : 0;
    var _rows=_chat.data;
    for (var _i=array_length(_rows)-1;_i>=0;_i--) {
        if (!variable_struct_exists(_rows[_i],"TrailCompanion@voice")) continue;
        if (_keep>0) _keep--;
        else array_delete(_rows,_i,1);
    }
    _chat.data=_rows;
}

function TrailCompanion_Post(_s,_key,_i,_color) {
    var _hud=instance_find(_s.hud,0);
    if (!instance_exists(_hud)) return;
    TrailCompanion_TrimChat(_hud.chat);
    var _write=variable_struct_get(_hud.chat,"write");
    _write(_s.lines.prefix+variable_struct_get(_s.lines,_key)[_i],_color);
    var _rows=_hud.chat.data;
    variable_struct_set(_rows[array_length(_rows)-1],"TrailCompanion@voice",[_key,_i]);
}

function TrailCompanion_Say(_s,_cue,_interval,_ambient=false,_dx=0) {
    if (!_s.chatEnabled && !_s.autoVoice) return;
    var _now=get_timer()/1000000;
    if (_ambient && _now<_s.nextAmbient) return;
    var _last=variable_struct_get(_s.spoken,_cue);
    if (!is_undefined(_last) && _now<_last.expires) return;
    var _key=_cue;
    if (_s.personal && _cue=="idle" && is_undefined(_last)) _key="ownerIdle";
    if (_cue=="join" || _cue=="ownerJoin" || _cue=="idle") {
        var _aside=TrailCompanion_Aside(_s);
        if (_aside!="") _key=_aside;
    }
    var _choices=variable_struct_get(_s.lines,_key);
    var _i=is_undefined(_last) ? 0 : _last.next mod array_length(_choices);
    var _treatment=_cue=="heal" || _cue=="critical";
    var _color=_treatment ? _s.mint : (string_pos("owner",_key)==1 ? _s.gold : _s.voiceColor);
    if (_cue=="fire" && _i==0 && abs(_dx)>=16) _key=_dx<0 ? "leftFire" : "rightFire";
    if (_s.chatEnabled) TrailCompanion_Post(_s,_key,_i,_color);
    variable_struct_set(_s.spoken,_cue,{next:_i+1,expires:_now+_interval});
    _s.nextAmbient=_now+2;
    if (!_s.autoVoice) return;
    if (_cue=="onboard") TrailCompanion_Voice(_s,"onboard");
    if (_key=="join" && _i==0) TrailCompanion_Voice(_s,"greeting");
    if (_key=="ownerJoin") TrailCompanion_Voice(_s,_i==0?"greeting":"hello");
    if (_key=="idle" && _i==0) TrailCompanion_Voice(_s,"nap");
    if (_treatment) TrailCompanion_Voice(_s,"care");
    if (_cue=="fire" && _i==1) TrailCompanion_Voice(_s,"battle");
}

function TrailCompanion_TravelLine(_s,_from) {
    var _home=_s.returning || (_from==2 && _s.region==0 && !WORLD.isRandomIsland);
    if (_home && TrailCompanion_PackPresent(_s)) return;
    var _cue="surface";
    if (_s.returning) _cue="home";
    else if (_s.region==1) _cue="ship";
    else if (_s.region==2) _cue="cave";
    else if (_from!=2) _cue=WORLD.isRandomIsland ? "shore" : "home";
    TrailCompanion_Say(_s,_cue,45,true);
}

function TrailCompanion_BattleLine(_s,_dx) {
    var _now=get_timer()/1000000;
    if (_now-_s.lastBolt>=8) TrailCompanion_Say(_s,"fire",25,false,_dx);
    _s.lastBolt=_now;
}
