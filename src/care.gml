function TrailCompanion_LoadOrders(_s) {
    var _record=TrailCompanion_ReadRecord("player","following");
    var _data=(_record.status=="ok" && _record.version==1) ? _record.data : {};
    _s.active=variable_struct_get(_data,"active") ?? false;
    // Existing followers already met her before the introduction was added.
    _s.met=variable_struct_get(_data,"met") ?? (_record.status=="ok");
    // Prototype saves carry just the active flag.
    _s.quiet=variable_struct_get(_data,"quiet") ?? false;
    _s.readyAt=variable_struct_get(_data,"readyAt") ?? 0;
    // The save uses the old calendar deadline. Track sub-second precision in this process.
    _s.nextCast=get_timer()+max(0,round((_s.readyAt-date_current_datetime())*86400))*1000000;
    _s.pulses=0;
    _s.triage=0;
}

function TrailCompanion_SaveOrders(_s,_active,_quiet,_readyAt,_introduced=false) {
    var _orders={active:_active,quiet:_quiet,readyAt:_readyAt,met:_s.met || _introduced};
    var _status=TrailCompanion_WriteRecord("player","following",1,_orders);
    if (_status!="ok") {
        show_debug_message("TrailCompanion: unable to save orders "+_status);
        return false;
    }
    _s.met=_orders.met;
    _s.active=_active;
    _s.quiet=_quiet;
    _s.readyAt=_readyAt;
    return true;
}

function TrailCompanion_SecondsLeft(_s) {
    return max(0,ceil((_s.nextCast-get_timer())/1000000));
}

// Enkephalin. Twelve half-second notes spread a single rounded 30% HP
// budget over the phrase. Every third note also replenishes mana.
function TrailCompanion_Care(_s,_n,_p) {
    _s.triage=6;
    if (_p.hp<=0 || _p.hpMax<=0) return;
    var _start=_s.pulses==0, _skill=_s.skill;
    if (_start && (_p.hp*2>_p.hpMax || get_timer()<_s.nextCast)) return;
    if (point_distance(_p.x,_p.y,_n.x,_n.y)>_skill.range || !TrailCompanion_Clear(_p.x,_p.y,_n.x,_n.y)) {
        _s.pulses=0;
        return;
    }
    if (_start) {
        if (!TrailCompanion_SaveOrders(_s,true,_s.quiet,date_current_datetime()+_skill.cooldown/86400)) return;
        _s.nextCast=get_timer()+_skill.cooldown*1000000;
        _s.pulses=_skill.notes;
        TrailCompanion_Say(_s,"heal",0);
    }
    _s.pulses--;
    var _note=_skill.notes-_s.pulses;
    if (_p.hp<_p.hpMax) {
        var _total=round(_p.hpMax*.30);
        var _amount=round(_total*_note/_skill.notes)-round(_total*(_note-1)/_skill.notes);
        if (_amount>0) method(_p,asset_get_index("entity_hp_recover"))(min(_p.hpMax-_p.hp,_amount));
    }
    if (_note mod 3==0 && _p.mp<_p.mpMax) {
        var _mana=method(_p,asset_get_index("entity_mp_recover"));
        _mana(min(_p.mpMax-_p.mp,max(1,round(_p.mpMax*.05))));
    }
    _s.triage=_skill.beat;
    _s.chime=_skill.beat;
    _s.playTime=_skill.beat;
    _s.facing=_p.x<_n.x ? -1 : 1;
}
