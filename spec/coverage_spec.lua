local Test = require 'test'
local describe, it = Test.describe, Test.it
local assert = Test.assert

local coverage = require 'test.coverage'

--- Start a run and write `text` into its directory, as a process would when
--- it exits.
--- @param text string
local function run_with_file(text)
  coverage.start()
  local chunk = coverage.argv()[2] or ''
  local dir = chunk:match '__test_coverage_dir = "([^"]+)"' or error 'coverage: no run directory'
  vim.fn.writefile({ text }, dir .. '/1.json')
end

describe('coverage', function()
  it('skips a process file that a crash truncated', function()
    run_with_file '[["/a.lua", [1'
    local run = coverage.stop()
    assert.equal(#run, 1)
  end)

  it('reports a process file that is JSON of the wrong shape', function()
    run_with_file '[["/a.lua", ["one"]]]'
    local ok, err = pcall(coverage.stop)
    assert.equal(ok, false)
    assert.contains(tostring(err), '1.json: [1][2][1]: expected integer, got "one"')
  end)
end)
