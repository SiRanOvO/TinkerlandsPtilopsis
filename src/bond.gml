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
    _s.gifts=[
        [[TrailCompanion_Item(_id.circuitry_piece),6],[TrailCompanion_Item(_id.potion_musical),3]],
        [[TrailCompanion_Item(_id.crystal_tricolor),8],[TrailCompanion_Item(_id.spiritual_residue),6]],
        [[TrailCompanion_Item(_id.top_musicbox),1],[TrailCompanion_Item(_id.gem_fire),1],
         [TrailCompanion_Item(_id.gem_frost),1],[TrailCompanion_Item(_id.gem_sparkling),1]]
    ];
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

function TrailCompanion_HighAmity(_points,_cap) {
    return _points*5>=_cap*3;
}

function TrailCompanion_RefreshBond(_s) {
    var _points=_s.amity(_s.index), _cap=variable_global_get("__CONF__").npc.AmityMax;
    _s.full=_points>=_cap;
    _s.level=TrailCompanion_HighAmity(_points,_cap) ? 1+_s.mastery : 0;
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

// SiRanLib protects the entire item type when any stack carries special data.
// Use the same inventory snapshot for all rows in the preview or payment.
function TrailCompanion_TrainingStock(_contents,_id) {
    var _available=0, _protected=false;
    for (var _j=0;_j<array_length(_contents);_j++) {
        var _slot=_contents[_j];
        if (_slot[0]!=_id) continue;
        if (_slot[4]!=0 || !is_undefined(_slot[5]) || _slot[6]) _protected=true;
        else _available+=_slot[3];
    }
    return {count:_available,blocked:_protected};
}

function TrailCompanion_CheckTraining(_cost,_contents,_rows=undefined) {
    var _status="ok";
    for (var _i=0;_i<array_length(_cost);_i++) {
        var _stock=TrailCompanion_TrainingStock(_contents,_cost[_i][0].id);
        if (!is_undefined(_rows)) _rows[_i].stock=_stock;
        if (_stock.blocked) _status="giftProtected";
        else if (_stock.count<_cost[_i][1] && _status=="ok") _status="giftMissing";
    }
    return _status;
}

function TrailCompanion_GiveOffering(_s) {
    var _cost=TrailCompanion_Offering(_s);
    var _bag=variable_global_get("__INVENTORY");
    var _status=TrailCompanion_CheckTraining(_cost,json_parse(Container.Export(_bag)).items);
    if (_status!="ok") return _status;
    var _paid=[];
    for (var _i=0;_i<array_length(_cost);_i++) {
        var _row=_cost[_i], _take=TrailCompanion_BagChange(_row[0].id,-_row[1]);
        if (_take.moved<0) array_push(_paid,[_row[0].id,-_take.moved]);
        if (_take.moved!=-_row[1]) {
            show_debug_message("TrailCompanion: training failed "+_row[0].key+" "+_take.status);
            _status="giftFailed";
            break;
        }
    }
    if (_status=="ok" && TrailCompanion_SaveOrders(_s,true,_s.quiet,_s.readyAt,false,_s.mastery+1)) {
        TrailCompanion_RefreshBond(_s);
        return "ok";
    }
    for (var _i=array_length(_paid)-1;_i>=0;_i--) {
        var _restore=TrailCompanion_BagChange(_paid[_i][0],_paid[_i][1]);
        if (_restore.moved!=_paid[_i][1]) show_debug_message("TrailCompanion: training refund failed "+_restore.status);
    }
    return "giftFailed";
}
