# tsukuboshi/homebrew-tap

Homebrew formulae for tools by tsukuboshi.

## Install

```sh
brew install tsukuboshi/tap/<formula>
```

Homebrew adds this tap first, and trusts only the formula it installs.
`brew upgrade <formula>` installs a newer release later. To install by the
short name after `brew tap tsukuboshi/tap`, trust the formula first:

```sh
brew trust --formula tsukuboshi/tap/<formula>
```

In a `Brewfile` for `brew bundle`:

```ruby
tap "tsukuboshi/tap"
brew "tsukuboshi/tap/<formula>"
```

| Formula | What it installs | Platforms |
| --- | --- | --- |
| `ccdig` | The prebuilt binary of each [ccdig](https://github.com/tsukuboshi/ccdig) release | macOS on Apple silicon |

## License

[MIT](LICENSE)
