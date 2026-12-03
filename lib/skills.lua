local file = require("file")
local log = require("log")

local M = {}

-- parse_name(text) -> the "name:" value of a SKILL.md front matter, or nil.
function M.parse_name(text)
    local front = text:match("^%-%-%-\r?\n(.-)\r?\n%-%-%-")
    if front == nil then
        return nil
    end
    for line in front:gmatch("[^\r\n]+") do
        local value = line:match("^name:%s*(.-)%s*$")
        if value ~= nil then
            value = (value:gsub("^[\"'](.*)[\"']$", "%1"))
            if value ~= "" then
                return value
            end
            return nil
        end
    end
    return nil
end

-- discover(root) -> every skill under root as { name, dir }, where dir holds SKILL.md.
-- Skills under a dot-directory (a repository's own .claude/skills and the like) are used
-- only when no other skill is found.
function M.discover(root)
    local found, hidden = {}, {}
    for _, path in ipairs(file.glob(file.join_path(root, "**", "SKILL.md"))) do
        local name = M.parse_name(file.read(path))
        if name ~= nil and not name:match("^[%w][%w._-]*$") then
            log.warn("mise-skill: ignored " .. path .. ": invalid skill name " .. name)
        elseif name ~= nil then
            local dir = path:sub(1, #path - #"/SKILL.md")
            local skill = { name = name, dir = dir }
            if ("/" .. dir:sub(#root + 2)):find("/%.") then
                table.insert(hidden, skill)
            else
                table.insert(found, skill)
            end
        end
    end
    if #found == 0 then
        found = hidden
    end
    if #found == 0 then
        error("mise-skill: no SKILL.md with a name was found in " .. root)
    end
    return found
end

-- select(found, wanted) -> the skills to link. wanted is the skills tool option: nil means
-- all of them, a string means one. Unknown and ambiguous names fail.
function M.select(found, wanted)
    local by_name, order = {}, {}
    for _, skill in ipairs(found) do
        if by_name[skill.name] == nil then
            by_name[skill.name] = {}
            table.insert(order, skill.name)
        end
        table.insert(by_name[skill.name], skill)
    end
    if type(wanted) == "string" then
        wanted = { wanted }
    end
    local names = wanted or order
    local selected = {}
    for _, name in ipairs(names) do
        local matches = by_name[name]
        if matches == nil then
            error("mise-skill: no skill named " .. name .. " (found: " .. table.concat(order, ", ") .. ")")
        elseif #matches > 1 then
            local dirs = {}
            for _, skill in ipairs(matches) do
                table.insert(dirs, skill.dir)
            end
            error("mise-skill: more than one skill is named " .. name .. ": " .. table.concat(dirs, ", "))
        end
        table.insert(selected, matches[1])
    end
    return selected
end

return M
