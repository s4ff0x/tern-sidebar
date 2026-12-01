-- sidebar.css paints the states Tern puts on a pane's dot as data-st. A finished turn
-- has none: since Tern 0.9.40 its dot carries no data-st (before that 'done', which
-- stayed after you looked). PaneInfo.alert is what says a finish is still unseen, so
-- this half paints the finished dot per pane, by data-pane, while that alert is set.

local last: string? = nil

local function rule(pane: number): string
	local dot = string.format("#sidebar .nav-row .tn-dk-c[data-pane='%.0f']", pane)
	return string.format(
		"%s:not([data-st]), %s[data-st='done'] { background: var(--sidebar-dot-done); }",
		dot,
		dot
	)
end

local function sync(cx)
	if not cx then
		return
	end
	local rules = {}
	-- Tern may clear the alert only when you leave the tab; the pane on screen counts as seen already.
	local focused = cx.session:focused()
	for _, p in cx.session:panes() do
		if p.alert and p.pane ~= focused then
			table.insert(rules, rule(p.pane))
		end
	end
	local css = table.concat(rules, "\n")
	if css ~= last then
		last = css
		tern.css("unseen", css)
	end
end

-- The alert can set or clear a moment after the event that causes it, so check again shortly after.
local function sync_soon(_, cx)
	sync(cx)
	tern.timer(400, sync)
end

-- window_start does not run again on a plugin reload; a timer gets a cx either way.
tern.timer(0, sync)
for _, name in { "focus", "agent_finished", "agent_state", "command_finished", "pane_closed", "tab_closed" } do
	tern.on(name, sync_soon)
end
