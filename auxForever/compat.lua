-- WoW Forever compatibility shims.
-- Forever runs on the modern (Mainline 12.x) client, where several globals aux
-- relied on in Classic Era were moved into C_* namespaces. Module environments
-- (libs/package.lua) look names up here before _G, so the rest of aux can keep
-- calling the old names. Nothing in here is written to _G.

local _, addon_table = ...
local compat = addon_table.compat
local _G = _G

local function shim(name, replacement)
    if _G[name] == nil and replacement ~= nil then
        compat[name] = replacement
    end
end

-- OctoWoW: its client has a global GetItemInfo with the values of 1.12 (Seen 2026-12-30):
--   name, link, quality, required level, class, subclass, stack, slot, texture
-- aux reads those of today, which have the item level before the required level and the vendor price
-- at the end, so every value after the quality was one off: "Quest" stood for a level. aux asks
-- C_Item first, and puts the values in today's order whoever answers.
do
    local modern, global = C_Item and C_Item.GetItemInfo, _G.GetItemInfo
    local function ordered(name, link, quality, level, requirement, ...)
        if type(name) ~= 'string' or name == '' then
            return
        end
        if type(requirement) == 'string' then
            local subclass, max_stack, slot, texture = ...
            return name, link, quality, nil, tonumber(level), requirement, subclass, tonumber(max_stack), slot, texture
        end
        return name, link, quality, level, requirement, ...
    end
    compat.GetItemInfo = function(item)
        if item == nil then
            return
        end
        if modern and modern ~= global then
            local name = modern(item)
            if name and name ~= '' then
                return ordered(modern(item))
            end
        end
        -- an item the game has not loaded yet: the global one may know it already
        if global then
            return ordered(global(item))
        elseif modern then
            return ordered(modern(item))
        end
    end
end
-- the same goes for the color code ("ffffffff" today, "|cffffffff" in 1.12)
if C_Item and C_Item.GetItemQualityColor then
    compat.GetItemQualityColor = C_Item.GetItemQualityColor
end
shim('GetItemQualityColor', C_Item and C_Item.GetItemQualityColor)
shim('GetCoinTextureString', C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString)
shim('PlaySound', C_Sound and C_Sound.PlaySound)
shim('NumberFont_Normal_Med', _G.NumberFontNormal or _G.GameFontHighlightSmall)

if _G.GetMerchantItemInfo == nil and C_MerchantFrame and C_MerchantFrame.GetItemInfo then
    compat.GetMerchantItemInfo = function(index)
        local info = C_MerchantFrame.GetItemInfo(index)
        if info then
            return info.name, info.texture, info.price, info.stackCount, info.numAvailable, info.isPurchasable, info.isUsable, info.hasExtendedCost
        end
    end
end

-- The auction house UI is an AddOn that loads on demand. aux reads its category
-- table (AuctionCategories) and hides its frame, so make sure it is loaded when
-- the auction house opens.
compat.compat_load_auction_house_ui = function()
    local load = C_AddOns and C_AddOns.LoadAddOn or _G.LoadAddOn
    if not AuctionHouseFrame and load then
        load('Blizzard_AuctionHouseUI')
    end
end
