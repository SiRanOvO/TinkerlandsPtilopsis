// Installation is staged before writing any existing item, group or recipe row.
function TrailCompanion_IndexRows(_db) {
    var _index = {};
    for (var _i=1; _i<array_length(_db); _i++) {
        var _row = _db[_i];
        if (is_array(_row) && is_string(_row[1])) variable_struct_set(_index,_row[1],_i);
    }
    return _index;
}

function TrailCompanion_RegisterContent(_c) {
    var _items = variable_global_get("__DB_ITEM"), _objects = variable_global_get("__DB_INTERACTABLE");
    var _tables = variable_global_get("__DB_CRAFT_TABLE"), _recipes = variable_global_get("__DB_RECIPE");
    var _index = TrailCompanion_IndexRows(_items), _entities = TrailCompanion_IndexRows(_objects), _keys = TrailCompanion_IndexRows(_recipes);
    var _db = asset_get_index("db_item"), _data = _c.data;
    var _fields = variable_global_get("__STR_E_INTERACTABLE_DATA"), _types = variable_global_get("__STR_E_RECIPE_DATA");
    if (_types.product!=2 || _types.craft_table!=3 || _types.recipe!=4 || _types.product_quantity!=5) return "recipe schema";
    for (var _i=0; _i<array_length(_data[0]); _i++) {
        var _def = _data[0][_i], _key = _def[0], _id = variable_struct_get(_index,_key);
        if (is_undefined(_id) || !sprite_exists(_items[_id][5])) return "item or icon: "+_key;
        var _build = undefined;
        if (_def[2] != "") {
            var _base = variable_struct_get(_entities,_def[2]), _sprite = asset_get_index(_def[3]);
            if (is_undefined(_base) || !sprite_exists(_sprite) || variable_struct_exists(_entities,_key)) return "building: "+_key;
            var _template = _objects[_base], _row = array_create(array_length(_template));
            array_copy(_row,0,_template,0,array_length(_template));
            _build = array_length(_objects);
            _row[0] = _build; _row[1] = _key; _row[3] = _sprite;
            _row[_fields.item] = _id;
            _row[E_INTERACTABLE_DATA.loot] = [[_key,1,1,1,_db]];
            array_push(_objects,_row);
        }
        array_push(_c.items,{id:_id, key:_key, names:_def[1], entity:_build});
    }
    var _links = [];
    for (var _i=0; _i<array_length(_data[1]); _i++) {
        var _r = _data[1][_i], _out = variable_struct_get(_index,_r[1]);
        var _station = variable_struct_get(_entities,_r[3]);
        if (is_undefined(_out) || _r[2]>_items[_out][6] || variable_struct_exists(_keys,_r[0])) return "recipe: "+_r[0];
        if (is_undefined(_station) || _objects[_station][10]!=asset_get_index("objInteractableCraftingTable")) return "station: "+_r[3];
        var _group = _objects[_station][_fields.crafting_table];
        if (!is_real(_group) || _group<=0 || _group>=array_length(_tables) || !is_array(_tables[_group][2])) return "group: "+_r[3];
        var _needs = [], _groupsForIndex = [], _hasLocal = false;
        for (var _j=0; _j<array_length(_r[4]); _j++) {
            var _cost = _r[4][_j], _idx = variable_struct_get(_index,_cost[0]);
            if (is_undefined(_idx)) return "ingredient: "+_cost[0];
            var _native = string_pos("TrailCompanion@",_cost[0])==1 ? _cost[0] : _idx;
            array_push(_needs,[_native,_cost[1],_db]);
            if (is_string(_native)) _hasLocal = true;
            array_push(_groupsForIndex,{ids:[_idx],amount:_cost[1]});
        }
        var _rid = array_length(_recipes);
        array_push(_recipes,[_rid,_r[0],_out,_station,_needs,_r[2],true,undefined,0,0]);
        array_push(_links,[_group,_rid]);
        variable_struct_set(_c.recipes,_r[0],_rid);
        if (_hasLocal) array_push(_c.indexLinks,{id:_rid,item:_out,groups:_groupsForIndex});
    }
    for (var _i=0; _i<array_length(_links); _i++) {
        var _link = _links[_i], _groups = _tables[_link[0]][2];
        array_push(_groups,[_link[1]]); _tables[_link[0]][2] = _groups;
    }
    variable_global_set("__DB_INTERACTABLE",_objects);
    variable_global_set("__DB_RECIPE",_recipes);
    variable_global_set("__DB_CRAFT_TABLE",_tables);
    if (array_length(_c.indexLinks)>0 && variable_global_exists("__JEI_API")) {
        var _api = variable_global_get("__JEI_API");
        if (_api.version==1) {
            var _register = _api.registerRecipeProvider;
            _register("TrailCompanion:local_materials",TrailCompanion_CompleteIndex);
        }
    }
    return "ok";
}

