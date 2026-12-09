local M = {}

local actions = {
	{ id = "edit", label = "edit", detail = "open it in your editor; saving stages it in the scratch shell" },
	{ id = "run", label = "run", detail = "review it, run it and capture what it prints" },
	{ id = "view", label = "view", detail = "show the whole command" },
}

-- short keeps a command's first line to what a title holds.
local function short(text)
	return #text > 72 and text:sub(1, 69) .. "..." or text
end

-- words reads the command's argument: here, an action and a block number, in any order.
local function words(argument)
	local wanted = {}
	for word in argument:gmatch("%S+") do
		if word == "here" then
			wanted.here = true
		elseif word == "edit" or word == "run" or word == "view" then
			assert(not wanted.action, "choose one of edit, run and view")
			wanted.action = word
		elseif word:match("^%d+$") then
			assert(not wanted.number, "choose one block number")
			wanted.number = tonumber(word)
		else
			error("unknown word " .. word .. ": use here, edit, run, view or a block number", 0)
		end
	end
	return wanted
end

function M.setup(options)
	options = options or {}
	for name in pairs(options) do
		assert(name == "action", "unknown rune option: " .. tostring(name))
	end
	assert(
		wraith.capabilities.blocks and wraith.capabilities.dialogs,
		"rune needs a wraith that lists the commands its assistant suggests"
	)

	local always = options.action
	assert(always == nil or always == "edit" or always == "run" or always == "view", "rune action is edit, run or view")

	-- act does what was asked with one block, asking which of the three only when nothing chose it.
	local function act(item, action)
		action = action or always
		if action then
			wraith.blocks.act(item.id, action)
			return
		end

		wraith.ui.select(actions, { title = item.language .. " · " .. short(item.first) }, function(choice)
			if not choice.data.cancelled then
				wraith.blocks.act(item.id, choice.data.item_id)
			end
		end)
	end

	wraith.commands.create(
		"blocks",
		function(ctx)
			local wanted = words(ctx.argument or "")
			wraith.blocks.list({}, function(result)
				if not result.data.ok then
					wraith.notify("blocks: " .. result.data.error.message)
					return
				end

				local items = {}
				for _, item in ipairs(result.data.result.items) do
					if not wanted.here or item.selected then
						items[#items + 1] = item
					end
				end
				if #items == 0 then
					wraith.notify(
						wanted.here and "the selected response suggests no command"
							or "the assistant has suggested no command"
					)
					return
				end

				if wanted.number then
					for _, item in ipairs(items) do
						if item.number == wanted.number then
							act(item, wanted.action)
							return
						end
					end
					wraith.notify("there is no block " .. wanted.number)
					return
				end
				if #items == 1 then
					act(items[1], wanted.action)
					return
				end

				local rows, known = {}, {}
				for _, item in ipairs(items) do
					known[item.id] = item
					rows[#rows + 1] = {
						id = item.id,
						label = item.number .. " · " .. item.language .. " · " .. short(item.first),
						detail = "answer " .. item.answer,
					}
				end
				wraith.ui.select(rows, { title = "suggested commands" }, function(choice)
					if not choice.data.cancelled and known[choice.data.item_id] then
						act(known[choice.data.item_id], wanted.action)
					end
				end)
			end)
		end,
		"edit, run or view a command the assistant suggested",
		{
			arguments = wraith.capabilities.command_optional_arguments and "optional" or true,
			complete = wraith.capabilities.command_completions and {
				{ "here", "only the commands of the selected response" },
				{ "edit", "open the chosen command in your editor" },
				{ "run", "review and run the chosen command" },
				{ "view", "show the chosen command whole" },
			} or nil,
		}
	)

	return M
end

return M
