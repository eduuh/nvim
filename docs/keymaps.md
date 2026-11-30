# Keymap reference — practice guide

A printable workflow-oriented cheat sheet for this Neovim 0.12 config.
Mixes built-in defaults (what every nvim user should eventually internalize)
with the custom bindings this config adds. Use it to practice one section at
a time until the motions feel automatic.

> Leader = `Space`, LocalLeader = `\`.

---

## 1. Motions you should be automatic at

Default Vim motion set. If any of these feels slow, drill them first — nothing
else pays off until these are reflex.

| Key | Action |
|-----|--------|
| `h j k l` | Left / down / up / right |
| `w W` | Next word start (word / WORD) |
| `b B` | Prev word start |
| `e E` | Next word end |
| `0` | First column |
| `^` | First non-blank |
| `$` | End of line |
| `g_` | End of line, non-blank |
| `gg` / `G` | File start / end |
| `{` / `}` | Prev / next paragraph |
| `(` / `)` | Prev / next sentence |
| `H M L` | Viewport top / middle / bottom |
| `zz zt zb` | Center / top / bottom the cursor line |
| `<C-u>` / `<C-d>` | Half-page up / down |
| `<C-b>` / `<C-f>` | Full-page up / down |
| `<C-e>` / `<C-y>` | Scroll one line |
| `f{c}` / `F{c}` | Next / prev char on line |
| `t{c}` / `T{c}` | Till next / prev char |
| `;` / `,` | Repeat / reverse last f/t |
| `%` | Jump to matching pair (matchit) |
| `*` / `#` | Search word under cursor forward / back |
| `n` / `N` | Repeat / reverse last search |

### Jumplist & changelist
| Key | Action |
|-----|--------|
| `<C-o>` | Jumplist back |
| `<C-i>` | Jumplist forward |
| `g;` | Changelist back |
| `g,` | Changelist forward |

> This config has `jumpoptions+=view` → jumplist navigation restores your
> viewport, not just the cursor row.

### Marks
| Key | Action |
|-----|--------|
| `m{a-z}` | Set local mark |
| `m{A-Z}` | Set global mark (cross-file) |
| `` `{a-z} `` | Jump to mark |
| `''` | Jump to last position |
| `` `` `` | Same |

---

## 2. Text objects

Text objects combine with operators. `d`, `c`, `y`, `v` all take them.
Shape: `<op>{i|a}<object>` where `i` = inner, `a` = outer (includes surround).

### Built-in
| Object | Inner / outer |
|--------|---------------|
| `w` | word |
| `W` | WORD (whitespace-delimited) |
| `s` | sentence |
| `p` | paragraph |
| `"` `'` `` ` `` | quoted string |
| `(` `)` `b` | parens / round brackets |
| `[` `]` | square brackets |
| `{` `}` `B` | curly braces |
| `<` `>` | angle brackets |
| `t` | xml tag contents |

---

## 3. Editing (operators + intent)

| Key | Action |
|-----|--------|
| `i I` | Insert before cursor / line start |
| `a A` | Append after cursor / line end |
| `o O` | New line below / above |
| `x` | Delete char under cursor |
| `X` | Delete char before cursor |
| `r{c}` | Replace one char |
| `R` | Enter replace mode |
| `d{motion}` | Delete motion (`dd` line, `D` to EOL) |
| `c{motion}` | Change motion (`cc` line, `C` to EOL) |
| `y{motion}` | Yank motion (`yy` line, `Y` to EOL) |
| `p` / `P` | Paste after / before cursor |
| `u` | Undo |
| `<C-r>` | Redo |
| `.` | Repeat last change |
| `>{motion}` / `<{motion}` | Shift indent |
| `={motion}` | Auto-indent |
| `gu{motion}` / `gU{motion}` | Lowercase / uppercase |
| `~` | Toggle case |
| `J` | Join line with next |
| `gJ` | Join without space |

### Visual mode tricks
| Key | Action |
|-----|--------|
| `v V <C-v>` | Visual char / line / block |
| `gv` | Re-select last visual |
| `o` | Swap cursor end in visual |
| `:'<,'>s//…` | Substitute in selection |

