--- Run the work already queued with `vim.schedule` in this process. Under
--- `nvim -l`, queued callbacks run only inside a call such as `vim.wait`, and
--- they run in order, so a callback queued now runs after all of them. There is
--- no time limit, because that callback always gets its turn.
return function()
  local drained = false
  vim.schedule(function() drained = true end)
  vim.wait(2 ^ 31 - 1, function() return drained end)
end
