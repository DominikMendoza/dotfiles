local M = {}

local function find_recent_project_roots()
  local project_roots, seen = {}, {}
  for _, file in ipairs(vim.v.oldfiles) do
    local root = vim.fs.root(file, ".git")
    if root and not seen[root] then
      seen[root] = true
      table.insert(project_roots, root)
    end
  end
  return project_roots
end

local function open_project(project_root)
  local fzf = require("fzf-lua")
  vim.cmd.cd(project_root)
  fzf.files()
end

function M.pick()
  local fzf = require("fzf-lua")
  fzf.fzf_exec(find_recent_project_roots(), {
    prompt = "Recent projects> ",
    actions = {
      ["default"] = function(selected)
        open_project(selected[1])
      end,
    },
  })
end

return M