### Surround (nvim-surround)
| Key | Action |
|-----|--------|
| `ys{motion}{char}` | Add surround |
| `cs{old}{new}` | Change surround |
| `ds{char}` | Delete surround |
| `yss{char}` | Surround whole line |
| `S{char}` | Surround visual selection |

Examples: `ysiw"` quotes the word. `cs"'` changes double to single. `ds(` deletes parens.

---

## 4. Find, navigate, jump

### Fuzzy finder (fzf-lua)
| Key | Action |
|-----|--------|
| `<C-p>` | Find files |
| `<leader>ff` | Find files (alt) |
| `<leader>fw` | Live grep across project |
| `<leader>rf` | Recent files |
| `<leader>fr` | Registers |
| `<leader>wd` | Workspace diagnostics |
| `<leader>ql` | Quickfix list |
| `<leader>qs` | Quickfix stack |

Inside the fzf picker:
- `<C-q>` — select all + accept (send to quickfix)
- `<C-s>` / `<C-v>` — open in h-split / v-split
- `<C-h>` — toggle hidden files

### Flash (motion on steroids)
| Key (n/x/o) | Action |
|-------------|--------|
| `s` | Flash jump anywhere on screen |
| `r` (op-pending) | Remote flash (operate on distant text) |
| `<C-s>` (cmdline) | Toggle flash search |

**Practice drill**: instead of hunting with `f{c};;;`, do `s{c}{c}` to jump
two chars anywhere. Much faster once your fingers commit.

### File explorer (oil.nvim)
| Key | Action |
|-----|--------|
| `;;` | Open oil in current file's directory |
| `-` (inside oil) | Go up a directory |
| `<CR>` (inside oil) | Enter file / dir |
| `g?` (inside oil) | Show all oil bindings |

Oil replaces netrw — `nvim .` on a directory also lands in an oil buffer
that you can edit like text (create files by adding lines, rename by
editing, delete by removing lines, `:w` applies).

### Quickfix & location list
| Key | Action |
|-----|--------|
| `;n` | Next quickfix entry |
| `;p` | Prev quickfix entry |
| `:copen` | Open quickfix window |
| `:cclose` | Close quickfix window |

---

## 5. LSP workflows

All LSP keymaps are buffer-local (only active when a server is attached).

### Navigation
| Key | Action |
|-----|--------|
| `gd` | Definitions (fzf) |
| `gD` | Declarations (fzf) |
| `gr` | References (fzf) |
| `gi` | Implementations (fzf) |
| `gt` | Type definitions (fzf) |
| `grt` | Type definition (built-in, 0.12 default) |
| `gS` | Document symbols (fzf) |
| `<leader>ws` | Workspace symbols (fzf) |
| `gO` | Document symbol outline (built-in) |

### Info / actions
| Key | Action |
|-----|--------|
| `K` | Hover docs |
| `grn` | Rename (0.11 built-in default) |
| `gra` | Code action (0.11 built-in default) |
| `grx` | Run code lens (0.12 built-in default) |
| `<leader>lr` | Restart LSP |

> Built-in defaults `grn`/`gra`/`grr`/`gri`/`grt`/`grx` use `vim.ui.select`
> which is taken over by fzf-lua when fzf is loaded — so you get fzf pickers
> for them automatically.

### Diagnostics
| Key | Action |
|-----|--------|
| `[d` / `]d` | Prev / next diagnostic (built-in) |
| `ge` | Workspace diagnostics (fzf) |
| `gE` | Document diagnostics (fzf) |
| `<leader>gd` | Document diagnostics (fzf) |
| `<leader>gw` | Workspace diagnostics (fzf) |
| `<leader>gW` | Workspace pull diagnostics |

> This config shows multi-line diagnostics via `virtual_lines` on the current
> line only — cleaner than stacked virtual text.

### Inlay hints & codelens
Inlay hints and codelens auto-enable on LSP attach — no keybind needed.
Use `grx` to run a codelens at the cursor.

---

## 6. Git workflows

