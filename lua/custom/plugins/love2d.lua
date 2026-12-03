-- Custom LÖVE plugin integration
local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  {
    src = gh 'S1M0N38/love2d.nvim',
    version = vim.version.range '2.*',
  },
}

-- A LÖVE project has a main.lua that uses the `love` API; other Lua projects may have a main.lua too.
local function love_root(buf)
  local root = vim.fs.root(buf, 'main.lua')
  if not root then return end
  local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, 'main.lua'))
  if not ok then return end
  for _, line in ipairs(lines) do
    if line:find 'love%.' then return root end
  end
end

local augroup = vim.api.nvim_create_augroup('Love2dConfig', { clear = true })
local initialized = false

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'lua',
  group = augroup,
  callback = function(args)
    local root = love_root(args.buf)
    if not root then return end
    local ok, love2d = pcall(require, 'love2d')
    if not ok then return end

    if not initialized then
      love2d.setup {
        path_to_love_bin = '~/Applications/love.app/Contents/MacOS/love',
      }
      initialized = true
    end

    -- Buffer-local keymaps run the project that contains this file, not the current directory.
    vim.keymap.set('n', '<leader>vv', function() vim.cmd.LoveRun(root) end, { buffer = args.buf, desc = 'Run LÖVE', silent = true })
    vim.keymap.set('n', '<leader>vs', '<cmd>LoveStop<CR>', { buffer = args.buf, desc = 'Stop LÖVE', silent = true })
  end,
})
