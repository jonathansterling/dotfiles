return {
	"vim-test/vim-test",
  lazy = false,
  config = function()
    vim.g['test#custom_strategies'] = {
      floaterm_never = function(cmd) vim.cmd('FloatermNew --autoclose=never ' .. cmd) end,
    }
    vim.g['test#strategy'] = 'floaterm_never'
  end,
}
