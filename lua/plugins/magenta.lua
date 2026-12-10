return {
  "dlants/magenta.nvim",
  -- Load once a UI attaches, which headless nvim (bootstrap, setup scripts) never does: there,
  -- loading it only started its node server for nvim to kill on exit ("job# N: exit_code: 143").
  -- Not `cond`: that drops the plugin from the spec, so bootstrap would not install or build it.
  event = "UIEnter",
  build = "npm run build",
  opts = {
    picker = "fzf-lua",
    sidebarPosition = "right",
  },
}
