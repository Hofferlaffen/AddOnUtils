local addon_name, _namespace = ...
print("Running", addon_name)

utils = {}

local function Frame(frame_type, name, parent, inherits)
    local _frame = CreateFrame(frame_type, name, parent, inherits)
    _frame.events = {}

    function _frame:OnEvent(event_literal, ...)
        local _funcs = self.events[event_literal]
        if #_funcs>0 then
            for i=1,#_funcs do
                local _func = _funcs[i]
                local _valid, _result = pcall(_func, self, event_literal, ...)
                if not _valid then
                    print("<FRAME EVENT ERROR>", _result)
                    end
                end
            end
        end

    _frame:SetScript("OnEvent", _frame.OnEvent)

    function _frame:RegisterEventFunction(event_literal, func)
        if not self.events[event_literal] then
            self:RegisterEvent(event_literal)
            self.events[event_literal] = {}
            end
        _len = #self.events[event_literal]
        self.events[event_literal][_len+1] = func
        end

    function UnRegisterEventFunction(event_literal, func)
        --TODO
        if table.contains(self.events, event_literal) then
            if table.contains(self.events[event_literal], func) then

                end
            end
        end

    return _frame
    end

local function MainFrame(addon_name)
    local _frame = Frame("Frame", addon_name.." Main Frame", UIParent, "BackdropTemplate")

    function _frame:Config()
        self:LoadVars()
        self:ConfigWindow()
        end

    function _frame:LoadVars()
        if not _G.Goblinhood then
            local _vars = {}
            _vars.orderbooks = {}
            _vars.characters = {}
            _G.Goblinhood = _vars
            end
        self.vars = _G.Goblinhood
        end

    function _frame:ConfigWindow()
        self:SetPoint("CENTER", UIParent, "CENTER")
        self:SetWidth(150)
        self:SetHeight(250)
        self:SetBackdrop(BACKDROP_TUTORIAL_16_16)
        end

    _frame:RegisterEventFunction("PLAYER_LOGIN", _frame.Config)
    return _frame
    end

local function Retry(freq, func, ...)
    --[[
    Retries function 'func' with varargs '...' and frequency 'freq'.
    Args:
        freq (number): frequency (runs/sec) with which the retry is executed
        func (function): return value is evaluated as a bool in order to indicate success.
    ]]
    if func(...) then
        return
    else
        local varargs = {...}
        local function _retry()
            Retry(freq, func, unpack(varargs))
            end
        C_Timer.After(1/freq, _retry)
        end
    end

local function Recurring(freq, func, ...)
    --[[
    Retries function 'func' with varargs '...' and frequency 'freq'.
    Args:
        freq (number): frequency (runs/sec) with which the retry is executed
        func (function): return value is evaluated as a bool in order to indicate success.
    ]]
    func(...)
    local varargs = {...}
    local function _retry()
        Retry(freq, func, unpack(varargs))
        end
    C_Timer.After(1/freq, _retry)
    end

utils.Frame = Frame
utils.MainFrame = MainFrame
utils.retry = Retry
utils.recurring = Recurring

-- Printing key-value pairs for tables/metatables/metatable index

utils.inspecttable = function(tab)
    for k, v in pairs(tab) do
        print(k, "-", v)
        end
    end

utils.inspectmt = function(tab)
    for k, v in pairs(getmetatable(tab)) do
        print(k, "-", v)
        end
    end

utils.inspectmti = function(tab)
    for k, v in pairs(getmetatable(tab)["__index"]) do
        print(k, "-", v)
        end
    end

-- Case-insensitive search

utils.contains = function(_str, search_term)
    if string.find(string.lower(_str), string.lower(search_term)) then
        return true
    else
        return false
        end
    end

utils.search = function(tab, ...)
    -- Searches 'tab' for search term varargs '...'
    local _res = {}
    local sts = {...}
    for k, v in pairs(tab) do
        local chk = true
        for sk, st in pairs(sts) do
            if not utils.contains(k, st) then
                chk = false
                break
                end
            end
        if chk then
            _res[k] = v
            end
        end
    return _res
    end

utils.searchmt = function(tab, ...)
    return utils.search(getmetatable(tab))
    end

utils.searchmti = function(tab, ...)
    return utils.search(getmetatable(tab)["__index"])
    end

utils.nestedsearch = function(tab, ...)
    res = utils.search(tab)
    local function nestediter(_tab, name)
        local _res = utils.search()
        for k,v in pairs(_tab) do
            if type(v)=="table" then
                nestediter(v, name..k)
                end
            end
        end
    end

utils.globalsearch = function(...)
    return utils.search(_G, ...)
    end


-- Case-sensitive search

utils.containscs = function(_str, search_term)
    if string.find(_str, search_term) then
        return true
    else
        return false
        end
    end

utils.searchcs = function(tab, ...)
    local _res = {}
    local sts = {...}
    for k, v in pairs(tab) do
        local chk = true
        for sk, st in pairs(sts) do
            if not utils.containscs(k, st) then
                chk = false
                break
                end
            end
        if chk then
            _res[k] = v
            end
        end
    return _res
    end

utils.searchmtcs = function(tab, ...)
    return utils.searchcs(getmetatable(tab))
    end

utils.searchmtics = function(tab, ...)
    return utils.searchcs(getmetatable(tab)["__index"])
    end

utils.globalsearchcs = function(term)
    return utils.searchcs(_G, term)
    end

utils.EventProc = function(name, literal)
    local function _print(self, event, ...)
        print(date(), event)
        end
    local _f = CreateFrame("Frame")
    _f:RegisterEvent(literal)
    _f:SetScript("OnEvent", _print)
    return _f
    end

utils.Listener = function(name)
    local _f = CreateFrame("Frame")
        _f.name = name
        _f.events = {}
    function _f:AddEvent(ename, lit)
        self.events[lit] = ename
        self:RegisterEvent(lit)
        end
    function _f:OnEvent(lit, ...)
        print(date(), self.name, "-", self.events[lit], ...)
        end
    _f:SetScript("OnEvent", _f.OnEvent)
    return _f
    end

-- EVENTS

utils.events = {}

local function AHEvents()
    local _tab = {}
    _tab.msgSent = "AUCTION_HOUSE_THROTTLED_MESSAGE_SENT"
    _tab.msgQueued = "AUCTION_HOUSE_THROTTLED_MESSAGE_QUEUED"
    _tab.responseReceived = "AUCTION_HOUSE_THROTTLED_MESSAGE_RESPONSE_RECEIVED"
    _tab.throttleReady = "AUCTION_HOUSE_THROTTLED_SYSTEM_READY"
    _tab.ahOpened = "AUCTION_HOUSE_SHOW"
    _tab.ahClosed = "AUCTION_HOUSE_CLOSED"
    _tab.commodityPriceUpdated = "COMMODITY_PRICE_UPDATED"
    _tab.commodityPurchaseSucceeded = "COMMODITY_PURCHASE_SUCCEEDED"
    _tab.commodityPurchaseFailed = "COMMODITY_PURCHASE_FAILED"
    _tab.commodityPurchased = "COMMODITY_PURCHASED"
    _tab.commodityRefresh = "COMMODITY_SEARCH_RESULTS_UPDATED"
    _tab.itemRefresh = "ITEM_SEARCH_RESULTS_UPDATED"
    _tab.browseRefresh = "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED"

    return _tab
    end

utils.events.AH = AHEvents()

utils.vars = {}
utils.vars.backdrops = utils.globalsearchcs("BACKDROP")
