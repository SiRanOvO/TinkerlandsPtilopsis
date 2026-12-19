// Timing is opt-in. Record bounded aggregates, never one struct per frame.
function TrailCompanion_Profile(_enable) {
    variable_global_set("__TrailCompanion_Timing", _enable ? {} : undefined);
}

function TrailCompanion_BeginSample() {
    return is_struct(variable_global_get("__TrailCompanion_Timing")) ? get_timer() : -1;
}

function TrailCompanion_EndSample(_label, _start) {
    if (_start < 0) return;
    var _elapsed = get_timer() - _start, _stats = variable_global_get("__TrailCompanion_Timing");
    var _row = variable_struct_get(_stats, _label);
    if (is_undefined(_row)) {
        _row = {calls:0, total_us:0, max_us:0};
        variable_struct_set(_stats, _label, _row);
    }
    _row.calls++; _row.total_us += _elapsed; _row.max_us = max(_row.max_us, _elapsed);
}

function TrailCompanion_Report() {
    var _data = {client:"TrailCompanion", samples:variable_global_get("__TrailCompanion_Timing")};
    show_debug_message("SIRAN_PROFILE " + json_stringify(_data));
    return _data;
}

// Replace by subscriber ID. Dispatch works from a snapshot so a handler can unsubscribe.
function TrailCompanion_Listen(_event, _id, _callback) {
    var _listeners = TrailCompanion_Hub().listeners, _key = "TrailCompanion/" + _id;
    var _old = variable_struct_get(_listeners, _event) ?? [], _next = [];
    for (var _i = 0; _i < array_length(_old); _i++) {
        if (_old[_i].key != _key) array_push(_next, _old[_i]);
    }
    if (!is_undefined(_callback)) array_push(_next, {key:_key, handler:_callback});
    if (array_length(_next) == 0) variable_struct_remove(_listeners, _event);
    else variable_struct_set(_listeners, _event, _next);
}

function TrailCompanion_Emit(_event, _data) {
    var _list = variable_struct_get(TrailCompanion_Hub().listeners, _event);
    if (is_undefined(_list)) return 0;
    for (var _i = 0; _i < array_length(_list); _i++) {
        var _callback = _list[_i].handler;
        _callback(_data);
    }
    return array_length(_list);
}

// Register the native callbacks once, even when several independent ZIPs are present.
TrailCompanion_Profile(false);
var _slHub = TrailCompanion_Hub();
if (_slHub.bridge == "") {
    _slHub.bridge = "TrailCompanion";
    OnModDrawGUIEnd(function() { TrailCompanion_KeyNotice(TrailCompanion_Hub()); });
    OnItemCreate(function(_drop) {
        if (variable_struct_exists(TrailCompanion_Hub().listeners, "drop.create")) TrailCompanion_Emit("drop.create", _drop);
    });
    OnInteractableHarvest(function(_inst, _type, _x, _y) {
        if (variable_struct_exists(TrailCompanion_Hub().listeners, "harvest.hit"))
            TrailCompanion_Emit("harvest.hit", {object:_inst, kind:_type, px:_x, py:_y});
    });
    OnInteractableDestroy(function(_type, _i, _j) {
        if (variable_struct_exists(TrailCompanion_Hub().listeners, "object.destroy"))
            TrailCompanion_Emit("object.destroy", {kind:_type, i:_i, j:_j});
    });
    OnMobDeath(function(_mob) { TrailCompanion_Emit("mob.death", _mob); });
    OnPlayerDeath(function() { TrailCompanion_Emit("player.death", MY_PLAYER); });
}
