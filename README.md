# termux-theme

A fully customizable interface for **Termux**: banner, prompt, color schemes,
fonts, aliases, profiles — all from one interactive menu.

Created by [VisaneYTB](https://github.com/VisaneYTB).

## Features

- Ready-made themes (hacker, kali, dracula, nord, gruvbox, tokyo, …) and a slideshow to preview them
- Customizable banner: text, font, gradient, frame, logo, tagline, animation
- Prompt styles (box, round, kali, powerline, …) with git branch, duration, exit status
- Termux settings: color schemes, Nerd Fonts, extra keys, cursor, behavior
- Aliases, shell options, history, profiles (save / load / export / import)
- Built-in **update** option that checks this repository

## Install

```bash
pkg install -y git
git clone https://github.com/VisaneYTB/termux-theme
cd termux-theme
bash install.sh
```

Then fully close Termux and reopen it. Type `theme` to open the menu.

## Update

Open the menu (`theme`) and choose **9) Update**. It tells you if you are
already up to date, or asks whether to install the new version. Your settings
are kept.

## Uninstall

`theme` → **Tools** → **Uninstall (old .zshrc)** restores your original `.zshrc`.

## Notes

- The update option downloads and runs `install.sh` from this repository. Only
  accept updates from a repository you trust.
- The `powerline` prompt style needs a Nerd Font (menu: Termux settings → Nerd Font).

## License

MIT — see [LICENSE](LICENSE).
