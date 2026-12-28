# venule-vue

Vue for [Venule](https://github.com/venule-editor/venule).

```sh
ven plugin add venule-editor/venule-plugin-vue
```

It needs a Venule with [this change](https://github.com/venule-editor/venule/pull/26).

It brings colours for the template, script and style of a component, tags that close themselves, types and completion in all three, and these commands:

| Keys | What they do |
| --- | --- |
| `Space a n` | new component |
| `Space a j` | go to the next block: script, template, style |
| `Space a f` | format, with [Prettier](https://prettier.io) if the project has it, otherwise through the server |

`gd` goes from a component or a prop to where it is defined, and `Space l n` renames in the script and the template together. `g c` comments out with what fits the place.

`vue`, `props`, `emits`, `model`, `ref`, `comp`, `watch`, `mounted`, `vfor`, `vif`, `slot` and `style` and then `Tab` are snippets.

Add these to it:

- [venule-plugin-js](https://github.com/venule-editor/venule-plugin-js) for `.ts` and `.js` files, the linter, the type check and the scripts of `package.json`
- [venule-plugin-html](https://github.com/venule-editor/venule-plugin-html) for Emmet with `Space a e`
- [venule-plugin-css](https://github.com/venule-editor/venule-plugin-css) for `.css` and `.scss` files, and for colours with `Space a h`

## Language server

```sh
npm install -g @vue/language-server typescript-language-server typescript@6
```

Vue needs two servers: its own for the template and the style, and TypeScript's for the types. Venule starts both and asks for each of them once per folder. `Space l g` shows what a server says if it does not start.

## Settings

```toml
[plugins.venule-vue]
server = "off"          # without the language server
```

Shortcuts can be changed too, see [Plugins](https://github.com/venule-editor/venule/blob/main/docs/plugins.md#your-settings).

## Work on it

```sh
ven plugin add ~/code/venule-plugin-vue     # links your folder
ven plugin test ~/code/venule-plugin-vue    # runs the tests
```