### Gitsigns (buffer-local, activates on file open)
| Key | Action |
|-----|--------|
| `gn` / `gp` | Next / prev hunk |
| `gs` | Stage hunk |
| `gu` | Undo stage hunk |
| `gb` | Blame line |
| `gB` | Blame file |
| `<leader>gp` | Preview hunk |
| `<leader>gr` | Reset hunk |
| `gx` | Toggle deleted lines visible |

### Git pickers (fzf-lua)
| Key | Action |
|-----|--------|
| `<leader>gc` | Git commits |
| `<leader>gb` | Git branches |
| `<leader>gs` | Git stash |

### Lazygit & Diffview
| Key | Action |
|-----|--------|
| `;c` | Open LazyGit |
| `<leader>vd` | DiffviewOpen |
| `<leader>vh` | File history (current file) |
| `<leader>vb` | Branch history |
| `<leader>vc` | DiffviewClose |

---

## 7. Debugging (nvim-dap)

### Control
| Key | Action |
|-----|--------|
| `;d` | Continue (start session) |
| `;b` | Toggle breakpoint |
| `;B` | Set a conditional breakpoint |
| `;L` | Set a logpoint |
| `;e` | Choose exception break behavior |
| `;o` | Step over |
| `;i` | Step into |
| `;u` | Step out |
| `;t` | Terminate session |
| `<leader>d` | Dap commands picker (fzf) |
| `<leader>dw` | Watch the word or selected expression |
| `<leader>de` | Evaluate the word or selected expression |
| `<leader>rd` | Debug a Node-oriented current JS/TS/React file |
| `<leader>rD` | Pick and debug a package script |
| `<leader>rb` | Attach to a browser, prompting for its debugging port |

Breakpoint signs use `●`, conditional breakpoints use `◆`, rejected
breakpoints use `✘`, and the currently stopped line is marked with `▶` and a
highlighted background. While stopped, nvim-dap-virtual-text shows variable
values at the end of each line.

Breakpoints, conditions and logpoints persist per working directory under
`stdpath("state")/dap-breakpoints/`. They are saved when set with `;b`/`;B`/`;L`,
on write and on exit, and restored when the file is opened again.

### During an active session (dap-ui attached)
| Key | Action |
|-----|--------|
| `<Down>` | Step over |
| `<Right>` | Step into |
| `<Left>` | Step out |
| `<Up>` | Restart frame |

Launch configs come from `.vscode/launch.json` automatically (Nvim 0.12
handles JSONC). Without one, JS/TS gets Node launch/attach, direct
Chrome/Chromium/Edge launch, Chrome attach, Jest, and Vitest configurations
backed by Mason's `js-debug-adapter`. Browser discovery checks Linux commands,
common WSL paths, with `CHROME_PATH`, `CHROMIUM_PATH`, or `EDGE_PATH`
available as explicit overrides.

C and C++ get a codelldb "Launch executable" configuration that prompts for
the binary and its arguments; "Build and launch", which runs `make` when the
working directory has a Makefile and otherwise compiles the current file with
`-g -O0` (build errors land in the quickfix list and cancel the run); and an
"Attach to process" configuration with a process picker. `:CMakeDebug` builds
and debugs the selected CMake target.
Attaching to a process nvim did not start needs ptrace rights when
`kernel.yama.ptrace_scope` is 1: grant them to codelldb's `lldb-server` only
with `sudo setcap cap_sys_ptrace+ep <mason>/packages/codelldb/extension/lldb/bin/lldb-server`.
A codelldb update drops the capability; "Attach to process" warns when it is
missing and prints the command. Rust
debugging goes through rustaceanvim (`:RustLsp debuggables`, or the
`⚙︎ Debug` code lens). In the codelldb debug console, input is an lldb
command (`bt`, `frame variable`); prefix an expression with `?` to evaluate
it, e.g. `?a * 10`. Watches (`<leader>dw`) and `<leader>de` evaluate
expressions directly.

`<leader>rd` runs plain `.js`, `.mjs`, and `.cjs` files with Node (or Yarn's
project-aware Node runtime). Direct `.ts`, `.tsx`, and `.jsx` debugging
requires `tsx` to be installed in the project; npm, pnpm, and Yarn PnP
resolution are supported. A standalone plain JavaScript file falls back to
Node and its own directory. Bun run and package-script workflows still work,
but Bun debugging is intentionally blocked because js-debug cannot launch it
reliably. `<leader>rb` defaults to port `9222`.

For Rsbuild client applications, browser debugging is the primary workflow:
start the dev server, use `;d` and choose **Launch browser for dev server**,
then confirm or edit the URL (commonly `http://localhost:3000`). The launch
uses the nearest package root as `webRoot` with source maps enabled, so a
different Rsbuild port is supported without changing this config. Use
`<leader>rb` instead when attaching to an already-running Chrome or Edge
remote-debugging session; its port is the browser debugging port, not
necessarily the Rsbuild dev-server port.

### Log statements (nvim-chainsaw)
Inserts filetype-aware log lines (`console.log` in JS/TS, `print` in Lua, …)
below the cursor. All are dot-repeatable; `x` = also works on a visual selection.

| Key | Action |
|-----|--------|
| `<leader>Ll` | Log variable under cursor (n, x) |
| `<leader>Lo` | Log object, e.g. `JSON.stringify` (n, x) |
| `<leader>Lt` | Log type, e.g. `typeof` (n, x) |
| `<leader>La` | Assert variable (n, x) |
| `<leader>Le` | Emoji marker for control flow |
| `<leader>Lm` | Message log, cursor placed for text |
| `<leader>LT` | Timer: 1st call starts, 2nd logs elapsed |
| `<leader>Ld` | `debugger` statement |
| `<leader>Ls` | Stacktrace |
| `<leader>Lc` | Clear console |
| `<leader>Lr` | Remove all chainsaw logs (x: selected lines only) |

---

## 8. Testing (Jest and Vitest)

| Key | Action |
|-----|--------|
| `<leader>nn` | Run the nearest test |
| `<leader>nd` | Debug the nearest test |
| `<leader>nf` | Run the current test file |
| `<leader>na` | Run all project tests |
| `<leader>nw` | Watch the nearest test |
| `<leader>nW` | Watch the current test file |
| `<leader>nr` | Rerun failures in the active watch session |

Place the cursor inside an `it()` or `test()` block. Use `<leader>nn` for a
normal run or `<leader>nd` to stop at breakpoints inside that test. The runner
is selected from the nearest `package.json`: Vitest is preferred when both are
installed.

In Vitest or Jest watch mode, `<leader>nr` sends `f` to rerun failed tests.

### Package scripts

| Key | Action |
|-----|--------|
| `<leader>rs` | Pick and run a script from the nearest `package.json` |
| `<leader>rD` | Pick and debug a script from the nearest `package.json` |

### Coverage reports

Generate `coverage/lcov.info` with Jest or Vitest, then:

| Key | Action |
|-----|--------|
| `<leader>cl` | Load LCOV and show coverage gutters |
| `<leader>ct` | Toggle coverage signs |
| `<leader>cs` | Open coverage summary |

### HTTP requests (`*.http`, rest.nvim)

The nearest `.env` above the file (or `<name>.env` next to `<name>.http`) is
loaded automatically; `<leader>he` picks a different one.

| Key | Action |
|-----|--------|
| `<leader>hr` | Run request under cursor |
| `<leader>hR` | Rerun the last request |
| `<leader>ho` | Open the result pane |
| `<leader>he` | Select env file |
| `<leader>hl` | Show rest.nvim logs |

### Databases

| Key / command | Action |
|---------------|--------|
| `<leader>db` | Toggle Dadbod UI |
| `:DBUIAddConnection` | Add a saved connection |
| `:DB {url}` | Open a query using a database URL |

SQL, MySQL, and PL/SQL buffers use Dadbod schema completion through blink.cmp.
Prefer environment variables or Dadbod's saved connections; do not commit
credentials.

---

## 9. Folding (indent-based)

