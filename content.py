"""Compile project-owned item JSON and recipe declarations for the native loader."""
import json
import re


def identifier(value):
    if not isinstance(value, str) or not re.fullmatch('[A-Za-z_][A-Za-z0-9_]*', value):
        raise ValueError(f'Invalid content identifier {value!r}')
    return value


def positive(value):
    if type(value) is not int or value <= 0:
        raise ValueError(f'Expected positive integer, got {value!r}')
    return value


def unique(pairs):
    result = {}
    for name, value in pairs:
        if name in result:
            raise ValueError('Duplicate content key: ' + name)
        result[name] = value
    return result


def compile_content(root, prefix, script_id):
    path = root / 'src/content.json'
    if not path.exists():
        return {}, ''
    data = json.loads(path.read_text(encoding='utf-8'), object_pairs_hook=unique)
    if not isinstance(data, dict) or set(data) - {'items', 'recipes'}:
        raise ValueError('Expected items and recipes in content.json')
    entries, declarations, recipes = {}, [], []
    used = {script_id}
    items = data.get('items', {})

    def key(name):
        return prefix + '@' + identifier(name)

    def resolve(name):
        if name.startswith('@'):
            if name[1:] not in items:
                raise ValueError('Unknown local item ' + name)
            return key(name[1:])
        return identifier(name)

    for suffix, item in items.items():
        if set(item) - {'id','name','icon','stack','building'}:
            raise ValueError(f'Unknown item field in {suffix}')
        ident, names, icon = positive(item['id']), item['name'], identifier(item['icon'])
        if ident in used:
            raise ValueError(f'Duplicate content ID {ident}')
        used.add(ident)
        if not isinstance(names,list) or len(names)!=2 or not all(isinstance(s,str) and s.strip() for s in names):
            raise ValueError('Expected English and Simplified Chinese names for ' + suffix)
        name = key(suffix)
        building = item.get('building')
        row = dict(id=ident,key=name,name=names[0],width=1,height=1,icon=icon,show=1,buy=0,sell=0,
                   quantity_max=positive(item.get('stack',1 if building else 999)),type='Etc')
        style, sprite = '', ''
        if building is not None:
            if set(building) != {'style','sprite'} or building['style'] not in ('stool','working_table'):
                raise ValueError(f'{suffix} needs a stool or working_table style and sprite')
            style, sprite = building['style'], identifier(building['sprite'])
            row.update(type='Building' if style=='stool' else 'Crafting Table', auto_swing=1,action=7,
                       speed=100,damage=1,aim_range=4,actions_per_second=1,swing_arc=180)
        entries[f'items/{name}.json'] = json.dumps(row,ensure_ascii=False).encode('utf-8')
        declarations.append([name, names, style, sprite])

    for suffix, recipe in data.get('recipes',{}).items():
        if set(recipe) - {'station','output','amount','needs'}:
            raise ValueError('Unknown recipe field in ' + suffix)
        output = resolve(recipe['output'])
        amount = positive(recipe.get('amount',1))
        if amount != 1:
            raise ValueError('Only single-output recipes are verified with native craft_item: '+suffix)
        needs = recipe['needs']
        if not isinstance(needs,dict) or not 1 <= len(needs) <= 8:
            raise ValueError('Expected one to eight ingredients: '+suffix)
        costs = [[resolve(k),positive(n)] for k,n in needs.items()]
        recipes.append([key(suffix), output, amount, identifier(recipe.get('station','working_table')), costs])
    if not recipes and not declarations:
        return {}, ''
    literal = json.dumps(json.dumps([declarations,recipes],ensure_ascii=False),ensure_ascii=False)
    source = (root/'src/content.gml').read_text(encoding='utf-8').replace('@CONTENT@',literal)
    return entries, source
