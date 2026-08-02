require("godsplanhk")
local old_redraw = vim.cmd.redraw
vim.cmd.redraw = function(...)
	print(debug.traceback("Redraw called!"))
	return old_redraw(...)
end
