// First aid, then Enkephalin and its three mastery ranks. HP and MP are
// whole-cast percentages shared by the live effects and the skill previews.
function TrailCompanion_Treatments() {
    return [
        {range:120,beat:30,notes:3, cooldown:12,health:50, mana:40,manaEvery:1},
        {range:160,beat:18,notes:12,cooldown:16,health:70, mana:55,manaEvery:3},
        {range:160,beat:18,notes:13,cooldown:14,health:80, mana:65,manaEvery:3},
        {range:160,beat:18,notes:14,cooldown:12,health:90, mana:75,manaEvery:3},
        {range:160,beat:15,notes:20,cooldown:10,health:100,mana:90,manaEvery:3}
    ];
}

function TrailCompanion_NoteAmount(_maximum,_percent,_index,_count,_strongFirst=false) {
    var _total=round(_maximum*_percent/100);
    // Enkephalin spends a quarter of its HP budget on the first note.
    if (_strongFirst) {
        var _first=round(_total/4);
        if (_index==1) return _first;
        _total-=_first;
        _index--;
        _count--;
    }
    return round(_total*_index/_count)-round(_total*(_index-1)/_count);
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
    _s.bookmark=variable_struct_get(_data,"bookmark") ?? 0;
    _s.present=variable_struct_get(_data,"present") ?? {item:"",nextAt:0};
    _s.present.recent=variable_struct_get(_s.present,"recent") ?? [];
    _s.presentCheck=get_timer()/1000000+1.5;
    TrailCompanion_RefreshBond(_s);
    _s.readyAt=variable_struct_get(_data,"readyAt") ?? 0;
    // The save uses the old calendar deadline. Track sub-second precision in this process.
    _s.nextCast=get_timer()+max(0,round((_s.readyAt-date_current_datetime())*86400))*1000000;
    _s.pulses=0;
    _s.triage=0;
    _s.phrase=_s.skill;
}

function TrailCompanion_SaveOrders(_s,_active,_quiet,_readyAt,_introduced=false,_mastery=undefined,_bookmark=undefined) {
    var _orders={active:_active,quiet:_quiet,readyAt:_readyAt,met:_s.met || _introduced,
        mastery:_mastery ?? _s.mastery,bookmark:_bookmark ?? _s.bookmark,present:_s.present};
    var _status=TrailCompanion_WriteRecord("player","following",1,_orders);
    if (_status!="ok") {
        show_debug_message("TrailCompanion: unable to save orders "+_status);
        return false;
    }
    _s.met=_orders.met;
    _s.mastery=_orders.mastery;
    _s.bookmark=_orders.bookmark;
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
    if (_start) {
        // Acquire the player once. Later notes stay with that player even
        // during a dash or while the follower catches up around a corner.
        if (point_distance(_p.x,_p.y,_n.x,_n.y)>_skill.range || !TrailCompanion_Clear(_p.x,_p.y,_n.x,_n.y)) return;
        if (!TrailCompanion_SaveOrders(_s,true,_s.quiet,date_current_datetime()+_skill.cooldown/86400)) return;
        _s.phrase=_skill;
        _s.nextCast=get_timer()+_skill.cooldown*1000000;
        _s.pulses=_skill.notes;
        TrailCompanion_Say(_s,_p.hp*5<=_p.hpMax ? "critical" : "heal",0);
    }
    _s.pulses--;
    var _note=_skill.notes-_s.pulses;
    if (_p.hp<_p.hpMax) {
        var _amount=TrailCompanion_NoteAmount(_p.hpMax,_skill.health,_note,_skill.notes,_skill!=_s.treatments[0]);
        if (_amount>0) method(_p,asset_get_index("entity_hp_recover"))(min(_p.hpMax-_p.hp,_amount));
    }
    if (_note mod _skill.manaEvery==0 && _p.mp<_p.mpMax) {
        var _restore=TrailCompanion_NoteAmount(_p.mpMax,_skill.mana,_note div _skill.manaEvery,
            _skill.notes div _skill.manaEvery);
        if (_restore>0) method(_p,asset_get_index("entity_mp_recover"))(min(_p.mpMax-_p.mp,_restore));
    }
    // Keep the original downbeat even when a frame straddles a note.
    // Never emit two healing events in the same update.
    _s.triage=_skill.beat+_carry;
    _s.chime=_skill.beat;
    _s.playTime=_skill.beat;
    _s.facing=_p.x<_n.x ? -1 : 1;
}
