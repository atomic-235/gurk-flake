# gurk-flake

[gurk-rs](https://github.com/boxdot/gurk-rs) patched with vim-like modal
keybindings and leader/multi-key sequences (`space e`, `space p`, ...),
built static and published as a single release binary.

The patch lives in `modal-keybindings.patch`. The main changes:

- `modal_keybindings = true` config option enables Insert/Normal modes.
  Gurk starts in Insert mode; `esc` enters Normal mode, `i`/`a`/`shift-i`/`shift-a`
  return to Insert mode, `h`/`j`/`k`/`l` move the cursor or select messages,
  `shift-j`/`shift-k` scroll a selected message taller than the messages pane,
  and `space e` toggles the channel list, `space p` opens the channel picker,
  `space m` toggles mute.
- Long messages are no longer truncated with `[...]`; a selected tall message
  scrolls line by line with `shift-j`/`shift-k` in Normal mode.
- Keybinding entries accept whitespace-separated key sequences, e.g.
  `"space e" = "toggle_channel_list"`.
- New commands: `enter_normal_mode`, `enter_insert_mode`, `append_insert_mode`,
  `insert_mode_at_start`, `insert_mode_at_end`, and `scroll messages up|down line`.
- The input box title shows `[INSERT]` or `[NORMAL]` when modal keybindings are enabled.

Without `modal_keybindings = true` the original gurk keybinding behavior is unchanged.

## Packages

| Attribute | Contents |
|---|---|
| `packages.x86_64-linux.default` | the published static binary |
| `packages.x86_64-linux.gurk` | alias of `default` |
| `packages.x86_64-linux.static` | the patched `pkgsStatic.gurk-rs` build CI publishes |

`overlays.default` provides `pkgs.gurk`.

## Usage

```nix
{
  inputs.gurk-flake.url = "github:atomic-235/gurk-flake";
  inputs.gurk-flake.inputs.nixpkgs.follows = "nixpkgs";
}
```

```nix
home.packages = [ inputs.gurk-flake.packages.${pkgs.system}.default ];
```

## Updates

CI runs weekly (Monday 06:00 UTC): resolve the newest upstream gurk-rs
release tag, update `version.json`, build the static binary, upload
`gurk-linux-x86_64`, verify the flake can fetch it, commit and tag
`v<version>`, and open an issue if the patch no longer applies.

Supported: `x86_64-linux`.