// Native crafting uses a mod key for an ingredient. JEI v1 indexes numeric rows.
// Complete only our own native records in the catalog currently being constructed.
function TrailCompanion_CompleteIndex(_work) {
    var _links = variable_global_get("__TrailCompanion_Content").indexLinks;
    for (var _i=0; _i<array_length(_links); _i++) {
        var _link = _links[_i], _made = variable_struct_get(_work.byItem,string(_link.item));
        if (!is_array(_made)) continue;
        for (var _j=0; _j<array_length(_made); _j++) {
            var _r = _made[_j];
            if (variable_struct_get(_r,"nativeRecipeIndex")!=_link.id || array_length(_r.groups)==array_length(_link.groups)) continue;
            _r.groups = _link.groups;
            for (var _k=0; _k<array_length(_r.groups); _k++) {
                var _key = string(_r.groups[_k].ids[0]);
                var _uses = variable_struct_get(_work.byUses,_key) ?? [];
                if (array_get_index(_uses,_r)>=0) continue;
                array_push(_uses,_r);
                variable_struct_set(_work.byUses,_key,_uses);
            }
        }
    }
}

function TrailCompanion_ContentLanguage(_c) {
    var _items = variable_global_get("__DB_ITEM"), _zh = TrailCompanion_Chinese();
    var _dictionary = variable_global_get("__DICTIONARY_DB_ITEM__"), _glyphs = "";
    for (var _i=0; _i<array_length(_c.items); _i++) {
        var _entry = _c.items[_i], _item = _items[_entry.id];
        if (_item[1] != _entry.key) return "item order changed: "+_entry.key;
        _item[2] = _entry.names[_zh ? 1 : 0];
        if (!is_undefined(_entry.entity)) _item[E_ITEM_DATA.build_block] = _entry.entity;
        _items[_entry.id] = _item;
        if (!ds_map_exists(_dictionary,_entry.key)) ds_map_add(_dictionary,_entry.key,_entry.id);
        if (_zh) _glyphs += _item[2];
    }
    variable_global_set("__DB_ITEM",_items);
    if (_glyphs != "") {
        var _ensure = method(undefined, asset_get_index("font_ttf_ensure"));
        _ensure(_glyphs,variable_global_get("__FONTS").normalString);
    }
    _c.locale = variable_global_get("__LANG_ENUM");
    return "ok";
}

OnModLoad(function() {
    variable_global_set("__TrailCompanion_Content",{data:json_parse(@CONTENT@),status:"new",items:[],recipes:{},indexLinks:[],locale:-1});
});
OnModUpdate(function() {
    var _c = variable_global_get("__TrailCompanion_Content");
    if (_c.status=="new") {
        _c.status = TrailCompanion_RegisterContent(_c);
        if (_c.status!="ok") show_debug_message("SIRAN_CONTENT_FAIL TrailCompanion " + _c.status);
    }
    if (_c.status=="ok" && _c.locale!=variable_global_get("__LANG_ENUM")) {
        _c.status = TrailCompanion_ContentLanguage(_c);
        if (_c.status!="ok") show_debug_message("SIRAN_CONTENT_FAIL TrailCompanion " + _c.status);
    }
});
