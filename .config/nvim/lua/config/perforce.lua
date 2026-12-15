local function refresh_status(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  local dir = vim.fs.dirname(path)
  if not vim.fs.find('.p4config', { path = dir, upward = true })[1] then
    vim.b[buf].perforce_status = 'ignore'
    return
  end
  vim.system({ 'p4', 'fstat', '-T', 'haveRev,action', path }, { cwd = dir, text = true }, vim.schedule_wrap(function(result)
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    if result.stderr:find('no such file(s)', 1, true) then
      vim.b[buf].perforce_status = 'ignore'
    elseif result.code ~= 0 or result.stderr ~= '' then
      error(result.stderr, 0)
    else
      vim.b[buf].perforce_status = result.stdout:match('%.%.%. action (%S+)') or 'read'
    end
    require('lualine').refresh()
  end))
end

local function edit_current_file()
  local path = vim.api.nvim_buf_get_name(0)
  local result = vim.system({ 'p4', 'edit', path }, { cwd = vim.fs.dirname(path), text = true }):wait()
  if result.code ~= 0 or result.stderr ~= '' then
    error(result.stderr, 0)
  end
  vim.bo.readonly = false
  refresh_status(vim.api.nvim_get_current_buf())
end

local function get_status()
  return vim.b.perforce_status or ''
end

return {
  refresh_status = refresh_status,
  edit_current_file = edit_current_file,
  get_status = get_status,
}
