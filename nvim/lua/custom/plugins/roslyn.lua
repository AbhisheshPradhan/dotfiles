-- C# language server (Microsoft Roslyn). Server: dotnet tool install -g roslyn-language-server --prerelease
vim.pack.add { 'https://github.com/seblyng/roslyn.nvim' }
require('roslyn').setup {}
