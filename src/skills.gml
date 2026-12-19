// Keep complete clauses together at the largest scale the actual font allows.
function TrailCompanion_FitLine(_s,_line,_size,_width) {
    var _font=variable_global_get("__FONTS").normalString;
    var _run=_s.measure("["+_font+"]"+_line);
    _run.starting_format(_font,c_white);
    return _size*min(1,_width/max(1,_run.get_width()*_s.textScale(_size)));
}

function TrailCompanion_PrintTalk(_s,_text,_cx,_cy,_z) {
    if (_s.printed!=_text || _s.printScale!=_z) {
        _s.printed=_text;
        _s.printScale=_z;
        _s.paragraph=string_split(_text,chr(10));
        _s.typeSize=_z;
        for (var _i=0;_i<array_length(_s.paragraph);_i++) {
            _s.typeSize=min(_s.typeSize,TrailCompanion_FitLine(_s,_s.paragraph[_i],_z,201*_z));
        }
    }
    var _left=round(_cx-61*_z), _top=_cy-61*_z;
    for (var _i=0;_i<array_length(_s.paragraph);_i++) {
        var _y=round(_top+13*_i*_z), _line=_s.paragraph[_i];
        GUI.DrawText(_left,_y,_line,4,c_white,1,_s.typeSize);
    }
}

function TrailCompanion_Number(_number) {
    return string_format(_number,0,frac(_number)==0?0:1);
}

function TrailCompanion_StudyFrame() {
    var _z=min(GUI_SCALE,display_get_gui_height()/224,display_get_gui_width()/640);
    var _x=round(display_get_gui_width()/2-118*_z), _y=round(display_get_gui_height()/2-101*_z);
    return {x:_x,y:_y,z:_z,back:[_x+173*_z,_y+176*_z,72*_z,17*_z]};
}

// Closing the book consumes the whole gesture, including the release.
// The native dialogue becomes visible on the first following clean frame.
function TrailCompanion_StudyInput(_s,_d) {
    var _f=TrailCompanion_StudyFrame();
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    var _press=variable_global_get("__K_MENU_LEFT_CLICK_PRESSED"), _held=variable_global_get("__K_MENU_LEFT_CLICK");
    var _up=variable_global_get("__K_MENU_LEFT_CLICK_RELEASED"), _cancel=variable_global_get("__K_CANCEL_PRESSED");
    _s.hover=TrailCompanion_Hit(_mx,_my,_f.back) ? 2 : -1;
    if (TrailCompanion_Hit(_mx,_my,[_f.x+13*_f.z,_f.y+113*_f.z,232*_f.z,57*_f.z])) _s.hover=1;
    if (_s.returningToTalk && !_press && !_up && !_held && !_cancel) {
        _s.bookOpen=false;
        _s.returningToTalk=false;
        _s.hover=-1;
        _s.pressed=-1;
        _d.visible=true;
        return;
    }
    if (_press) _s.pressed=_s.hover;
    if (_cancel || (_up && _s.pressed==2 && _s.hover==2)) _s.returningToTalk=true;
    if (_up) _s.pressed=-1;
    TrailCompanion_ClearActions(["__K_MENU_LEFT_CLICK_PRESSED","__K_MENU_LEFT_CLICK","__K_MENU_LEFT_CLICK_RELEASED",
        "__K_CANCEL_PRESSED","__K_INVENTORY_PICKUP_ITEM_PRESSED","__K_INVENTORY_PICKUP_ITEM_RELEASED"]);
}