| Key | Action |
|-----|--------|
| `za` | Toggle fold at cursor |
| `zo` / `zc` | Open / close fold |
| `zO` / `zC` | Open / close recursively |
| `zM` / `zR` | Close / open all folds |
| `zj` / `zk` | Next / prev fold |
| `zm` / `zr` | One level more / less folded |

Folds follow indent level; everything starts open (`foldlevelstart=99`).

---

## 10. Windows, buffers, tabs

### Windows
| Key | Action |
|-----|--------|
| `<leader>q` | Quit the entire Neovim instance without saving (`:qa!`) |
| `<C-w>h/j/k/l` | Move between splits |
| `<C-w>s` / `<C-w>v` | Horizontal / vertical split |
| `<C-w>q` | Close split |
| `<C-w>=` | Balance split sizes |
| `<C-w>o` | Close all others |
| `<C-w>_` / `<C-w>|` | Max height / width |

### Buffers
| Key | Action |
|-----|--------|
| `<C-s>` | Save buffer (normal & insert) |
| `<BS>` | Alternate buffer (`:e #`) |
| `:bd` | Delete buffer |

---

## 11. Completion (blink.cmp, inside the menu)

| Key | Action |
|-----|--------|
| `<CR>` | Accept selection |
| `<Tab>` / `<S-Tab>` | Snippet forward / back |
| `<Up>` / `<Down>` | Select prev / next |
| `<C-p>` / `<C-n>` | Select prev / next |
| `<C-k>` | Toggle signature help |
| `<C-b>` / `<C-f>` | Scroll docs |
| `<C-e>` | Hide menu |

### Custom snippets

Repository snippets live in `snippets/<filetype>.lua` and are loaded
automatically by LuaSnip. `snippets/javascript.lua` is shared with
JavaScript React, TypeScript, and TypeScript React buffers.

| Key | Action |
|-----|--------|
| `<leader>se` | Open snippets for the current filetype |

For fast object logging, type `.Log` after an identifier or property chain:

```javascript
response.data.Log
```

Accept the snippet to produce:

```javascript
console.log("Log", response.data);
```

Other fast workflow snippets:

| Trigger | Result |
|---------|--------|
| `return expression;.LogR` | Extract, label with the function name, log, and return a temporary |
| `value.Logs` | Pretty-print an object with `JSON.stringify` |
| `rows.Table` | Display an array or object with `console.table` |
| `value.Dir` | Deep-inspect an object with colors in Node.js |
| `condition.Assert` | Assert an expression and select it for adding a comparison |
| `request.Await` | Assign an awaited value to an editable variable |
| `value.Return` | Convert the expression to `return value;` |
| `request.Catch` | Add a promise catch that logs and rethrows the error |
| `guard` | Insert an early-return guard clause |
| `trya` | Insert an async-aware try/catch with visible error handling |
| `fetchj` | Insert fetch, HTTP status checking, and JSON parsing |
| `bench` | Measure and log the duration of a block |
| `dbg` | Insert a `debugger;` breakpoint statement |
| `trace` | Insert a labeled `console.trace` |
| `timer` | Wrap a block with matching `console.time` calls |
| `promiseall` / `allsettled` | Await grouped promises with editable results |
| `abortctl` | Create an `AbortController` and signal |
| `resolves` / `rejects` | Add async Jest/Vitest expectations |
| `wsclient` / `wswatch` | Inspect explicit client traffic and lifecycle |
| `wssend` | Log and send an outbound client payload |
| `wsserver` / `wsserversend` | Inspect an existing Node server/socket |

WebSocket snippets are opt-in and add no dependency or global hook. Their logs
include `[filename]` labels, ISO timestamps, ready state, direction, payload,
errors, and close details. TypeScript/TSX also provides exact triggers
`interface`, `type`, `enum`, `asconst`, `satisfies`, and `typeguard`; these do
not load in plain JavaScript.

Add a snippet by returning another `s(...)` entry from the matching file:

```lua
s("trigger", {
  t("text before "),
  i(1, "editable placeholder"),
  t(" text after"),
})
```

