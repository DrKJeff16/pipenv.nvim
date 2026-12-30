---@module 'pipenv._meta'

local Util = require('pipenv.util')

local defaults = { ---@type PipenvDefaults
  env = {},
  output = { border = 'single', float = true, height = 0.85, split = 'right', width = 0.85, zindex = 100 },
  spinner = {
    enabled = false,
    opts = {
      hl_group = 'Special',
      kind = 'cursor',
      pattern = 'dots13',
      zindex = 100,
      -- attach = {},
      -- col = 0,
      -- fmt = function(event) return '' end,
      -- initial_delay_ms = 10,
      -- ns = 0,
      -- on_update_ui = function(event) end,
      -- placeholder = false,
      -- row = 0,
      -- ttl_ms = 100,
      -- ui_scope = 'Foo',
      -- winblend = 10,
    },
  },
}
local options = vim.deepcopy(defaults)
local env = {} ---@type table<string, string|number>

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

---@class Pipenv.Config
---@field get fun(): options: PipenvDefaults
---@field get_defaults fun(): defaults: PipenvDefaults
---@field get_env fun(): env: table<string, string|number>
local M = {}

setmetatable(M, {
  __index = function(self, k)
    local raw = Util.get(self, k)
    if raw ~= nil then
      return raw
    end

    if type(k) ~= 'string' then
      return
    end

    ---@cast k string
    if k == 'get' then
      return get(self, k, function()
        return options
      end)
    end
    if k == 'get_defaults' then
      return get(self, k, function()
        return defaults
      end)
    end
    if k == 'get_env' then
      return get(self, k, function()
        return env
      end)
    end
  end,
})

function M.gen_env()
  options.env = options.env or {}
  if vim.tbl_isempty(options.env) then
    return
  end

  local types = { ---@type PipenvEnvTypes
    behavior = {
      auto_accept = { type = 'boolean', var = 'PIPENV_YES' },
      clear_cache = { type = 'boolean', var = 'PIPENV_CLEAR' },
      fancy_shell = { type = 'boolean', var = 'PIPENV_SHELL_FANCY' },
      ignore_pipfile = { type = 'boolean', var = 'PIPENV_IGNORE_PIPFILE' },
      no_asdf = { type = 'boolean', var = 'PIPENV_DONT_USE_ASDF' },
      no_load_env = { type = 'boolean', var = 'PIPENV_DONT_LOAD_ENV' },
      no_pyenv = { type = 'boolean', var = 'PIPENV_DONT_USE_PYENV' },
      no_spin = { type = 'boolean', var = 'PIPENV_NOSPIN' },
      quiet = { type = 'boolean', var = 'PIPENV_QUIET' },
      requests_timeout = { type = 'number', var = 'PIPENV_REQUESTS_TIMEOUT' },
      site_packages = { type = 'boolean', var = 'PIPENV_SITE_PACKAGES' },
      verbose = { type = 'boolean', var = 'PIPENV_VERBOSE' },
    },
    file_location = {
      cache_dir = { type = 'string', var = 'PIPENV_CACHE_DIR' },
      dotenv_location = { type = 'string', var = 'PIPENV_DOTENV_LOCATION' },
      pipfile_path = { type = 'string', var = 'PIPENV_PIPFILE' },
    },
    install = {
      install_dependencies = { type = 'boolean', var = 'PIPENV_INSTALL_DEPENDENCIES' },
      install_timeout = { type = 'number', var = 'PIPENV_INSTALL_TIMEOUT' },
      max_depth = { type = 'number', var = 'PIPENV_MAX_DEPTH' },
      pypi_mirror = { type = 'string', var = 'PIPENV_PYPI_MIRROR' },
      resolve_vcs = { type = 'boolean', var = 'PIPENV_RESOLVE_VCS' },
      skip_lock = { type = 'boolean', var = 'PIPENV_SKIP_LOCK' },
      timeout = { type = 'number', var = 'PIPENV_TIMEOUT' },
    },
    security = { pyup_api_key = { type = 'string', var = 'PIPENV_PYUP_Core_KEY' } },
    virtual_env = {
      ignore_virtual_envs = { type = 'boolean', var = 'PIPENV_IGNORE_VIRTUALENVS' },
      python_path = { type = 'string', var = 'PIPENV_PYTHON' },
      python_version = { type = 'string', var = 'PIPENV_DEFAULT_PYTHON_VERSION' },
      venv_in_project = { type = 'boolean', var = 'PIPENV_VENV_IN_PROJECT' },
      venv_name = { type = 'string', var = 'PIPENV_CUSTOM_VENV_NAME' },
      venv_path = { type = 'string', var = 'PIPENV_VIRTUALENV' },
    },
  }

  local err = ''
  for key, T in pairs(types) do
    local category = options.env[key] or {}
    if not vim.tbl_isempty(category) then
      for k, t in pairs(T) do
        if category[k] ~= nil and type(category[k]) == t.type then
          env[t.var] = t.type == 'boolean' and (category[k] and 1 or 0) or category[k]
        elseif category[k] ~= nil and type(category[k]) ~= t.type then
          err = ('%s%s- `env.%s.%s` is of incorrect type (`%s`). Ignoring.'):format(
            err,
            err == '' and '' or '\n',
            key,
            k,
            type(category[k])
          )
        end
      end
    end
  end

  if err ~= '' then
    vim.notify(err, vim.log.levels.ERROR)
  end
end

---@param opts? PipenvOpts
function M.setup(opts)
  Util.validate({ opts = { opts, { 'table', 'nil' }, true } })
  if not Util.mod_exists('job') then
    error('`job.nvim` is not installed!')
    vim.g.pipenv_setup = 0
  end

  options = vim.tbl_deep_extend('force', defaults, opts or {})
  M.gen_env()

  if options.spinner.enabled and not Util.mod_exists('spinner') then
    vim.notify("`spinner.nvim` integration enabled, but it's not installed", vim.log.levels.WARN)
    options.spinner.enabled = false
  end

  vim.g.pipenv_setup = 1
end

return M
-- vim: set ts=2 sts=2 sw=2 et ai si sta:
