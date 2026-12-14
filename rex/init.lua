-- Rex config, migrated from ../wezterm/wezterm.lua
--
-- Not migrated (no init.lua counterpart, set these in Rex Settings instead):
--   font (SF Mono 14, bold rules), color scheme (nord), cursor style,
--   window decorations / tab bar colors, max_fps, audible bell,
--   workspace name in status bar, tab title format, search-mode tweaks.

local terminal = "com.superlogical.terminal"

-- Custom actions ------------------------------------------------------------

-- WezTerm cmd+n: prompt for a workspace name, create it in the current dir.
rex.action({
	name = "new_named_session",
	title = "New Named Session…",
	run = function(ctx, _)
		local name = rex.ui.input({ title = "New session name", confirm = "Create session" })
		if name == nil or name == "" then
			return
		end

		local cwd
		local r = rex.block.call(terminal, "pwd", {})
		if r and r.pwd then
			-- OSC 7 reports file://host/path; keep only the path.
			cwd = r.pwd:gsub("^file://[^/]*", "")
		end

		local s, err = rex.call("session.create", {
			label = name,
			initial_windows = {
				{
					layout = rex.layout.block({
						flavor = terminal .. ".shell",
						options = { cwd = cwd },
					}),
				},
			},
		})
		if err ~= nil then
			error(err, 0)
		end
		rex.client.queue("session.select", { session_id = s.session_id })
	end,
})

-- WezTerm ShowTabNavigator: pick a tab in the current session.
rex.action({
	name = "tab_navigator",
	title = "Go to Tab in Session…",
	run = function(_, _)
		local view, err = rex.session.view({})
		if err ~= nil then
			error(err, 0)
		end
		local items = {}
		for i, w in ipairs(view.windows or {}) do
			table.insert(items, {
				id = w.window_id,
				title = (w.label and w.label ~= "") and w.label or tostring(i),
				detail = tostring(i),
			})
		end
		local id = rex.ui.pick({ title = "Go to tab", items = items })
		if id == nil then
			return
		end
		rex.session.focus_window({ window_id = id })
	end,
})

-- Keys ----------------------------------------------------------------------

-- Type a literal backtick
rex.bind("ctrl+cmd+`", "pane.send_key", { key = "`" })

-- Splits
rex.bind("ctrl+cmd+s", "pane.split", { direction = "down" })
rex.bind("cmd+s", "pane.split", { direction = "right" })

-- Next / previous tab
rex.bind("cmd+l", "client.tab.next")
rex.bind("cmd+h", "client.tab.previous")

-- Move tab left / right
rex.bind("shift+cmd+l", "client.tab.move.forward")
rex.bind("shift+cmd+h", "client.tab.move.backward")

-- Move pane to a new tab
rex.bind("ctrl+cmd+e", "pane.move_to_new_tab")

-- Navigate panes
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

-- Resize panes
rex.bind("shift+left", "pane.resize", { direction = "left", amount = 2 })
rex.bind("shift+right", "pane.resize", { direction = "right", amount = 2 })
rex.bind("shift+down", "pane.resize", { direction = "down", amount = 1 })
rex.bind("shift+up", "pane.resize", { direction = "up", amount = 1 })

-- Copy mode (y / enter already yank and exit by default)
rex.bind("ctrl+cmd+c", "pane.copy_mode.enter")

-- Sessions (WezTerm workspaces)
rex.bind("cmd+d", "session.switch")
rex.bind("cmd+n", "new_named_session")

-- Zoom pane
rex.bind("ctrl+cmd+z", "pane.zoom")

-- Go to tab
rex.bind("cmd+g", "tab_navigator")

-- Rename tab
rex.bind("cmd+r", "client.tab.rename")
