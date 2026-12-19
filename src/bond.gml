// Use native amity, the game's daily gift rule and the NPC page of the Codex.
// Like the librarian, she can be discovered without moving into a town house.
function TrailCompanion_GiftProfile(_s,_row,_f,_visitor) {
    var _items=variable_global_get("__DB_ITEM");
    var _id=TrailCompanion_IndexRows(_items);
    _row[_f.can_join_community]=_visitor[_f.can_join_community];
    _row[_f.has_amity]=true;
    _row[_f.giftable]=true;
    _row[_f.likes]=[[_id.life_flower],[_id.top_book02],[_id.circuitry_piece],[_id.cake],[_id.golden_crab]];
    _row[_f.dislikes]=[[_id.bomb],[_id.poison_stem],[_id.cursed_cloth],[_id.dubious_food]];
    var _w=_s.words;
    _row[_f.lore]=_w.lore;
    _row[_f.dialogue_like]=[[_w.giftLike]];
    _row[_f.dialogue_neutral]=[[_w.giftNeutral]];
    _row[_f.dialogue_dislike]=[[_w.giftDislike]];
    _row[_f.dialogue_max_amity]=[[_w.giftFull]];
    _s.gifts=[TrailCompanion_Item(_id.compass),TrailCompanion_Item(_id.crystal_tricolor),
        TrailCompanion_Item(_id.top_musicbox)];
    return _row;
}

function TrailCompanion_Discover(_s) {
    var _flags=variable_global_get("__WORLD_FLAGS");
    _flags.npcUnlocks[_s.index]=true;
}

// The gift dialog recreates the NPC controller with its own reply. Do not
// replace the result of an accepted gift with an unrelated ambient greeting.
function TrailCompanion_GiftReply(_s,_text) {
    var _keys=["giftLike","giftNeutral","giftDislike","giftFull"];
    for (var _i=0;_i<array_length(_keys);_i++) {
        var _key=_keys[_i];
        if (_text==variable_struct_get(_s.words,_key)) return _key;
    }
    return "";
}

function TrailCompanion_RefreshBond(_s) {
    var _points=_s.amity(_s.index), _cap=variable_global_get("__CONF__").npc.AmityMax;
    _s.full=_points>=_cap;
    _s.level=_points*5>=_cap*3 ? 1+_s.mastery : 0;
    _s.skill=_s.treatments[_s.level];
}

// The controller keeps the text it was given even after a language switch.
// Keep the original action until it gives way to the mastery offering.
function TrailCompanion_GiftAction(_s,_d) {
    var _options=_d.options;
    for (var _i=0;_i<array_length(_options);_i++) {
        if (_options[_i][2]!=_s.giftIcon) continue;
        if (_s.full) array_delete(_options,_i,1);
        else _options[_i][0]=_s.words.gift;
        _d.options=_options;
        return;
    }
}

function TrailCompanion_BondDialogue(_s,_d) {
    var _wasBasic=_s.level==0, _wasFull=_s.full;
    TrailCompanion_RefreshBond(_s);
    var _reply=TrailCompanion_GiftReply(_s,_d.text);
    if (_reply=="giftFull" && !_wasFull) return _reply;
    if (_reply!="" && _reply!="giftFull") return (_wasBasic && _s.level>0) ? "unlocked" : _reply;
    _s.visits++;
    return TrailCompanion_Topic(_s);
}

function TrailCompanion_Offering(_s) {
    if (!_s.full || _s.mastery>=array_length(_s.gifts)) return undefined;
    return _s.gifts[_s.mastery];
}

function TrailCompanion_GiveOffering(_s) {
    var _gift=TrailCompanion_Offering(_s);
    if (is_undefined(_gift)) return "masteryDone";
    var _take=TrailCompanion_BagChange(_gift.id,-1);
    if (_take.status=="protected") return "giftProtected";
    if (_take.moved!=-1) return "giftMissing";
    if (!TrailCompanion_SaveOrders(_s,true,_s.quiet,_s.readyAt,false,_s.mastery+1)) {
        var _restore=TrailCompanion_BagChange(_gift.id,1);
        if (_restore.moved!=1) show_debug_message("TrailCompanion: gift refund failed "+_restore.status);
        return "giftFailed";
    }
    TrailCompanion_RefreshBond(_s);
    TrailCompanion_Voice(_s,1);
    return "ok";
}
