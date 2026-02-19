_addon = {}
_addon.name = 'RoEQ'
_addon.version = '1.0'
_addon.author = 'Khudzu'
_addon.commands = {'roeq'}

packets = require('packets')
require('logger')


_roe = T{
    active = T{},
    complete = T{},
}


local function cancel_roe(id)
    id = tonumber(id)

    if not id then return end

    local p = packets.new('outgoing', 0x10d, {['RoE Quest'] = id})
    packets.inject(p)
end

local function accept_roe(id)
    id = tonumber(id)

    if not id or _roe.complete[id] or _roe.active[id] then return end
    if id and id >= 4008 and id <= 4021 then return end

    local p = packets.new('outgoing', 0x10c, {['RoE Quest'] = id})
    packets.inject(p)
end


local function setq(id)
    id = tonumber(id)
    if not id then
        error('`setq` : specify a quest id')
        return
    end
    accept_roe(id)
    notice('accepted RoE quest %d':format(id))
end

local function removeq(id)
    id = tonumber(id)
    if not id then
        error('`removeq` : specify a quest id')
        return
    end
    cancel_roe(id)
    notice('removed RoE quest %d':format(id))
end


local function help()
    notice([[RoEQ - Command List:
1. help - Displays this help menu.
2. setq <id> : accepts a single RoE quest by its ID
3. removeq <id> : removes a single RoE quest by its ID]])
end

local cmd_handlers = {
    setq = setq,
    removeq = removeq,
    help = help,
}


local function inc_chunk_handler(id, data)
    if id == 0x111 then
        _roe.active:clear()
        for i = 1, 30 do
            local offset = 5 + ((i - 1) * 4)
            local id, progress = data:unpack('b12b20', offset)
            if id > 0 then
                _roe.active[id] = progress
            end
        end
    elseif id == 0x112 then
        local complete = T{data:unpack('b1':rep(1024), 4)}:key_map(
            function(k)
                return (k + 1024 * data:unpack('H', 133) - 1)
            end):map(
            function(v)
                return (v == 1)
            end)
        _roe.complete:update(complete)
    end
end

local function out_chunk_handler(id, original, modified, injected, blocked)
    if id == 0x10c and not injected then
        local quest_id = packets.parse('outgoing', original)['RoE Quest']
        if quest_id then
            notice('Accepted RoE quest ID: %d':format(quest_id))
        end
    end
end


local function addon_command_handler(command, ...)
    local cmd = command and command:lower() or 'help'
    if cmd_handlers[cmd] then
        cmd_handlers[cmd](...)
    else
        error('unknown command `%s`':format(cmd or ''))
    end
end

local function load_handler()
    local last_roe = windower.packets.last_incoming(0x111)
    if last_roe then inc_chunk_handler(0x111, last_roe) end
end


windower.register_event('incoming chunk', inc_chunk_handler)
windower.register_event('outgoing chunk', out_chunk_handler)
windower.register_event('addon command', addon_command_handler)
windower.register_event('load', load_handler)
