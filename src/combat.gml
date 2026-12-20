function TrailCompanion_Assist(_s,_n,_p) {
    _s.attack=8;
    var _target=noone, _nearest=156, _count=instance_number(objMob);
    var _cover=_s.cover;
    if (array_length(_cover)!=_count) array_resize(_cover,_count);
    var _grid=variable_global_get("WORLD_GRID_SOLID")[_p.netRegion];
    for (var _i=0;_i<_count;_i++) {
        var _m=instance_find(objMob,_i);
        if (_m.netRegion!=_p.netRegion || _m.team!=E_TEAMS.enemy || _m.isCritter ||
            _m.isDead || _m.hp<=0 || !_m.canBeDamaged) continue;
        var _d=point_distance(_m.x,_m.y,_p.x,_p.y);
        if (_d>=_nearest || point_distance(_n.x,_n.y,_m.x,_m.y)>192) continue;
        // Only reuse a blocked ray if both endpoints are identical AND the
        // same cell is still solid. Removing a wall works on the next scan.
        var _cell=_cover[_i];
        if (is_array(_cell) && _cell[2]==_n.x && _cell[3]==_n.y &&
            _cell[4]==_m.x && _cell[5]==_m.y && ds_grid_get(_grid,_cell[0],_cell[1])) continue;
        _cell=TrailCompanion_Trace(_grid,_n.x,_n.y,_m.x,_m.y);
        _cover[_i]=_cell;
        if (!is_undefined(_cell)) continue;
        _nearest=_d;
        _target=_m;
    }
    _s.cover=_cover;
    if (!instance_exists(_target)) return;
    var _dir=point_direction(_n.x,_n.y-6,_target.x,_target.y-4);
    _n.aimDirection=_dir;
    _s.playTime=68;
    _s.pluck=18;
    _s.facing=_target.x<_n.x ? -1 : 1;
    // Scale with the player even when they switch to a tool or the token.
    // Keep native magic bonuses, critical hits, defence and kill credit.
    var _damage=round((10+.14*_p.hpMax)*(1+.10*_s.level));
    Combat.CreateAmmo(_n.x,_n.y-6,E_AMMOS.magic_fairy_straight,_dir,2,E_TEAMS.friendly,
        _p,_damage,E_DAMAGE_TYPE.magic,false,false);
    _s.attack=60;
    TrailCompanion_BattleLine(_s,_target.x-_p.x);
}