// These are the two healing skills. Mastery improves Enkephalin in place.
function TrailCompanion_StudyRow(_s,_f,_advanced) {
    var _z=_f.z, _x=_f.x+13*_z, _y=_f.y+(_advanced?113:52)*_z;
    var _w=_s.words, _current=(_advanced==(_s.level>0));
    var _skill=_s.treatments[_advanced ? 1+_s.mastery : 0];
    var _name=_advanced ? _w.enkephalin : _w.basic;
    var _state=_current ? _w.current : (_advanced?_w.unlocks+"60%":_w.before60);
    draw_sprite_stretched(_s.card,0,_x,_y,232*_z,57*_z);
    if (_current || (_advanced && _s.hover==1)) {
        TrailCompanion_UIFill([_x+2*_z,_y+2*_z,228*_z,53*_z],
            _current?make_color_rgb(34,69,74):make_color_rgb(65,44,65));
    }
    var _icon=_advanced?_s.tunes:_s.art.cross, _title=_current ? _s.mint : c_white;
    draw_sprite_ext(_icon,0,round(_x+13*_z),round(_y+12*_z),_z,_z,0,c_white,1);
    GUI.DrawText(_x+24*_z,_y+12*_z,_name,4,_title,1,1.16*_z);
    GUI.DrawText(_x+122*_z,_y+12*_z,_state,6,_current?_s.mint:_s.gold,1,.91*_z);
    var _left=_current ? TrailCompanion_SecondsLeft(_s) : 0;
    var _cd=(_left>0?_w.remaining+string(_left):_w.cooldown+string(_skill.cooldown))+_w.seconds;
    GUI.DrawText(_x+181*_z,_y+12*_z,_cd,6,_left>0?_s.gold:_s.ice,1,.91*_z);
    var _hp=_w.health+" +"+TrailCompanion_Number(_skill.health*100)+"%";
    var _mp=_w.mana+" 5% x"+string(_skill.notes div _skill.manaEvery);
    var _tempo=string(_skill.notes)+_w.notes+string_format(_skill.beat/60,0,_advanced?1:2)+_w.seconds;
    var _reach=_w.range+TrailCompanion_Number(_skill.range/16)+_w.tiles;
    GUI.DrawText(_x+10*_z,_y+29*_z,_hp,4,_s.ice,1,_z);
    GUI.DrawText(_x+111*_z,_y+29*_z,_mp,4,_s.ice,1,_z);
    GUI.DrawText(_x+10*_z,_y+44*_z,_tempo,4,_s.ice,1,.94*_z);
    GUI.DrawText(_x+111*_z,_y+44*_z,_reach,4,_s.ice,1,.94*_z);
    if (_advanced) {
        var _scale=_z/1.5, _filter=gpu_get_texfilter();
        gpu_set_texfilter(_scale!=1);
        draw_sprite_ext(_s.art.mastery,_s.mastery,round(_x+206*_z),round(_y+28*_z),_scale,_scale,0,c_white,1);
        gpu_set_texfilter(_filter);
    }
}

function TrailCompanion_DrawStudy(_s) {
    var _f=TrailCompanion_StudyFrame(), _z=_f.z, _x=_f.x, _y=_f.y, _w=_s.words;
    draw_sprite_stretched(_s.titleBar,0,_x+8*_z,_y+7*_z,242*_z,43*_z);
    draw_sprite_stretched(_s.frame,0,_x,_y+40*_z,258*_z,162*_z);
    draw_sprite_stretched(_s.art.portrait,0,_x+8*_z,_y,43*_z,43*_z);
    TrailCompanion_Portrait(_s,_x+9*_z,_y+_z,_z,41);
    GUI.DrawText(_x+58*_z,_y+18*_z,_s.actor.name+"   /   "+_w.skills,4,_s.gold,1,1.1*_z);
    var _amity=_w.unlocks+string(_s.amity(_s.index))+"%";
    GUI.DrawText(_x+241*_z,_y+18*_z,_amity,6,_s.mint,1,.9*_z);
    GUI.DrawText(_x+58*_z,_y+32*_z,_w.trigger,4,c_white,1,.94*_z);
    TrailCompanion_StudyRow(_s,_f,false);
    TrailCompanion_StudyRow(_s,_f,true);
    var _btn=_f.back;
    draw_sprite_stretched(_s.button,_s.hover==2?1:0,_btn[0],_btn[1],_btn[2],_btn[3]);
    GUI.DrawText(_btn[0]+_btn[2]/2,_btn[1]+_btn[3]/2,_w.back,5,c_white,1,_z);
    if (_s.hover==1 && _s.mastery<3) {
        TrailCompanion_MaterialList(_s,_s.gifts[_s.mastery],_x+260*_z,_y+90*_z,174*_z,_z);
    }
}
