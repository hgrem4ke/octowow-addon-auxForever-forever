select(2, ...) 'aux.core.octo'

-- OctoWoW edition. The OctoWoW client is the Forever client, but behind it stands a 1.12 server: the
-- modern auction house (C_AuctionHouse) is translated, page of 50 by page of 50, into the old one.
-- This file holds what is different there; the other files ask it. Where each fact comes from:
--   Seen  in this player's own saved data (29 December 2026)
--   Code  in the public source of the translation (octowow.st/git/praxis/WoW-Hybrid-gateway)
--
-- 1. A list holds at most 1000 auctions (Code). A Full scan took 61 seconds and brought 426 items;
--    Dream Dust, Truesilver Bar and other goods listed by the hundred were not in it (Seen).
-- 2. Trade goods are sold by whole stacks, cheapest first: a quantity that cuts a stack gets no
--    price (Code). Buying "1" of a stack of 20 cannot work.
-- 3. An item key has no ending (Code): "of the Owl" and "of the Bear" come in one answer.
-- 4. Auctions last 6, 24 or 72 hours (the README of OctoWoW's own 1.12 auction addons).
-- 5. Answers take seconds, not milliseconds (Seen: about 3 seconds per 50 auctions).

local aux = require 'aux'

M.LIST_CAP = 1000
M.PAGE = 50
M.DURATIONS = {6, 24, 72}

-- how long aux waits, in seconds
M.ANSWER_TIMEOUT = 75     -- one search (up to 20 pages behind it)
M.THROTTLE_TIMEOUT = 45   -- until the auction house takes the next request
M.CACHED_AFTER = 3        -- before results the client already held are taken for the answer
M.BUY_TIMEOUT = 20        -- a purchase, a bid, a price
M.POST_TIMEOUT = 20
M.CANCEL_TIMEOUT = 20

-- Custom items go up to about 93000; the client itself says which numbers exist.
M.MAX_ITEM_ID = 93000

-- saved data ---------------------------------------------------------------------------------------

-- The unmodified auxForever keeps everything under "US-Normal", because Blizzard's Forever has one
-- auction house per region. OctoWoW has several realms, each with its own: the realm's name is the
-- key here. What was saved under a Forever key moves to the realm of a character listed in it, once.
-- Its prices do not move: a Full scan recorded each item of the first 1000 auctions as if every
-- auction of it had been seen.
local FOREVER_KEY = '^%u%u%-%u%a+'

function M.adopt_forever_data(saved, realm, faction, name)
    if type(saved) ~= 'table' or type(saved.realm) ~= 'table' or realm == '' or strmatch(realm, FOREVER_KEY) then
        return false
    end
    local old
    for key, data in pairs(saved.realm) do
        if strmatch(key, FOREVER_KEY) and type(data) == 'table' and type(data.characters) == 'table' and data.characters[name] then
            old = key
            break
        end
    end
    if not old then
        return false
    end
    local function move(store, from, to)
        if type(store) == 'table' and type(store[from]) == 'table' then
            if store[to] == nil then
                store[to] = store[from]
            end
            store[from] = nil
            return store[to]
        end
    end
    move(saved.realm, old, realm)
    for _, side in ipairs{faction, 'Alliance', 'Horde', 'Neutral'} do
        local data = move(saved.faction, old .. '|' .. side, realm .. '|' .. side)
        if data then
            data.history, data.price_keys_since, data.history_trimmed = {}, nil, nil
        end
    end
    local characters = {}
    for key in pairs(type(saved.character) == 'table' and saved.character or empty) do
        if strsub(key, 1, #old + 1) == old .. '|' then
            tinsert(characters, key)
        end
    end
    for _, key in ipairs(characters) do
        move(saved.character, key, realm .. strsub(key, #old + 1))
    end
    if type(saved.account) == 'table' then
        saved.account.replicate_time = 0
    end
    return true
end

-- what aux found out about the server: {capped_at, raw, raw_at, next_group, log}
function M.state()
    local account = aux.account_data
    account.octo = account.octo or {}
    return account.octo
end

-- /aux octo log: what the auction house answered, kept in the saved variables so that a problem can
-- be looked into afterwards
M.LOG_SIZE = 200
function M.log(...)
    if not aux.account_data then return end
    local s = state()
    s.log = s.log or {}
    tinsert(s.log, date('%d/%m %H:%M:%S ') .. format(...))
    while #s.log > LOG_SIZE do
        tremove(s.log, 1)
    end
end

-- Full scan ----------------------------------------------------------------------------------------

-- a list cut off by the server ends on a whole page
function M.is_capped(count)
    return count >= PAGE and count % PAGE == 0
end

M.RECHECK = 7 * 24 * 60 * 60 -- a limit found is looked at again after a week

function M.known_capped()
    local at = state().capped_at
    return at ~= nil and time() - at < RECHECK
end

function M.set_capped(capped)
    state().capped_at = capped and time() or nil
end

-- Groups of materials and consumables, each read with one search of the item list by a part of the
-- name. Together they cover what is traded in stacks, and each stays below LIST_CAP. Names are
-- English, like the client's items.
M.GROUPS = {
    consumables = {
        'potion', 'elixir', 'flask', 'concoction', 'juju', 'scroll of', 'wizard oil', 'mana oil', 'shimmering oil', 'oil of',
        'sharpening stone', 'weightstone', 'grinding stone', 'gritted paper', 'poison', 'bandage', 'dynamite', 'grenade', 'bomb', 'sapper',
        'holy water', 'dreamtonic', 'lotus', 'dark rune', 'demonic rune', "tel'abim", 'mushroom', 'gumbo', 'squid', 'mightfish', 'stonescale',
        'catfish', 'chimaerok', 'stew', 'steak', 'ribs', 'berry', 'thistle tea', 'herbal tea', 'grog', 'rumsey', 'firewater', 'clam',
        "e'ko", 'pincer', 'gizzard', 'jowl', 'boar lung', 'basilisk brain', 'arrow', 'bullet', 'shells',
    },
    materials = {
        'cloth', 'silk', 'bolt of', 'copper', 'tin ore', 'tin bar', 'bronze', 'silver', 'iron', 'gold ore', 'gold bar', 'mithril', 'thorium',
        'arcanite', 'elementium', 'arcane crystal', 'rough stone', 'coarse stone', 'heavy stone', 'solid stone', 'dense stone',
        'light leather', 'medium leather', 'heavy leather', 'thick leather', 'rugged leather', 'core leather', 'devilsaur', 'chimera',
        'frostsaber', 'warbear', 'light hide', 'medium hide', 'heavy hide', 'thick hide', 'rugged hide', 'dragonscale', 'scorpid scale',
        'turtle scale', 'dust', 'essence', 'dream shard', 'glimmering shard', 'glowing shard', 'radiant shard', 'brilliant shard',
        'nexus crystal', 'peacebloom', 'silverleaf', 'earthroot', 'mageroyal', 'briarthorn', 'stranglekelp', 'bruiseweed', 'steelbloom',
        'grave moss', 'kingsblood', 'liferoot', 'fadeleaf', 'goldthorn', "khadgar's whisker", 'wintersbite', 'firebloom', "arthas' tears",
        'sungrass', 'blindweed', 'gromsblood', 'golden sansam', 'dreamfoil', 'silversage', 'plaguebloom', 'icecap', 'swiftthistle', 'wildvine',
        'elemental', 'globe of water', 'heart of', 'core of', 'breath of wind', 'ichor', 'fiery core', 'lava core', 'blood shard',
        'power crystal', 'draenethyst', 'malachite', 'tigerseye', 'shadowgem', 'moss agate', 'lesser moonstone', 'jade', 'citrine',
        'aquamarine', 'star ruby', 'diamond', 'sapphire', 'opal', 'emerald', 'pearl', 'gemstone', 'meat', 'raw ', 'giant egg', 'feather',
        'plume', 'venom', 'spider', 'fang', 'claw', 'buzzard wing', 'hakkari bijou', 'coin', 'scarab', 'idol', 'powder', 'bolts', 'gyro',
    },
}

function M.groups(kind)
    if kind and GROUPS[kind] then
        return GROUPS[kind]
    end
    local all = {}
    for _, list in ipairs{GROUPS.consumables, GROUPS.materials} do
        for _, name in ipairs(list) do
            tinsert(all, name)
        end
    end
    return all
end

-- the Sniper's searches for a scope the server cannot list in one answer; nil for the others
function M.sniper_groups(scope)
    if scope.kind == 'all' then
        return groups()
    elseif scope.kind == 'category' then
        local name = strlower(scope.name or '')
        if name == 'trade goods' then
            return groups('materials')
        elseif name == 'consumables' then
            return groups('consumables')
        end
    end
end

-- the raw channel ----------------------------------------------------------------------------------

-- The aux that OctoWoW shipped inside its client read the 1.12 auction list itself, through addon
-- messages the player sends to himself: "Q;page;name;..." asks for a page, and the answer is
-- "H;Q;rows;total", one "R;..." per auction and "E;Q". Every auction with its real stack, bid and
-- buyout. Not known whether today's client still answers: a Full scan asks once, and uses it only then.
M.RAW_PREFIX = 'OctoAux'

function M.raw_query(page)
    return format('Q;%d;;0;0;-1;-1;-1;-1;0', page)
end

-- one message, as kind and values: 'H' total | 'R' {id, entry, count, buyout, property} | 'E' | 'X'
function M.raw_parse(text)
    if type(text) ~= 'string' then return end
    local kind, rest = strmatch(text, '^(%u);?(.*)$')
    if kind == 'H' then
        local of, _, total = strmatch(rest, '^(%u);(%d+);(%d+)')
        return of == 'Q' and 'H' or nil, tonumber(total)
    elseif kind == 'E' then
        return strsub(rest, 1, 1) == 'Q' and 'E' or nil
    elseif kind == 'X' then
        return 'X'
    elseif kind == 'R' then
        local f = aux.split(rest, ';')
        local id, entry, count, buyout = tonumber(f[1]), tonumber(f[2]), tonumber(f[3]), tonumber(f[6])
        if id and entry and count and count > 0 and buyout then
            return 'R', {id = id, entry = entry, count = count, buyout = buyout, property = tonumber(f[12]) or 0}
        end
    end
end

function M.raw_worth_asking()
    local s = state()
    return s.raw ~= false or time() - (s.raw_at or 0) >= RECHECK
end

function M.set_raw(works)
    local s = state()
    s.raw, s.raw_at = works, time()
end

-- buying whole stacks ------------------------------------------------------------------------------

-- Quantities the server can sell, smallest first, for tiers (price, count) cheapest first. The end of
-- each row is one for sure when it is the last at its price, since everything up to there is taken;
-- inside a row the stacks are not known: full stacks are the best guess, with or without the smaller
-- stack that is left over (45 for sale of an item that stacks to 20: 5, 20, 25, 40, 45).
function M.whole_quantities(tiers, max_stack, refused)
    local seen, out = {}, {}
    local function add(n)
        if n > 0 and not seen[n] and not (refused and refused[n]) then
            seen[n] = true
            tinsert(out, n)
        end
    end
    local total, stack = 0, max(1, max_stack or 1)
    for i, tier in ipairs(tiers) do
        if i > 12 then break end
        local left_over = tier.count % stack
        for k = 0, 5 do
            for _, n in ipairs{k * stack, k * stack + left_over} do
                if n < tier.count then
                    add(total + n)
                end
            end
        end
        total = total + tier.count
        add(total)
    end
    sort(out)
    return out
end

-- whether n takes every unit up to some price: such a quantity never cuts a stack, so a refusal means
-- that the listings have changed
function M.is_whole_price(tiers, n)
    local total = 0
    for i, tier in ipairs(tiers) do
        total = total + tier.count
        local following = tiers[i + 1]
        if total == n and not (following and following.commodity_unit_price == tier.commodity_unit_price) then
            return true
        end
    end
    return false
end

-- the smallest of these quantities that is at least n, else the largest
function M.at_least(quantities, n)
    for _, q in ipairs(quantities) do
        if q >= n then
            return q
        end
    end
    return quantities[#quantities]
end

-- up to `limit` of them for the buy bar's buttons: the smallest, then steps that grow
function M.button_quantities(quantities, limit)
    if #quantities <= limit then
        return quantities
    end
    local out = {}
    for i = 1, limit do
        out[i] = quantities[1 + floor((i - 1) * (#quantities - 1) / (limit - 1) + .5)]
    end
    return out
end
