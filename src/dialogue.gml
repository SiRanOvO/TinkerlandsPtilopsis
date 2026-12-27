// The NPC and the HUD share one introduction. Localize only on registration.
function TrailCompanion_Lines(_zh) {
    var _data=json_parse(_zh ? @LINES_ZH@ : @LINES_EN@);
    _data.chat.prefix=_zh ? "白面鸮：" : "Ptilopsis: ";
    return _data;
}

function TrailCompanion_TalkTo(_s) {
    if (!instance_exists(_s.actor) || !_s.active) return noone;
    var _d=instance_find(_s.npcUI,0);
    if (!instance_exists(_d) || _d.npc!=_s.actor || _d.exitPressed || _d.afterFrame<2) return noone;
    return _d;
}

function TrailCompanion_Topic(_s) {
    var _p=MY_PLAYER;
    // With chat turned off the first spoken introduction belongs here instead.
    if (!_s.met) {
        _s.replyPending=TrailCompanion_SaveOrders(_s,true,_s.quiet,_s.readyAt,true);
        return "onboard";
    }
    if (_s.quiet && _s.visits==1) return "quiet";
    if (_s.recentTopic!="") {
        var _topic=_s.recentTopic;
        _s.recentTopic="";
        if (get_timer()<_s.recentUntil) return _topic;
    }
    if (_s.pulses>0) return "care";
    if (_p.hp*2<=_p.hpMax) return _s.nextCast>get_timer() ? "charging" : "care";
    if (_p.netRegion==1) return "sea";
    if (_p.netRegion==2) return "cave";
    if (_s.nextCast>get_timer()) return "recovered";
    if (get_timer()/1000000-_s.lastBolt<6) return "battle";
    if (WORLD.isRandomIsland) return "shore";
    if (_s.replyPending) {
        _s.replyPending=false;
        return _s.personal ? "ownerHello" : "hello";
    }
    // Start after two ordinary conversations. Only another quiet visit can
    // finish the sentence, even after a gift, treatment or game restart.
    if (_s.full && _s.bookmark<2 && (_s.bookmark==1 || _s.talks>=2)) {
        var _next=_s.bookmark+1;
        if (TrailCompanion_SaveOrders(_s,_s.active,_s.quiet,_s.readyAt,false,undefined,_next)) {
            return _next==1 ? "bookmark" : "bookmarkResume";
        }
    }
    var _aside=TrailCompanion_Aside(_s);
    if (_aside!="") return _aside;
    var _topics=["nap","sleep","lab","joke","optimize",_s.personal ? "ownerHello" : "hello"];
    if (_s.level>0) array_push(_topics,"speech");
    if (_s.full) {
        array_insert(_topics,1,"tea");
        array_insert(_topics,5,"tuning");
        array_push(_topics,_s.personal ? "ownerTrust" : "trust");
    }
    var _key=_topics[_s.talks mod array_length(_topics)];
    _s.talks++;
    return _key;
}

// NPC actions are laid out right-to-left, with the icon after the text.
// Keep the stock gift widget and its callback on the far right.
function TrailCompanion_Actions(_s) {
    var _z=GUI_SCALE, _x=display_get_gui_width()/2, _y=display_get_gui_height()/2;
    // All measured strings belong to this conversation, language, mastery
    // and GUI geometry. Rebuild on their next use, never on every draw.
    _s.centerX=_x; _s.centerY=_y; _s.dialogueScale=_z;
    _s.study=undefined; _s.materials=undefined;
    _s.materialHover=-1; _s.materialPress=-1;
    var _cn=TrailCompanion_Chinese();
    var _right=_x+142.5*_z, _top=round(_y-1.5*_z), _h=round(12*_z);
    var _buttons=array_create(4,undefined), _cost=TrailCompanion_Offering(_s);
    if (!_s.full) _right-=(_cn?42.5:40)*_z;
    var _widths=_cn ? [56.5,56.5,56.5,39.5] : [54,60,61,47];
    var _indices=is_undefined(_cost) ? [3,1,0] : [2,3,1,0];
    for (var _i=0;_i<array_length(_indices);_i++) {
        var _k=_indices[_i], _w=_widths[_k]*_z;
        var _left=round(_right-_w), _end=_left+round(_w);
        _buttons[_k]={x:_left,endX:_end,w:round(_w),textX:_left+3*_z,iconX:round(_end-8*_z)};
        _right-=_w+3*_z;
    }
    return {top:_top,h:_h,mid:round(_top+_h/2),buttons:_buttons,cost:_cost,
        keys:["__K_MENU_LEFT_CLICK_PRESSED","__K_MENU_LEFT_CLICK","__K_MENU_LEFT_CLICK_RELEASED",
            "__K_CANCEL_PRESSED","__K_INVENTORY_PICKUP_ITEM_PRESSED","__K_INVENTORY_PICKUP_ITEM_RELEASED"]};
}

