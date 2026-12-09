# rune

the commands the assistant suggests, as things you act on. wraith finds them in the conversation and edits, runs or shows one; rune decides how you reach them: the command, its words and the pickers.

rune ships with wraith and loads through Shroud. without it wraith has no `/blocks` command, and enter on a response opens nothing.

## the command

`/blocks` lists every command the assistant suggested and that can still be run, numbered as the conversation numbers them. a fence that holds source, data or output is never listed. choosing one asks what to do with it:

| choice | what it does |
| --- | --- |
| edit | opens the command in your editor; saving stages it in the scratch shell |
| run | shows the command for review, runs it once you approve and captures what it prints |
| view | shows the whole command |

when the conversation suggests a single command, the list is skipped.

the words after the command say the same without a picker, in any order:

| words | meaning |
| --- | --- |
| a number | the block with that number, as the conversation shows it |
| `edit`, `run`, `view` | what to do with the chosen block |
| `here` | only the commands of the response selected in the conversation |

`/blocks run 2` runs the second suggested command, `/blocks view` lists the commands and shows the chosen one, and `/blocks here` is what enter does on a response in the conversation. wraith's leader key followed by `b` runs `/blocks`.

running a command is wraith's own approval: rune never runs anything itself, and a command started by hand while the assistant is answering waits for the answer to end.

## options

```lua
require("shroud").setup({
  { "erdajt/rune.wraith", opts = { action = "run" } },
})
```

| option | meaning |
| --- | --- |
| `action` | `edit`, `run` or `view`: do this with the chosen block without asking; unset asks |

requires a wraith with `wraith.capabilities.blocks` and `wraith.capabilities.dialogs`.

## development

format lua with [stylua](https://github.com/JohnnyMorganz/StyLua) using the repository's [configuration](stylua.toml).
