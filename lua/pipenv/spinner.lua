---@return boolean spinner
---@nodiscard
local function has_spinner()
  return require('pipenv.util').mod_exists('spinner')
end

---@class PipenvSpinner
---@field id string
---@field text string
local SP = {}

function SP:start()
  require('spinner').start(self.id)
end

---@param force? boolean
function SP:stop(force)
  require('spinner').stop(self.id, force)
end

function SP:pause()
  require('spinner').pause(self.id)
end

function SP:fail()
  require('spinner').fail(self.id)
end

function SP:render()
  require('spinner').render(self.id)
end

function SP:reset()
  require('spinner').reset(self.id)
end

---@class Pipenv.Spinner
local M = {}

---@param id string
---@param opts spinner.Opts|PipenvSpinner.Opts
---@return PipenvSpinner spinner
---@nodiscard
function M.new(id, opts)
  assert(has_spinner(), 'spinner.nvim is not installed')

  local S = require('spinner')
  S.config(id, vim.tbl_deep_extend('keep', opts, require('pipenv.config').get().spinner.opts or {}))

  local obj = { id = id, text = S.render(id) } ---@type PipenvSpinner
  setmetatable(obj, { __index = SP })
  return obj
end

return M
-- vim: set ts=2 sts=2 sw=2 et ai si sta:
