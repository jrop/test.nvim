local Test = require 'test'
local describe, it = Test.describe, Test.it
local assert = Test.assert

describe('drain', function()
  it('runs the work queued so far, in order, and leaves later work queued', function()
    local ran = {}
    vim.schedule(function()
      ran[#ran + 1] = 'first'
      vim.schedule(function() ran[#ran + 1] = 'queued by first' end)
    end)
    vim.schedule(function() ran[#ran + 1] = 'second' end)
    assert.deep_equal(ran, {})

    Test.drain()
    assert.deep_equal({ ran[1], ran[2] }, { 'first', 'second' })

    Test.drain()
    assert.deep_equal(ran, { 'first', 'second', 'queued by first' })
  end)

  it('waits for queued work however long it takes', function()
    local finished = false
    vim.schedule(function()
      vim.uv.sleep(1200)
      finished = true
    end)
    Test.drain()
    assert.equal(finished, true)
  end)
end)