Type `trigger`, select the snippet from completion, and use `<Tab>` /
`<S-Tab>` to move through placeholders. Friendly Snippets is also loaded, so
common community snippets remain available alongside repository snippets.

---

## 12. Misc workflows

### Agentic AI (Magenta)
| Key | Action |
|-----|--------|
| `<leader>mt` | Toggle Magenta sidebar |
| `<leader>mn` | Create a new thread |
| `<leader>mw` | Create a worktree orchestrator thread |
| `<leader>ma` | Abort the current operation |
| `<leader>mc` | Clear Magenta state |
| `<leader>mb` | Add current buffer to context |
| `<leader>mf` | Pick files to add to context |
| `<leader>mP` | Pick model profile |
| `<leader>mp` | Paste clipboard into Magenta (normal) / paste selection (visual) |
| `<leader>ms` | Toggle sandbox bypass for the current thread tree |

Set `ANTHROPIC_API_KEY` before starting Neovim, or select the `claude-max`
profile to authenticate with an Anthropic subscription.

### Todo comments (TODO / FIX / …)
| Key | Action |
|-----|--------|
| `]t` / `[t` | Next / prev TODO |
| `<leader>tt` | Fuzzy-find all TODOs |
| `<leader>tf` | Fuzzy-find TODOs & FIXes |

### Search & replace (grug-far)
| Key | Action |
|-----|--------|
| `<leader>sr` | Open grug-far (n/v) |

### Terminal (toggleterm)
| Key | Action |
|-----|--------|
| `<C-n>` | Toggle floating terminal |

### Diagnostics in cmdline
- `:messages` — show message history
- `:checkhealth` — run health checks (try `:checkhealth vim.lsp`)
- `:StartupProfile` — profile a separate startup and open a report
- `:StartupProfile!` — print a concise slow-entry summary (headless-friendly)

---

## 13. Defaults that pay off if you remember them

Underused Vim defaults worth drilling:

| Key | Action |
|-----|--------|
| `.` | Repeat last change |
| `@:` | Repeat last ex command |
| `q{c}` / `q` | Record macro / stop |
| `@{c}` / `@@` | Play macro / replay |
| `gv` | Re-select last visual range |
| `gi` (insert mode) | Resume at last insert position (overridden by LSP gi) |
| `g;` / `g,` | Changelist back / forward |
| `<C-a>` / `<C-x>` | Increment / decrement number |
| `g<C-a>` / `g<C-x>` | Sequential increment in visual |
| `ga` | Show char info (unicode point) |
| `gq{motion}` | Format motion |
| `gw{motion}` | Format w/o moving cursor |
| `gf` | Go to file under cursor |
| `gx` | Open URL / documentLink (overridden → gitsigns toggle_deleted here) |
| `guu` / `gUU` | Lowercase / uppercase line |
| `J` | Join lines |
| `&` | Repeat last `:s` |
| `ZZ` / `ZQ` | Save+quit / quit no save |

---

## 14. Conflicts with defaults this config opts into

Worth knowing what you **lose** by using this config:

| Default key | What it normally did | Now |
|-------------|---------------------|-----|
| `s` | Substitute char | Flash jump |
| `r` (op-pending) | Replace char in op | Flash remote (edge case) |
| `gr` | Virtual replace | LSP references via fzf |
| `gi` | Resume last insert | LSP implementations via fzf |
| `gx` | Open URL | Gitsigns toggle deleted |

Recovery if you need the original: `cl` for `s`, `cc` for `S`, `<C-o>` to
jump back to insert, `:browse start {url}` for URL open.

---

## Practice plan

1. **Week 1** — sections 1, 2, 3. Drill motions + text objects until operators feel natural.
2. **Week 2** — section 4. Internalize flash (`s{char}{char}` for any jump). Stop using `/`.
3. **Week 3** — section 5 (LSP). Rename (`grn`), code action (`gra`), references (`gr`), hover (`K`), hunk review (`gn`, `gp`, `gs`).
4. **Week 4** — section 6 (git) + section 8 (folds). Stage hunks from nvim instead of terminal.
5. **Ongoing** — section 7 when debugging, section 12 for the deep cuts.