function TrailCompanion_OrdersInput(_s,_d) {
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    _s.hover=-1;
    var _row=_s.actions;
    if (_my>=_row.top && _my<_row.top+_row.h) {
        for (var _i=0;_i<4;_i++) {
            var _b=_row.buttons[_i];
            if (!is_undefined(_b) && _mx>=_b.x && _mx<_b.endX) {_s.hover=_i;break;}
        }
    }
    if (variable_global_get("__K_MENU_LEFT_CLICK_PRESSED")) _s.pressed=_s.hover;
    if (!variable_global_get("__K_MENU_LEFT_CLICK_RELEASED")) return;
    var _choice=_s.pressed;
    _s.pressed=-1;
    if (_choice<0 || _choice!=_s.hover) return;
    if (_choice==3) {
        _s.bookOpen=true;
        _s.hover=-1;
        _d.visible=false;
        return;
    }
    if (_choice==2) {
        var _result=TrailCompanion_GiveOffering(_s);
        if (_result=="ok") {
            _s.topic="mastery"+string(_s.mastery);
            _s.noticeUntil=0;
            _s.actions=TrailCompanion_Actions(_s);
            _s.hover=-1;
        } else {
            _s.notice=_result;
            _s.noticeUntil=get_timer()+2400000;
        }
        return;
    }
    if (_s.quiet==(_choice==1)) return;
    if (TrailCompanion_SaveOrders(_s,true,_choice==1,_s.readyAt)) {
        _s.topic=_s.quiet ? "quiet" : "cover";
        if (_s.quiet) TrailCompanion_Voice(_s,"quiet");
        _s.pluck=0;
        if (_s.chime<=0) _s.playTime=0;
    }
}

OnModDrawEnd(function() {
    var _s=global.TrailCompanion;
    if (!_s.active || (_s.dialogue==noone && !instance_exists(_s.npcUI))) return;
    var _d=TrailCompanion_TalkTo(_s);
    if (_s.dialogue!=_d || _s.dialogueLanguage!=_s.locale ||
        (instance_exists(_d) && (_s.dialogueScale!=GUI_SCALE || _s.centerX!=display_get_gui_width()/2 || _s.centerY!=display_get_gui_height()/2))) {
        if (_s.dialogue!=_d) {
            _s.lookup=undefined;
            _s.bookOpen=false;
            _s.returningToTalk=false;
            _s.noticeUntil=0;
            if (instance_exists(_d)) {
                _s.topic=TrailCompanion_BondDialogue(_s,_d);
                TrailCompanion_TalkVoice(_s,_s.topic);
            }
        }
        _s.dialogue=_d;
        _s.dialogueLanguage=_s.locale;
        _s.pressed=-1;
        if (instance_exists(_d)) {
            TrailCompanion_GiftAction(_s,_d);
            _s.actions=TrailCompanion_Actions(_s);
        }
    }
    if (!instance_exists(_d)) return;
    if (is_struct(_s.lookup)) {
        TrailCompanion_LookupInput(_s,_d);
        if (is_struct(_s.lookup)) return;
    }
    if (!TrailCompanion_MaterialInput(_s,_d)) {
        if (_s.bookOpen) TrailCompanion_StudyInput(_s,_d);
        else TrailCompanion_OrdersInput(_s,_d);
    }
    // Draw complete lines once, with their measured scale. Restore the text
    // after the native draw so the controller still exposes its dialogue.
    if (!_s.bookOpen && !is_struct(_s.lookup)) _d.text="";
});

function TrailCompanion_OrderButton(_s,_index,_label,_icon) {
    var _z=_s.dialogueScale, _row=_s.actions, _b=_row.buttons[_index];
    var _hot=_s.hover==_index, _down=_hot && _s.pressed==_index;
    var _mid=_row.mid+(_down?1:0);
    draw_sprite_stretched(_s.button,_down?2:(_hot?1:0),_b.x,_row.top,_b.w,_row.h);
    GUI.DrawText(_b.textX,_mid,_label,4,_hot?_s.gold:c_white,1,_z);
    draw_sprite_ext(_icon,0,_b.iconX,_mid,_z,_z,0,c_white,1);
}

function TrailCompanion_PrepareMaterials(_s,_w,_z) {
    var _rank=_s.mastery+1, _cost=_s.gifts[_s.mastery];
    var _next=_s.treatments[_rank+1], _words=_s.words;
    var _text=TrailCompanion_RecoveryText(_s,_next);
    var _labels=[];
    for (var _i=0;_i<array_length(_cost);_i++) {
        var _item=_cost[_i][0];
        array_push(_labels,{item:_item,need:_cost[_i][1]});
    }
    var _type=TrailCompanion_FitLine(_s,_text,_z,_w-18*_z);
    return {z:_z,rows:_labels,snapshot:"",h:round((52+18*array_length(_cost))*_z),red:make_color_rgb(255,150,127),
        rowTop:47*_z,rowHeight:18*_z,
        linked:TrailCompanion_HasJEI(),
        title:_words.rank+string(_rank),cooldown:_words.cooldown+string(_next.cooldown)+_words.seconds,
        bonus:_words.bonus+string(TrailCompanion_AttackBonus(_rank+1))+"%",
        text:_text,size:_type};
}

