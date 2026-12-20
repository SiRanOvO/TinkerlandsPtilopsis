// First aid is the three-note rescue from the original companion.
// Enkephalin follows Lv.7 / M1 / M2 / M3. Each extra second of the
// original duration adds half a second here. Only M3 speeds up the beat.
function TrailCompanion_Treatments() {
    var _list=[{range:120,beat:45,notes:3,cooldown:20,health:.15,manaEvery:1}];
    var _duration=[36,37,38,40], _initial=[75,78,82,85];
    for (var _i=0;_i<4;_i++) {
        var _beat=_i==3 ? 24 : 30;
        var _notes=(360+30*(_duration[_i]-36)) div _beat;
        array_push(_list,{range:160,beat:_beat,notes:_notes,cooldown:30-(_initial[_i]-75),
            health:_notes/40,manaEvery:3});
    }
    return _list;
}

function TrailCompanion_LoadOrders(_s) {
    var _record=TrailCompanion_ReadRecord("player","following");
    // Only promote a verified v1 backup. Ordinary writes intentionally
    // refuse a backup until it has been restored to the current slot.
    if (_record.status=="backup" && _record.version==1) {
        var _status=TrailCompanion_RestoreRecord("player","following");
        if (_status=="ok") _record=TrailCompanion_ReadRecord("player","following");
        else show_debug_message("TrailCompanion: cannot restore orders "+_status);
    }
    var _available=_record.status=="ok" && _record.version==1;
    _s.orderIssue="";
    if (!_available && _record.status!="missing") {
        _s.orderIssue=(_record.status=="ok" || _record.status=="backup") && _record.version!=1
            ? "ordersVersion" : "ordersDamaged";
    }
    var _data=_available ? _record.data : {};
    _s.active=variable_struct_get(_data,"active") ?? false;
    // Existing followers already met her before the introduction was added.
    _s.met=variable_struct_get(_data,"met") ?? _available;
    // Prototype saves carry just the active flag.
    _s.quiet=variable_struct_get(_data,"quiet") ?? false;
    _s.mastery=variable_struct_get(_data,"mastery") ?? 0;
    TrailCompanion_RefreshBond(_s);
    _s.readyAt=variable_struct_get(_data,"readyAt") ?? 0;
    // The save uses the old calendar deadline. Track sub-second precision in this process.
    _s.nextCast=get_timer()+max(0,round((_s.readyAt-date_current_datetime())*86400))*1000000;
    _s.pulses=0;
    _s.triage=0;
    _s.phrase=_s.skill;
}

function TrailCompanion_SaveOrders(_s,_active,_quiet,_readyAt,_introduced=false,_mastery=undefined) {
    var _orders={active:_active,quiet:_quiet,readyAt:_readyAt,met:_s.met || _introduced,
        mastery:_mastery ?? _s.mastery};
    var _status=TrailCompanion_WriteRecord("player","following",1,_orders);
    if (_status!="ok") {
        show_debug_message("TrailCompanion: unable to save orders "+_status);
        return false;
    }
    _s.met=_orders.met;
    _s.mastery=_orders.mastery;
    _s.active=_active;
    _s.quiet=_quiet;
    _s.readyAt=_readyAt;
    return true;
}

function TrailCompanion_SecondsLeft(_s) {
    return max(0,ceil((_s.nextCast-get_timer())/1000000));
}

// Changing tactics or improving a skill mid-phrase never alters its remaining
// notes or the cooldown that was already committed at the first note.
function TrailCompanion_Care(_s,_n,_p) {
    var _carry=_s.pulses>0 ? _s.triage : 0;
    _s.triage=6;
    if (_p.hp<=0 || _p.hpMax<=0) return;
    var _start=_s.pulses==0;
    if (_start && (_p.hp*2>_p.hpMax || get_timer()<_s.nextCast)) return;
    if (_start) TrailCompanion_RefreshBond(_s);
    var _skill=_start ? _s.skill : _s.phrase;
    if (point_distance(_p.x,_p.y,_n.x,_n.y)>_skill.range || !TrailCompanion_Clear(_p.x,_p.y,_n.x,_n.y)) {
        _s.pulses=0;
        return;
    }
    if (_start) {
        if (!TrailCompanion_SaveOrders(_s,true,_s.quiet,date_current_datetime()+_skill.cooldown/86400)) return;
        _s.phrase=_skill;
        _s.nextCast=get_timer()+_skill.cooldown*1000000;
        _s.pulses=_skill.notes;
        TrailCompanion_Say(_s,"heal",0);
    }
    _s.pulses--;
    var _note=_skill.notes-_s.pulses;
    if (_p.hp<_p.hpMax) {
        var _total=round(_p.hpMax*_skill.health);
        var _amount=round(_total*_note/_skill.notes)-round(_total*(_note-1)/_skill.notes);
        if (_amount>0) method(_p,asset_get_index("entity_hp_recover"))(min(_p.hpMax-_p.hp,_amount));
    }
    if (_note mod _skill.manaEvery==0 && _p.mp<_p.mpMax) {
        var _mana=method(_p,asset_get_index("entity_mp_recover"));
        _mana(min(_p.mpMax-_p.mp,max(1,round(_p.mpMax*_s.manaRate))));
    }
    // Keep the original downbeat even when a frame straddles a note.
    // Never emit two healing events in the same update.
    _s.triage=_skill.beat+_carry;
    _s.chime=_skill.beat;
    _s.playTime=_skill.beat;
    _s.facing=_p.x<_n.x ? -1 : 1;
}
