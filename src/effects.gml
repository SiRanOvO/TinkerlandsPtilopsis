// One short, local performance for a deliberate use of the book.
// Reloads, changing islands and long-distance catch-up never replay it.
function TrailCompanion_PageTurn(_s,_enter) {
    var _n=_s.actor;
    if (!instance_exists(_n)) return;
    _s.ritual={enter:_enter,age:0,side:_s.facing,x:round(_n.x),y:round(_n.y),
        water:_n.onWater,region:_n.netRegion,island:WORLD.name};
}

function TrailCompanion_Ease(_t) {
    _t=clamp(_t,0,1);
    return _t*_t*(3-2*_t);
}

// The seal is baked at game resolution. Keep the three glints on the leading tips.
function TrailCompanion_Seal(_s,_x,_y,_t,_strength) {
    var _frame=round(50*_t);
    draw_sprite_part_ext(_s.art.seal,0,(_frame mod 9)*70,(_frame div 9)*26,70,26,
        _x-35,_y-13,1,1,c_white,_strength);
    var _r=8+21*TrailCompanion_Ease(_t*3.5)+5*_t;
    for (var _i=0;_i<3;_i++) {
        var _a=110*_t+120*_i;
        draw_sprite_ext(_s.art.star,0,round(_x+_r*dcos(_a)),round(_y+_r*.32*dsin(_a)),
            .85,.85,0,c_white,_strength);
    }
}

function TrailCompanion_Perform(_s,_r,_player) {
    var _t=clamp(_r.age/50,0,1), _u=_r.enter ? _t : 1-_t;
    var _x=_r.x, _y=_r.y, _art=_s.art;
    if (_r.enter && instance_exists(_s.actor)) {
        _x=round(_s.actor.x);
        _y=round(_s.actor.y);
    }
    var _light=min(1,1.4*dsin(180*_t));
    var _open=TrailCompanion_Ease((_u-.07)*4);
    var _show=TrailCompanion_Ease((_u-.27)*2.25);
    var _book=1-TrailCompanion_Ease((_u-.31)*4.3);
    var _travel=TrailCompanion_Ease(_u*3.5);
    var _bx=round(lerp(_player.x,_x,_travel));
    var _by=round(lerp(_player.y-17,_y-7,_travel)-13*dsin(180*_travel));
    draw_sprite_ext(_art.halo,0,_x,_y-6,2.35,1.0,0,_s.ink,.84*_light);
    draw_sprite_ext(_art.halo,0,_x,_y-18,.85,1.95,0,_s.azure,.96*_light);
    TrailCompanion_Seal(_s,_x,_y-1,_u,_light);
    var _unfurl=TrailCompanion_Ease((_u-.14)*1.5);
    for (var _side=-1;_side<=1;_side+=2) {
        var _mistX=_x+_side*(5+25*_unfurl);
        var _mistY=_y-6-7*_unfurl+2*_side;
        draw_sprite_ext(_art.wisp,0,round(_mistX),round(_mistY),_side,1,0,c_white,_light*.86);
        draw_sprite_ext(_art.halo,0,_x+_side*(6+8*_unfurl),_y-16,.18,1.55,0,_s.ice,_light*.84);
    }
    if (_show>0) {
        var _depth=_r.water ? 7 : 0;
        var _height=round((28-_depth)*_show);
        var _left=_x-11*_r.side;
        if (_height>0) {
            draw_sprite_part_ext(_art.idle,0,0,28-_depth-_height,19,_height,_left,_y+1-_height,
                _r.side,1,merge_color(_s.azure,c_white,_show),min(1,_show*2));
        }
        if (_show<1) {
            var _line=_y-_height;
            draw_sprite_ext(_art.halo,0,_x,_line,1.35,.28,0,_s.ice,.95);
            draw_sprite_ext(_art.star,0,_x+round((_show-.5)*14),_line,1,1,0,c_white,1);
        }
    }
    if (_book>0) {
        var _scale=.55+.65*_open;
        draw_sprite_ext(_art.halo,0,_bx,_by,1.2,1.2,0,_s.gold,_book*.92);
        draw_sprite_ext(_open>.4 ? _art.openBook : _art.manual,0,_bx,_by,
            _scale,_scale,0,c_white,_book);
    }
    // Feathers follow two opposing, elliptical paths around the actor.
    for (var _i=0;_i<8;_i++) {
        var _p=clamp((_u-.08-(_i mod 4)*.045)*1.36,0,1);
        var _a=(_i*137)+_p*145;
        var _radius=7+22*dsin(150*_p);
        var _fx=round(_x+_radius*dcos(_a));
        var _fy=round(_y-2-39*_p+_radius*.25*dsin(_a));
        var _fade=dsin(180*_p);
        var _size=.6+.55*_fade;
        if (_fade<.04) continue;
        if (_i mod 2==0) {
            draw_sprite_ext(_art.feather,0,_fx,_fy,_size,_size,_a*.45,c_white,_fade);
        } else {
            draw_sprite_ext(_art.halo,0,_fx,_fy,.55,.55,0,_s.gold,.74*_fade);
            draw_sprite_ext(_art.star,0,_fx,_fy,_size,_size,0,c_white,_fade);
        }
    }
}

