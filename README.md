# tern-sidebar

Status dots for the side tabs of [Tern](https://stencil.so/tern). Each tab shows one small dot
in place of the program icon, so a long list of coding agents reads at a glance: who works, who
waits for you, who failed and who is done.

![tern-sidebar: six side tabs; dots turn blue, amber, green and red as agents work, wait, finish and fail, and the green dot clears when its tab is opened](docs/demo.gif)

| Dot | Meaning |
| --- | --- |
| Blue | Working: an agent mid-turn, or a shell command that runs. |
| Amber | Needs you: the agent asks a question or wants a permission, or the program rang the bell. |
| Red | Failed: a failed turn, a failed command, or a program that exited with an error. |
| Green | Finished while you were elsewhere. It clears when you open the tab. |
| None | Idle, or you have seen the result. |

Tern itself draws these states as a small badge in the corner of the program icon, and in 0.9.40
it draws nothing for a turn that finished while you were away. The plugin makes the state the
only mark on the row and adds that fourth one.

## Install

```sh
tern plugin install github.com/s4ff0x/tern-sidebar
```

Needs Tern 0.9.40 or newer with side tabs on: Settings › Appearance › Interface style › Tabs, or
**Toggle tab orientation** (⇧⌘S). Tested on macOS with [omp](https://omp.sh) agents and plain
shells.

- Update: run the install command again with `--force`.
- Remove: `tern plugin remove tern-sidebar`.

## Try it without an agent

Run this in one tab and switch to another. The dot is blue for five seconds, then green until
you come back:

```sh
printf '\033]7501;state=working\007'; sleep 5; printf '\033]7501;state=done\007'; sleep 60
```

Any program that reports its state to Tern gets the dots: omp does it out of the box, and other
programs can send the same
[Program Status Protocol](https://www.superlogical.com/rex/docs/build/program-status) reports
(OSC 7501) as the line above.

To see every state at once, run the script that made the picture above. It opens a "Dots demo"
session with six fake agents:

```sh
sh "$(tern plugin dir)/tern-sidebar/docs/fake-agents.sh"
```

## Colors

The four colors are CSS variables on `#sidebar`. To change them, set them in a
[CSS theme](https://docs.stencil.so/tern/guides/themes.html) (`<config>/themes/<name>.css`),
which loads after every plugin:

```css
@import "titanium";

#sidebar {
  --sidebar-dot-working: #3b9eff;
  --sidebar-dot-waiting: #f5a524;
  --sidebar-dot-failed: #f04438;
  --sidebar-dot-done: #22c55e;
}
```

## How it works

Two small files, no settings and no stored state.

- `sidebar.css` hides the program icon of each side tab and turns its slot into a 6 px dot.
  Tern marks that slot with `data-st` (`working`, `waiting`, `bell`, `failed`), and the sheet
  gives each value a color.
- `window.luau` adds the green dot. Tern puts no mark in the page for a finished turn, but it
  keeps an "unseen alert" on the pane. On focus changes and on agent and command events the
  plugin reads the panes and writes one CSS rule for each pane with an unseen alert. Tern clears
  the alert when you open the tab, and the rule goes with it.

## Limits

- The dots depend on Tern's markup (`.tn-dk-c`, `data-st`, `data-pane`). Tern's plugin guide
  lists these selectors, but they have changed: 0.9.40 stopped setting `data-st='done'`, and the
  green dot was gone until the plugin changed. If a dot is missing after a Tern update, run the
  script above and please [open an issue](https://github.com/s4ff0x/tern-sidebar/issues) with
  `tern --version`.
- Side tabs only. The horizontal tab bar keeps Tern's icons and badges.
- The program icons in the side tabs are hidden: the dot uses their place.
- A split tab shows one dot for all of its panes.
- The green dot needs the plugin's Luau half, which does not run in Tern's web client. The other
  three colors are plain CSS and work there.
- Not tested on Linux, Windows or iOS.

Why I wrote it: [mendelson.dev/work/tern-sidebar](https://mendelson.dev/work/tern-sidebar/).

## License

[MIT](LICENSE)
