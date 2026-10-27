-- Filetype detection configurations

vim.filetype.add({
  extension = {
    ['tfstate'] = 'json',
    ['tfvars'] = 'terraform',
  },
  pattern = {
    ['.*%.tfstate%.backup'] = 'json',
    ['.*%.tfstack%.hcl'] = 'terraform',
    ['.*%.tfdeploy%.hcl'] = 'terraform',
  },
})

-- Jenkins (Groovy)
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  group = vim.api.nvim_create_augroup('jenkins-filetype', { clear = true }),
  pattern = 'Jenkinsfile*',
  callback = function()
    vim.bo.filetype = 'groovy'
  end,
})
