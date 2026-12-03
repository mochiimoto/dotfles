return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        enabled = true,

        preset = {
          header = [[
 ██████╗  ██████╗ ████████╗███████╗██╗     ███████╗███████╗
 ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║     ██╔════╝██╔════╝
 ██║  ██║██║   ██║   ██║   █████╗  ██║     █████╗  ███████╗
 ██║  ██║██║   ██║   ██║   ██╔══╝  ██║     ██╔══╝  ╚════██║
 ██████╔╝╚██████╔╝   ██║   ██║     ███████╗███████╗███████║
 ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚══════╝╚══════╝╚══════╝
              Mochii // dotfles
          ]],
        },

        sections = {
          { section = "header" },
          { icon = " ", title = "Keymaps", section = "keys", indent = 2 },
          { icon = " ", title = "Find File", section = "recent_files", indent = 2 },
          { icon = " ", title = "Projects", section = "projects", indent = 2 },
          { section = "startup" },
        },
      },
    },
  },
}
