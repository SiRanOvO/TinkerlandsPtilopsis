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

// Send directly to the local HUD. The native chat owns history, wrap and fade.
// Ambient lines can yield to recent events. Never replay a stale line later.
function TrailCompanion_Say(_s,_cue,_interval,_ambient=false,_dx=0) {
    if (!_s.chatEnabled) return;
    var _now=get_timer()/1000000;
    if (_ambient && _now<_s.nextAmbient) return;
    var _last=variable_struct_get(_s.spoken,_cue);
    if (!is_undefined(_last) && _now<_last.expires) return;
    var _hud=instance_find(_s.hud,0);
    if (!instance_exists(_hud)) return;
    var _key=_cue;
    if (_s.personal && _cue=="idle" && is_undefined(_last)) _key="ownerIdle";
    if (_cue=="join" || _cue=="ownerJoin" || _cue=="idle") {
        var _aside=TrailCompanion_Aside(_s);
        if (_aside!="") _key=_aside;
    }
    var _choices=variable_struct_get(_s.lines,_key);
    var _i=is_undefined(_last) ? 0 : _last.next mod array_length(_choices);
    TrailCompanion_TrimChat(_hud.chat);
    var _write=variable_struct_get(_hud.chat,"write");
    var _color=_cue=="heal" ? _s.mint : (string_pos("owner",_key)==1 ? _s.gold : _s.voiceColor);
    if (_cue=="fire" && _i==0 && abs(_dx)>=16) _key=_dx<0 ? "leftFire" : "rightFire";
    _write(_s.lines.prefix+variable_struct_get(_s.lines,_key)[_i],_color);
    var _rows=_hud.chat.data;
    variable_struct_set(_rows[array_length(_rows)-1],"TrailCompanion@voice",[_key,_i]);
    variable_struct_set(_s.spoken,_cue,{next:_i+1,expires:_now+_interval});
    _s.nextAmbient=_now+2;
    if (_cue=="onboard") TrailCompanion_Voice(_s,"onboard");
    if (_key=="join" && _i==0) TrailCompanion_Voice(_s,"greeting");
    if (_key=="ownerJoin") TrailCompanion_Voice(_s,_i==0?"greeting":"hello");
    if (_cue=="idle") TrailCompanion_Voice(_s,_key=="idle"&&_i==0?"nap":"doze");
    if (_cue=="heal") TrailCompanion_Voice(_s,_i==0?"care":"quiet");
    if (_cue=="fire" && _i==1) TrailCompanion_Voice(_s,"battle");
}

function TrailCompanion_TravelLine(_s,_from) {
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
