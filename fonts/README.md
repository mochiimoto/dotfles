# Fonts

The current configuration requests **JetBrainsMono Nerd Font** in Kitty and Fuzzel. This repository does not bundle font binaries.

Install a Nerd Font package from your distribution's trusted repositories, or obtain the font from the official Nerd Fonts project and follow its installation instructions. Avoid downloading font archives from random mirrors.

After installing, refresh the font cache if your distribution requires it:

```sh
fc-cache -f
fc-match "JetBrainsMono Nerd Font"
```

If you prefer another font, update `font_family` in `~/.config/kitty/kitty.conf` and `font` in `~/.config/fuzzel/fuzzel.ini`.