function TrailCompanion_Harmony(_s,_n,_p) {
    var _t=1-_s.chime/_s.phrase.beat;
    var _x=_n.x+4*_s.facing, _y=_n.y-11;
    var _art=_s.art;
    for (var _i=0;_i<4;_i++) {
        var _f=clamp((_t-.06*_i)*1.8,0,1);
        var _xx=round(lerp(_x,_p.x,_f)), _yy=round(lerp(_y,_p.y-8,_f)-18*dsin(180*_f));
        draw_sprite_ext(_art.halo,0,_xx,_yy,.65,.65,0,_s.mint,.6*dsin(180*_f));
        var _scale=1-.16*_i;
        draw_sprite_ext(_i==0 ? _art.note : _art.star,0,_xx,_yy,_scale,_scale,0,c_white,dsin(180*_f));
    }
    var _glow=dsin(180*_t);
    draw_sprite_ext(_art.halo,0,_p.x,_p.y-9,1.6,1.25,0,_s.mint,.7*_glow);
    draw_sprite_ext(_art.cross,0,_p.x+13,_p.y-20-round(_t*12),1,1,0,c_white,_glow);
    for (var _i=-1;_i<=1;_i+=2) {
        draw_sprite_ext(_art.star,0,_p.x+_i*(9+6*_t),_p.y-5-20*_t,.7,.7,0,_s.mint,_glow);
    }
}

OnModDrawEnd(function() {
    var _s=global.TrailCompanion;
    if (is_undefined(_s.ritual) && _s.chime<=0 && _s.pluck<=0) return;
    var _p=MY_PLAYER;
    if (!instance_exists(_p) || _p!=_s.player || !MINIMAP.initialized || _p.netRegion!=WORLD.currentRegion) return;
    var _r=_s.ritual;
    if (!is_undefined(_r) && _r.region==_p.netRegion && _r.island==WORLD.name) {
        TrailCompanion_Perform(_s,_r,_p);
    }
    var _n=_s.actor;
    if (!instance_exists(_n) || _n.netRegion!=_p.netRegion) return;
    if (_s.chime>0) TrailCompanion_Harmony(_s,_n,_p);
    if (_s.pluck>0 && !_s.walking) {
        var _k=1-_s.pluck/18, _fx=_n.x+_s.facing*(4+_k*11), _fy=_n.y-10-_k*15;
        draw_sprite_ext(_s.art.halo,0,_n.x+_s.facing*3,_n.y-9,1.0,.32,0,_s.azure,.75*(1-_k));
        draw_sprite_ext(_s.art.note,0,round(_fx),round(_fy),.85,.85,0,c_white,1-_k);
    }
});
