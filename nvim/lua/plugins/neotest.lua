local function run_folder(dir)
  local path = vim.fn.fnamemodify(dir, ":p"):gsub("/$", "")
  require("neotest").run.run(path)
end

local function prompt_and_run_folder()
  vim.ui.input({ prompt = "Test folder: ", default = vim.fn.expand("%:.:h") .. "/", completion = "dir" }, function(dir)
    if dir and dir ~= "" then
      run_folder(dir)
    end
  end)
end

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      -- Each adapter only picks up projects that list its runner in package.json
      "nvim-neotest/neotest-jest",
      "marilari88/neotest-vitest",
    },
    cmd = { "Neotest", "TestFolder" },
    keys = {
      { "<leader>tt", function() require("neotest").run.run() end, desc = "Run nearest test" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%:p")) end, desc = "Run tests in file" },
      { "<leader>td", function() require("neotest").run.run(vim.fn.expand("%:p:h")) end, desc = "Run tests in file's folder" },
      { "<leader>tD", prompt_and_run_folder, desc = "Run tests in folder..." },
      { "<leader>ta", function() require("neotest").run.run(vim.fn.getcwd()) end, desc = "Run all tests" },
      { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Re-run last tests" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop tests" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Show test output" },
      { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle test output panel" },
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-vitest"),
          require("neotest-jest"),
        },
      })

      vim.api.nvim_create_user_command("TestFolder", function(opts)
        run_folder(opts.args)
      end, { nargs = 1, complete = "dir", desc = "Run the tests in a folder" })
    end,
  },
}
