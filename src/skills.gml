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

function TrailCompanion_RecoveryText(_s,_skill) {
    var _hp=TrailCompanion_Number(_skill.health*100);
    var _mp=TrailCompanion_Number(_s.manaRate*100*(_skill.notes div _skill.manaEvery));
    var _line=string_replace(_s.words.recovery,"{hp}",_hp);
    return string_replace(_line,"{mp}",_mp);
}

function TrailCompanion_StudyFrame(_s) {
    if (!is_undefined(_s.study)) return _s.study;
    var _z=min(_s.dialogueScale,_s.centerY/112,_s.centerX/320);
    var _x=round(_s.centerX-118*_z), _y=round(_s.centerY-88*_z);
    var _rows=[], _w=_s.words;
    for (var _i=0;_i<2;_i++) {
        var _skill=_s.treatments[_i==0?0:1+_s.mastery];
        var _text=TrailCompanion_RecoveryText(_s,_skill);
        var _size=TrailCompanion_FitLine(_s,_text,_z,174*_z);
        var _status=_i==1 && _s.level==0 ? _w.unlockAt : _w.cooldown+string(_skill.cooldown)+_w.seconds;
        array_push(_rows,{text:_text,size:_size,status:_status});
    }
    _s.study={x:_x,y:_y,z:_z,back:[_x+173*_z,_y+149*_z,72*_z,17*_z],
        preview:[_x+13*_z,_y+100*_z,232*_z,45*_z],rows:_rows,
        keys:["__K_MENU_LEFT_CLICK_PRESSED","__K_MENU_LEFT_CLICK","__K_MENU_LEFT_CLICK_RELEASED",
            "__K_CANCEL_PRESSED","__K_INVENTORY_PICKUP_ITEM_PRESSED","__K_INVENTORY_PICKUP_ITEM_RELEASED"]};
    return _s.study;
}

// Closing the book consumes the whole gesture, including the release.
// The native dialogue becomes visible on the first following clean frame.
function TrailCompanion_StudyInput(_s,_d) {
    var _f=TrailCompanion_StudyFrame(_s);
    var _mx=variable_global_get("__MOUSE_WINDOW_X__"), _my=variable_global_get("__MOUSE_WINDOW_Y__");
    var _press=variable_global_get("__K_MENU_LEFT_CLICK_PRESSED"), _held=variable_global_get("__K_MENU_LEFT_CLICK");
    var _up=variable_global_get("__K_MENU_LEFT_CLICK_RELEASED"), _cancel=variable_global_get("__K_CANCEL_PRESSED");
    _s.hover=TrailCompanion_Hit(_mx,_my,_f.back) ? 2 : -1;
    if (TrailCompanion_Hit(_mx,_my,_f.preview)) _s.hover=1;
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
    if (_press || _held || _up || _cancel || variable_global_get("__K_INVENTORY_PICKUP_ITEM_PRESSED")
        || variable_global_get("__K_INVENTORY_PICKUP_ITEM_RELEASED")) TrailCompanion_ClearActions(_f.keys);
}

// These are the two healing skills. Mastery improves Enkephalin in place.
function TrailCompanion_StudyRow(_s,_f,_advanced) {
    var _z=_f.z, _x=_f.x+13*_z, _y=_f.y+(_advanced ? 100 : 51)*_z;
    var _w=_s.words, _current=(_advanced==(_s.level>0));
    var _row=_f.rows[_advanced?1:0];
    var _name=_advanced ? _w.enkephalin : _w.basic;
    draw_sprite_stretched(_s.card,0,_x,_y,232*_z,45*_z);
    var _hot=_advanced && _s.hover==1 && _s.mastery<3;
    if (_hot) TrailCompanion_UIFill([_x+2*_z,_y+2*_z,228*_z,41*_z],make_color_rgb(65,44,65));
    var _ix=round(_x+15*_z),_iy=round(_y+13*_z);
    // Both PNGs have a four-pixel outer frame and a blended edge. Sample
    // the inner square only, retaining the native button size and centre.
    var _side=round(18*_z), _iconSize=_side/118, _wasFiltered=gpu_get_texfilter();
    var _leftX=round(_ix-_side/2), _topY=round(_iy-_side/2);
    gpu_set_texfilter(true);
    draw_sprite_part_ext(_s.art.skillIcons,_advanced?1:0,5,5,118,118,_leftX,_topY,_iconSize,_iconSize,c_white,1);
    gpu_set_texfilter(_wasFiltered);
    GUI.DrawText(_x+29*_z,_iy,_name,4,_current?_s.gold:c_white,1,1.08*_z);
    if (_current) draw_sprite_ext(_s.check,0,_x+87*_z,_iy,_z,_z,0,c_white,1);
    var _left=_current ? TrailCompanion_SecondsLeft(_s) : 0;
    var _status=_left>0 ? _w.remaining+string(_left)+_w.seconds : _row.status;
    GUI.DrawText(_x+181*_z,_iy,_status,6,_s.ice,1,.94*_z);
    GUI.DrawText(_x+10*_z,_y+31*_z,_row.text,4,_s.ice,1,_row.size);
    if (_advanced) {
        var _scale=_z/1.5, _filter=gpu_get_texfilter();
        gpu_set_texfilter(_scale!=1);
        var _cx=round(_x+206*_z),_cy=round(_y+22*_z);
        draw_sprite_ext(_s.art.mastery,_s.mastery,_cx,_cy,_scale,_scale,0,c_white,1);
        gpu_set_texfilter(_filter);
    }
}

function TrailCompanion_DrawStudy(_s) {
    var _f=TrailCompanion_StudyFrame(_s), _z=_f.z, _x=_f.x, _y=_f.y, _w=_s.words;
    draw_sprite_stretched(_s.titleBar,0,_x+8*_z,_y+7*_z,242*_z,43*_z);
    draw_sprite_stretched(_s.frame,0,_x,_y+40*_z,258*_z,136*_z);
    draw_sprite_stretched(_s.art.portrait,0,_x+8*_z,_y,43*_z,43*_z);
    TrailCompanion_Portrait(_s,_x+9*_z,_y+_z,_z,41);
    GUI.DrawText(_x+58*_z,_y+18*_z,_s.actor.name,4,_s.gold,1,1.1*_z);
    var _amity=_w.unlocks+string(_s.amity(_s.index))+"%";
    GUI.DrawText(_x+241*_z,_y+18*_z,_amity,6,_s.mint,1,.9*_z);
    GUI.DrawText(_x+58*_z,_y+32*_z,_w.trigger,4,c_white,1,.94*_z);
    TrailCompanion_StudyRow(_s,_f,false);
    TrailCompanion_StudyRow(_s,_f,true);
    var _btn=_f.back;
    draw_sprite_stretched(_s.button,_s.hover==2?1:0,_btn[0],_btn[1],_btn[2],_btn[3]);
    GUI.DrawText(_btn[0]+_btn[2]/2,_btn[1]+_btn[3]/2,_w.back,5,c_white,1,_z);
    if (_s.hover==1 && _s.mastery<3) {
        TrailCompanion_MaterialList(_s,_s.gifts[_s.mastery],_x+260*_z,_y+79*_z,174*_z,_z);
    }
}