function TrailCompanion_MaterialList(_s,_x,_y,_z) {
    var _w=174*_z, _tip=_s.materials;
    if (is_undefined(_tip) || _tip.z!=_z) {
        _tip=TrailCompanion_PrepareMaterials(_s,_w,_z);
        _s.materials=_tip;
    }
    var _bag=variable_global_get("__INVENTORY"), _snapshot=Container.Export(_bag);
    if (_tip.snapshot!=_snapshot) {
        _tip.snapshot=_snapshot;
        _tip.issue=TrailCompanion_CheckTraining(_s.gifts[_s.mastery],json_parse(_snapshot).items,_tip.rows);
        for (var _i=0;_i<array_length(_tip.rows);_i++) {
            var _row=_tip.rows[_i], _stock=_row.stock;
            _row.have=string(_stock.count)+" / "+string(_row.need);
            _row.color=_stock.count>=_row.need ? _s.mint : _tip.red;
            if (_stock.blocked) {
                _row.have=_s.words.protectedStack+"  "+_row.have;
                _row.color=_s.gold;
            }
            _row.size=TrailCompanion_FitLine(_s,_row.item.label,_z,_w-(_stock.blocked?117:83)*_z);
        }
    }
    _tip.x=_x; _tip.y=_y; _tip.w=_w;
    draw_sprite_stretched(_s.card,0,_x,_y,_w,_tip.h);
    var _warn=!_s.bookOpen && get_timer()<_s.noticeUntil && (_s.notice==_tip.issue || _s.notice=="giftFailed");
    var _title=_warn ? variable_struct_get(_s.words,_s.notice) : _tip.title;
    GUI.DrawText(_x+9*_z,_y+11*_z,_title,4,_warn?_tip.red:_s.gold,1,_z);
    if (!_warn) GUI.DrawText(_x+_w-9*_z,_y+11*_z,_tip.cooldown,6,_s.ice,1,.94*_z);
    GUI.DrawText(_x+9*_z,_y+25*_z,_tip.text,4,c_white,1,_tip.size);
    GUI.DrawText(_x+9*_z,_y+39*_z,_tip.bonus,4,_s.ice,1,_z);
    for (var _i=0;_i<array_length(_tip.rows);_i++) {
        var _row=_tip.rows[_i], _item=_row.item;
        var _top=_y+_tip.rowTop+_i*_tip.rowHeight;
        var _cy=round(_top+_tip.rowHeight/2);
        if (_s.materialHover==_i) {
            var _fill=_s.materialPress==_i ? make_color_rgb(88,60,79) : make_color_rgb(65,44,65);
            TrailCompanion_UIFill([_x+3*_z,_top,_w-6*_z,_tip.rowHeight],_fill);
        }
        draw_sprite_ext(_item.icon,0,round(_x+15*_z),_cy,_z,_z,0,c_white,1);
        GUI.DrawText(_x+28*_z,_cy,_item.label,4,c_white,1,_row.size);
        GUI.DrawText(_x+_w-9*_z,_cy,_row.have,6,_row.color,1,_z);
    }
}

OnModDrawGUIEnd(function() {
    var _s=global.TrailCompanion, _d=_s.dialogue;
    if (!instance_exists(_d) || _d!=TrailCompanion_TalkTo(_s)) return;
    var _old=draw_get_color(), _alpha=draw_get_alpha(), _filter=gpu_get_texfilter();
    draw_set_alpha(1);
    if (is_struct(_s.lookup)) {
        TrailCompanion_DrawLookup(_s);
    } else if (_s.bookOpen) {
        TrailCompanion_DrawStudy(_s);
    } else {
        var _cx=_s.centerX, _cy=_s.centerY, _z=_s.dialogueScale;
        var _words=_s.words, _gift=_s.actions.cost;
        _d.text=variable_struct_get(_words,_s.topic);
        TrailCompanion_PrintTalk(_s,_d.text,_cx,_cy,_z);
        TrailCompanion_OrderButton(_s,0,_words.guard,_s.quiet?_s.art.sword:_s.check);
        TrailCompanion_OrderButton(_s,1,_words.heal,_s.quiet?_s.check:_s.art.cross);
        TrailCompanion_OrderButton(_s,3,_words.skills,_s.tunes);
        if (!is_undefined(_gift)) {
            TrailCompanion_OrderButton(_s,2,_words.training,_s.art.manual);
            if (_s.hover==2) TrailCompanion_MaterialList(_s,_cx-32*_z,_cy+28*_z,_z);
        }
    }
    draw_set_color(_old);
    draw_set_alpha(_alpha);
    gpu_set_texfilter(_filter);
});
