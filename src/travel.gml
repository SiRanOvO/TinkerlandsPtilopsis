function TrailCompanion_Blocked(_x,_y) {
    var _map=variable_global_get("WORLD_GRID_SOLID")[WORLD.currentRegion];
    return ds_grid_get(_map,floor(_x/16),floor(_y/16))!=0;
}

// The native world_line_solid also tests cells on the sides of a diagonal.
// Keep the companion's six-pixel ray and report the actual blocking cell.
function TrailCompanion_Trace(_grid,_x,_y,_tx,_ty) {
    var _steps=ceil(point_distance(_x,_y,_tx,_ty)/6);
    for (var _i=1;_i<=_steps;_i++) {
        var _t=_i/_steps;
        var _cx=floor(lerp(_x,_tx,_t)/16), _cy=floor(lerp(_y,_ty,_t)/16);
        if (ds_grid_get(_grid,_cx,_cy)) return [_cx,_cy,_x,_y,_tx,_ty];
    }
    return undefined;
}

function TrailCompanion_Clear(_x,_y,_tx,_ty) {
    var _grid=variable_global_get("WORLD_GRID_SOLID")[WORLD.currentRegion];
    // One native call clears the usual unobstructed stretch of ground.
    if (!ds_grid_get_max(_grid,floor(min(_x,_tx)/16),floor(min(_y,_ty)/16),
        floor(max(_x,_tx)/16),floor(max(_y,_ty)/16))) return true;
    return is_undefined(TrailCompanion_Trace(_grid,_x,_y,_tx,_ty));
}

function TrailCompanion_Landing(_p) {
    var _map=WORLD.regions[_p.netRegion];
    var _i=floor(_p.x/16), _j=floor(_p.y/16);
    var _offsets=[[-2,1],[2,1],[-2,0],[2,0],[0,2],[0,-2],[-1,0],[1,0],[0,1],[0,-1]];
    for (var _k=0;_k<array_length(_offsets);_k++) {
        var _cx=_i+_offsets[_k][0], _cy=_j+_offsets[_k][1];
        if (_cx<0 || _cy<0 || _cx>=_map.width || _cy>=_map.height) continue;
        var _x=_cx*16+8, _y=_cy*16+8;
        if (TrailCompanion_Clear(_p.x,_p.y,_x,_y)) return [_x,_y];
    }
    return [_p.x,_p.y];
}

function TrailCompanion_Follow(_s,_n,_p,_dt) {
    var _d=point_distance(_n.x,_n.y,_p.x,_p.y);
    if (_d>260 || _s.stuck>75) {
        if (TrailCompanion_Blocked(_p.x,_p.y)) return;
        var _pos=TrailCompanion_Landing(_p);
        _s.stop();
        // Steam public's Entity wrapper takes the instance before the coordinates.
        Entity.SetPosition(_n,_pos[0],_pos[1]);
        _s.trail=[];
        _s.stuck=0;
        return;
    }
    _s.standBy=0;
    // Trace the player's turns. A free line of sight lets her skip old waypoints.
    var _path=_s.trail, _count=array_length(_path);
    if (!_count || point_distance(_path[_count-1][0],_path[_count-1][1],_p.x,_p.y)>=8) {
        array_push(_path,[_p.x,_p.y]);
        if (array_length(_path)>40) array_delete(_path,0,1);
    }
    // Leave room for the 26-pixel zither and the last few steps of native deceleration.
    if ((_d<=37 || (!_n.gotoMoving && _d<47)) && TrailCompanion_Clear(_n.x,_n.y,_p.x,_p.y)) {
        if (_n.gotoMoving) _s.stop();
        _s.standBy=6;
        _s.stuck=0;
        _s.trail=_path;
        return;
    }
    if (point_distance(_n.x,_n.y,_s.lastX,_s.lastY)>4) {
        _s.lastX=_n.x;
        _s.lastY=_n.y;
        _s.stuck=0;
    } else _s.stuck+=_dt;
    if (_n.gotoMoving && point_distance(_n.x,_n.y,_n.gotoX,_n.gotoY)>9 &&
        point_distance(_n.gotoX,_n.gotoY,_p.x,_p.y)<14) {
        _s.trail=_path;
        return;
    }
    var _target=_path[0];
    for (var _i=array_length(_path)-1;_i>=0;_i--) {
        var _v=_path[_i];
        if (!TrailCompanion_Clear(_n.x,_n.y,_v[0],_v[1])) continue;
        _target=_v;
        if (_i>0) array_delete(_path,0,_i);
        break;
    }
    _s.trail=_path;
    if (!_n.gotoMoving || _n.gotoX!=_target[0] || _n.gotoY!=_target[1]) {
        _s.walk(_target[0],_target[1]);
        _n.gotoMargin=3;
        _n.gotoMaxSpeedMultiplier=2.2;
        _n.gotoAccelerationMultiplier=1.5;
    }
}
