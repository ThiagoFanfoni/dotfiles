return {
  "mason-org/mason.nvim",

  opts = {
    log_level = vim.log.levels.OFF,
    ensure_installed = {
      "tectonic",
    },

    ui = {
      icons = {
        package_installed = "✓",
        package_pending = "➜",
        package_uninstalled = "✗",
      },
    },
  },
}
