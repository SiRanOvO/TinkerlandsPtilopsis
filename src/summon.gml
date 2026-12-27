function TrailCompanion_Ring(_player,_item) {
    var _s=global.TrailCompanion;
    if (_player!=MY_PLAYER || !TrailCompanion_SessionReady() || _s.cooldown>0) return false;
    if (_s.orderIssue!="") {
        var _hud=instance_find(_s.hud,0);
        if (instance_exists(_hud)) {
            var _write=variable_struct_get(_hud.chat,"write");
            _write(variable_struct_get(_s.words,_s.orderIssue),_s.gold);
        }
        _s.cooldown=50;
        return false;
    }
    var _enable=!_s.active;
    if (_enable && !TrailCompanion_Arrive(_s,_player)) return false;
    var _report=_enable && !_s.met && _s.chatEnabled;
    if (!TrailCompanion_SaveOrders(_s,_enable,_s.quiet,_s.readyAt,_report)) {
        if (_enable) TrailCompanion_Leave(_s);
        return false;
    }
    _s.cooldown=50;
    TrailCompanion_PageTurn(_s,_enable);
    if (_enable) {
        TrailCompanion_Discover(_s);
        var _duet=_s.personal && !_s.welcomed;
        _s.welcomed=true;
        _s.ritual.duet=_duet;
        if (_report) _s.replyPending=true;
        if (_s.met) TrailCompanion_Say(_s,_report ? "onboard" : (_s.personal ? "ownerJoin" : "join"),10);
    } else {
        _s.recentTopic="";
        _s.afterDeath=false;
        TrailCompanion_Say(_s,"leave",10);
        TrailCompanion_Leave(_s);
    }
    return true;
}
