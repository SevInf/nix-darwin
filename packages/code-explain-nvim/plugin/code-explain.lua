local ns = vim.api.nvim_create_namespace("code-explain")

local function define_highlights()
  local comment = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  vim.api.nvim_set_hl(0, "CodeExplainDim", { fg = comment.fg, ctermfg = comment.ctermfg, default = true })
end

define_highlights()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("CodeExplain", { clear = true }),
  callback = define_highlights,
})

local function dim(buf, from_row, to_row)
  if from_row >= to_row then
    return
  end
  vim.api.nvim_buf_set_extmark(buf, ns, from_row, 0, {
    end_row = to_row,
    end_col = 0,
    hl_group = "CodeExplainDim",
    hl_eol = true,
    priority = 10000,
    strict = false,
  })
end

local function clear_highlights()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    end
  end
end

local saved_relativenumber

local function disable_relativenumber()
  if not saved_relativenumber then
    local win = vim.api.nvim_get_current_win()
    saved_relativenumber = { win = win, value = vim.wo[win].relativenumber }
  end
  vim.wo.relativenumber = false
end

local function restore_relativenumber()
  if saved_relativenumber and vim.api.nvim_win_is_valid(saved_relativenumber.win) then
    vim.wo[saved_relativenumber.win].relativenumber = saved_relativenumber.value
  end
  saved_relativenumber = nil
end

local function parse_args(args)
  local file, start, finish = args:match("^%s*(.-)%s+(%d+)%s+(%d+)%s*$")
  if not file or file == "" then
    return nil
  end
  return file:gsub("\\(%s)", "%1"), tonumber(start), tonumber(finish)
end

local function open_file(file)
  local path = vim.fn.fnamemodify(file, ":p")
  if vim.api.nvim_buf_get_name(0) == path then
    return true
  end
  local ok, err = pcall(vim.cmd, "edit " .. vim.fn.fnameescape(path))
  if not ok then
    vim.notify(err, vim.log.levels.ERROR)
  end
  return ok
end

local function scroll_to(start, finish)
  local height = vim.api.nvim_win_get_height(0)
  local chunk_height = finish - start + 1
  if chunk_height <= height then
    local topline = start - math.floor((height - chunk_height) / 2)
    vim.fn.winrestview({
      lnum = start + math.floor((chunk_height - 1) / 2),
      col = 0,
      topline = math.max(1, topline),
    })
    return
  end
  local scrolloff = vim.wo.scrolloff
  if scrolloff < 0 then
    scrolloff = vim.o.scrolloff
  end
  scrolloff = math.min(scrolloff, math.floor((height - 1) / 2))
  vim.fn.winrestview({ lnum = start, col = 0, topline = math.max(1, start - scrolloff) })
end

vim.api.nvim_create_user_command("CodeExplain", function(opts)
  local file, start, finish = parse_args(opts.args)
  if not file or start < 1 or finish < start then
    vim.notify("Usage: CodeExplain <file> <start> <end>", vim.log.levels.ERROR)
    return
  end

  if not open_file(file) then
    return
  end
  clear_highlights()
  disable_relativenumber()

  local buf = vim.api.nvim_get_current_buf()
  local line_count = vim.api.nvim_buf_line_count(buf)
  start = math.min(start, line_count)
  finish = math.min(finish, line_count)

  dim(buf, 0, start - 1)
  dim(buf, finish, line_count)

  scroll_to(start, finish)
end, { nargs = "+", complete = "file" })

vim.api.nvim_create_user_command("CodeExplainClear", function()
  clear_highlights()
  restore_relativenumber()
end, { nargs = 0 })
