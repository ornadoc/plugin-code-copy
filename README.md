<p><a href="https://ornadoc.com"><img src="https://ornadoc.com/logo.svg" alt="Ornadoc" height="40"></a></p>

# code-copy

An [Ornadoc](https://ornadoc.com) plugin that adds a Copy button to every code block of a website.

```sh
orna plugin add https://github.com/ornadoc/plugin-code-copy
orna build site/ -o dist/    # every code block in dist/ now has the button
```

## Installation

You need the `orna` CLI, see [installing Ornadoc](https://github.com/ornadoc/ornadoc#install), plus `cat`. On Windows, run `orna` from Git Bash or WSL. Then:

```sh
orna plugin add https://github.com/ornadoc/plugin-code-copy   # or a local folder: orna plugin add ./plugin-code-copy
orna plugin list   # code-copy should be listed
```

`orna plugin add` copies the plugin into your plugins folder:

| System | Folder |
|--------|--------|
| Linux | `~/.config/orna/plugins/code-copy` |
| macOS | `~/Library/Application Support/orna/plugins/code-copy` |
| Windows | `%AppData%\orna\plugins\code-copy` |

Set `ORNA_PLUGINS=/path/to/folder` to use another folder, for example one in your project so CI uses the same plugins. Update with `orna plugin update code-copy`, remove with `orna plugin remove code-copy`.

## Usage

There is nothing to set up. The button shows when the pointer is over a code block, when you reach it with the Tab key, and always on touch screens. It is hidden in print.

- It works in websites (`orna build <folder>` and `orna preview`), not in single documents.
- Browsers only let a page copy on `https://` or `localhost`. On plain `http://` there is no button.
- Diagrams from the [mermaid plugin](https://github.com/ornadoc/plugin-mermaid) get no button, and neither does code on slides.

To leave the button out somewhere, put `class:no-copy` on the block around the code. It works on any block, for all the code in it, and needs an Ornadoc version with the `class:` option:

````md
::: container class:no-copy
```sh
make build
```
:::
````

To change how it looks, use the site's `custom.css`:

```css
main .code-copy > button { opacity: 1; background: var(--accent); }
```

## Documentation

- [code-copy plugin page](https://ornadoc.com/plugins/code-copy/)
- [All Ornadoc plugins](https://ornadoc.com/plugins/) and [how to write your own](https://ornadoc.com/dev/plugins/)

## Development

The self-test installs the plugin in a temporary folder and builds a small site. If it finds Chrome, or the one in `ORNA_CHROME`, it also clicks a button. It uses `orna` from your `PATH`, or the one in `ORNA`:

```sh
ORNA=/path/to/orna ./test.sh
```

## Security

Please report vulnerabilities privately through [GitHub's private vulnerability reporting](https://github.com/ornadoc/ornadoc/security/advisories/new), not in a public issue.

## License

MIT - see [LICENSE](LICENSE).
