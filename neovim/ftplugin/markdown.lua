-- Prevent vim-sleuth from overriding indentation settings for Markdown.
vim.b.sleuth_automatic = 0

vim.b.blink_auto_show = false
local undo_completion = 'unlet! b:blink_auto_show'
if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= '' then
    undo_completion = vim.b.undo_ftplugin .. ' | ' .. undo_completion
end
vim.b.undo_ftplugin = undo_completion

vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 4
vim.bo.tabstop = 4

-- Pmenu max height
vim.opt.pumheight = 7

vim.opt.colorcolumn = '81'
vim.opt.conceallevel = 3
vim.opt.textwidth = 80

-- Soft wrap with list-aware continuation indent
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.breakindentopt = 'list:-1'
vim.opt_local.showbreak = 'NONE'

-- Spelling corrections from dict in omnicomplete by default
vim.opt.complete:append('k')
vim.opt.dictionary:append('/usr/share/dict/words')

vim.opt.spell = true

-- Provide command to file away Teams meeting AI summaries into the proper place in my notes
if not vim.b.meeting_filer_command then
    require('local.meeting_filer').setup()
    vim.b.meeting_filer_command = true

    local undo_ftplugin = vim.b.undo_ftplugin or ''
    if undo_ftplugin ~= '' then
        undo_ftplugin = undo_ftplugin .. ' | '
    end
    vim.b.undo_ftplugin = undo_ftplugin
        .. 'call nvim_buf_del_user_command(bufnr(), "FileMeetingAiSummary") | unlet! b:meeting_filer_command'
end

-- vim-markdown is lazy-loaded on FileType, so its ftplugin fires AFTER ours
-- and overrides gx with a syntax-based opener that breaks under Treesitter
-- (synID() returns nothing, so it always reports "not on a link").
-- Defer our mapping via vim.schedule() so it runs after vim-markdown has
-- loaded, restoring Neovim's Treesitter-aware vim.ui._get_urls() path.
local bufnr = vim.api.nvim_get_current_buf()
vim.schedule(function()
    vim.keymap.set('n', 'gx', function()
        -- Force a full parse so injected language trees (markdown_inline) are
        -- available; vim.ui._get_urls() needs those to find the url metadata.
        local parser = vim.treesitter.get_parser(bufnr)
        if parser then
            parser:parse(true)
        end
        for _, url in ipairs(vim.ui._get_urls()) do
            local cmd, err = vim.ui.open(url)
            local rv = cmd and cmd:wait(1000) or nil
            if cmd and rv and rv.code ~= 0 then
                err = ('vim.ui.open: command %s (%d): %s'):format(
                    (rv.code == 124 and 'timeout' or 'failed'),
                    rv.code,
                    vim.inspect(cmd.cmd)
                )
            end
            if err then
                vim.notify(err, vim.log.levels.ERROR)
            end
        end
    end, { buf = bufnr, desc = 'Opens filepath or URI under cursor with the system handler' })
end)
