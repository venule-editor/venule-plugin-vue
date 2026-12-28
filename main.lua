-- What the commands of venule-vue do. Each function in `vue` belongs to an entry in plugin.toml.
local vue = {}

local function lines(s) return ((s or ""):gsub("\r\n", "\n") .. "\n"):gmatch("(.-)\n") end

-- `../a/Name.vue`, as the file at `from` has to write it.
local function way_to(from, to)
  local a, b = {}, {}
  for part in from:gmatch("[^/]+") do a[#a + 1] = part end
  for part in to:gmatch("[^/]+") do b[#b + 1] = part end
  local i = 1
  while i < #a and i < #b and a[i] == b[i] do i = i + 1 end
  local up = ("../"):rep(#a - i)
  return (up == "" and "./" or up) .. table.concat(b, "/", i)
end

-- Where in the rows of a component a new import goes, if it has a <script setup>.
local function import_row(rows)
  local inside, after
  for r, line in ipairs(rows) do
    if line:match("^<script[^>]*%f[%w]setup%f[%W]") then inside, after = true, r + 1
    elseif inside and line:match("^</script") then return after
    elseif inside and (line:match("^import%s") or line:match("^}%s*from%s")) then after = r + 1 end
  end
end

function vue.new_component(file)
  local parent = file.path
  local dir = parent:match("^(.*/)[^/]*$") or ""
  -- Views and pages leave their parts to the folder for components.
  local near = dir:match("^(.-/?)views/") or dir:match("^(.-/?)pages/") or (dir:match("^src/$") and dir)
  if near then dir = near .. "components/" end
  ven.ask("New component:", function(answer)
    local path = answer:gsub("%.vue$", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local folder, name = path:match("^(.-)([%w_%-]+)$")
    if not name or path:find("..", 1, true) or path:sub(1, 1) == "/" or path:find("%s") then return ven.say("“" .. answer .. "” is no name for a component", "bad") end
    -- `user-card` is called UserCard in code.
    local word = name:gsub("^%l", string.upper):gsub("[%-_]+(%w)", string.upper)
    if word:match("^%d") then return ven.say("“" .. name .. "” cannot be a name in code", "bad") end
    path = path .. ".vue"
    if ven.exists(path) then
      ven.open(path)
      return ven.say(path .. " is there already")
    end
    local text = ven.read(parent)
    local rows, row, known, ts = {}, nil, false, false
    if text then
      for line in lines(text) do
        rows[#rows + 1] = line
        if line:match("^import%s+" .. word .. "%s") then known = true end
        if line:match("^<script.*lang=[\"']ts[\"']") then ts = true end
      end
      row = import_row(rows)
    end
    if row and not known then
      -- The style of the file: with or without a semicolon.
      local semi = false
      for _, line in ipairs(rows) do if line:match("^import%s.*;%s*$") then semi = true end end
      ven.edit({ [parent] = { row = row, end_row = row - 1, lines = { "import " .. word .. " from '" .. way_to(parent, path) .. "'" .. (semi and ";" or "") } } })
    end
    ven.create(path, "<script setup" .. (ts and ' lang="ts"' or "") .. ">\n</script>\n\n<template>\n  <div></div>\n</template>\n")
    ven.say(row and path .. " is new, and " .. parent .. " imports it. :wa saves both" or path .. " is new", "good")
  end, dir)
end

function vue.next_block(file)
  local starts = {}
  for r = 1, file:rows() do if file:line(r):match("^<%a") then starts[#starts + 1] = r end end
  if #starts < 2 then return ven.say("There is no other block in this file") end
  local row, to = file:cursor().row, starts[1]
  for _, r in ipairs(starts) do if r > row then to = r break end end
  ven.open(file.path, to, 1)
end

return vue
