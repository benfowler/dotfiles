return {
    {
        'JetBrains/intellij-lsp.nvim',
        lazy = false,
        dependencies = { 'mfussenegger/nvim-dap' },
        opts = {
            keymaps = { prefix = '<localleader>' },
            colorscheme = false,
            autotrigger = false,
            completeopt = false,
            enter_accepts_completion = false,
            signature_help = false,
        },
    },
}
