require("tokyonight").setup({
    style = "night",
    transparent = true,
    terminal_color = true,

    styles = {
        comments = { italic = true },
        keywords = { italic = true },
        sidebars = "transparent",
        floats = "dark",
    },

    on_highlights = function(hl, c)
        hl.LineNr = {
            fg = "#7f89b5",
        }

        hl.CursorLineNr = {
            fg = c.yellow,
            bold = true,
        }

        hl.LineNrAbove = {
            fg = "#7f89b5",
        }

        hl.LineNrBelow = {
            fg = "#7f89b5",
        }
    end,
})

vim.cmd.colorscheme("tokyonight")
