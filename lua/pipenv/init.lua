local Util = require('pipenv.util')

---@generic T: table, F
---@param t T
---@param k any
---@param fallback F
---@return F fallback
local function get(t, k, fallback)
  return Util.get(t, k, function()
    return Util.rawset(t, k, fallback)
  end, true)
end

---@class Pipenv
---@field clean fun(opts?: Pipenv.CleanOpts, cmd_opts?: Pipenv.CommandOpts)
---@field config Pipenv.Config
---@field core Pipenv.Core
---@field edit function
---@field graph fun(opts?: Pipenv.GraphOpts, cmd_opts?: Pipenv.CommandOpts)
---@field health Pipenv.Health
---@field install fun(packages?: string[]|string, opts?: Pipenv.InstallOpts, cmd_opts?: Pipenv.CommandOpts)
---@field list_installed function
---@field list_scripts function
---@field lock fun(opts?: Pipenv.LockOpts, cmd_opts?: Pipenv.CommandOpts)
---@field requirements fun(opts?: Pipenv.RequirementsOpts, cmd_opts?: Pipenv.CommandOpts)
---@field run fun(command: string[]|string, opts?: Pipenv.RunOpts, cmd_opts?: Pipenv.CommandOpts)
---@field scripts fun(opts?: Pipenv.ScriptsOpts, cmd_opts?: Pipenv.CommandOpts)
---@field sync fun(opts?: Pipenv.SyncOpts, cmd_opts?: Pipenv.CommandOpts)
---@field uninstall fun(packages: string[]|string, opts?: Pipenv.UninstallOpts, cmd_opts?: Pipenv.CommandOpts)
---@field update fun(opts?: Pipenv.UpgradeOpts, cmd_opts?: Pipenv.CommandOpts)
---@field upgrade fun(opts?: Pipenv.UpgradeOpts, cmd_opts?: Pipenv.CommandOpts)
---@field util Pipenv.Util
---@field verify fun(opts?: Pipenv.VerifyOpts, cmd_opts?: Pipenv.CommandOpts)
local M = {}

setmetatable(M, {
  __index = function(self, k) ---@param self Pipenv
    local raw = Util.get(self, k)
    if raw ~= nil then
      return raw
    end

    if type(k) ~= 'string' then
      return
    end

    ---@cast k string
    if Util.mod_exists('pipenv.' .. k) and k ~= 'init' then
      return get(self, k, require('pipenv.' .. k))
    end

    local Core = require('pipenv.core')
    if k == 'clean' then
      return get(self, k, Core.clean)
    end
    if k == 'graph' then
      return get(self, k, Core.graph)
    end
    if k == 'edit' then
      return get(self, k, Core.edit)
    end
    if k == 'install' then
      return get(self, k, Core.install)
    end
    if k == 'list_installed' then
      return get(self, k, Core.list_installed)
    end
    if k == 'list_scripts' then
      return get(self, k, Core.list_scripts)
    end
    if k == 'lock' then
      return get(self, k, Core.lock)
    end
    if k == 'requirements' then
      return get(self, k, Core.requirements)
    end
    if k == 'run' then
      return get(self, k, Core.run)
    end
    if k == 'scripts' then
      return get(self, k, Core.scripts)
    end
    if k == 'sync' then
      return get(self, k, Core.sync)
    end
    if k == 'uninstall' then
      return get(self, k, Core.uninstall)
    end
    if k == 'update' then
      return get(self, k, Core.update)
    end
    if k == 'upgrade' then
      return get(self, k, Core.upgrade)
    end
    if k == 'verify' then
      return get(self, k, Core.verify)
    end
  end,
})

---@param opts PipenvOpts
---@overload fun()
function M.setup(opts)
  Util.validate({ opts = { opts, { 'table', 'nil' }, true } })
  assert(Util.executable('pipenv'), 'Pipenv not found in your PATH')

  require('pipenv.config').setup(opts or {})
end

return M
-- vim: set ts=2 sts=2 sw=2 et ai si sta:
