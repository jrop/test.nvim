# test.nvim

[![CI](https://github.com/jrop/test.nvim/actions/workflows/ci.yml/badge.svg)](https://github.com/jrop/test.nvim/actions/workflows/ci.yml)

Test helpers for Neovim plugins. A spec starts a second Neovim as a child
process, drives it over RPC the way a user would, and checks the results with
assertions whose every failure prints a diff.

```lua
-- spec/typing_spec.lua
local Test = require 'test'
local describe, it = Test.describe, Test.it
local Nvim, assert = Test.Nvim, Test.assert

describe('typing', function()
  it('inserts text', function()
    local nv = Nvim.start { columns = 80, rows = 24 }
    nv:input 'ihello<Esc>'
    assert.deep_equal(nv:run(function() return vim.api.nvim_buf_get_lines(0, 0, -1, false) end), { 'hello' })
    nv:stop()
  end)
end)
```

```sh
nvim --clean -l lua/test/init.lua   # or the vendored copy: lua/<plugin>/vendor/test.lua
```

## Install

Vendor test.nvim into your plugin with
[nvim-bundle](https://github.com/jrop/nvim-bundle#install), as a dev dependency
so that nothing built from your plugin ships it:

```sh
nvim-bundle install --dev jrop/test.nvim test
```

This writes `lua/<your-plugin>/vendor/test.lua` and records the release it used
in `nvim-bundle.json`. See [Vendor the library](docs/how-to.md#vendor-the-library)
for pinning a release and the nvim-bundle version it needs.

The vendored library is one file. Required, it returns the
child harness (`Nvim`), the assertions (`assert`), and the spec API
(`describe`, `it`, `pending`, `before_all`, `after_all`, `before_each`,
`after_each`). Run with `nvim -l`,
it finds and runs your specs, so a plugin's tests need nothing but Neovim.
With `--isolate file` or `--isolate case`, it runs them in parallel processes,
so a case that crashes or hangs fails alone instead of killing the run.

## Documentation

The documentation follows [Diátaxis](https://diataxis.fr/), so each document
has one job:

| Document | Read it when you want to |
| --- | --- |
| [Tutorial](docs/tutorial.md) | learn the library by writing your first spec, step by step |
| [How-to guides](docs/how-to.md) | get a specific task done: vendor the library, run part of the suite, wait for a plugin, check an error |
| [Reference](docs/reference.md) | look up exactly what a function takes, returns, and raises |
| [Explanation](docs/explanation.md) | understand why the library is shaped the way it is |

## Requirements

- Neovim 0.10 or newer. CI runs the specs on 0.10, 0.11, 0.12, 0.13, and nightly.
- LuaJIT, as embedded in Neovim.

## Development

Tasks run through [mise](https://mise.jdx.dev/): `mise run ci` checks
formatting, type-checks with `emmylua_check`, and runs the specs on each
Neovim version in the test grid. See
[AGENTS.md](AGENTS.md) for the full list.
