#!/usr/bin/env python3
"""Link plain dotfiles; back up replaced files. Does not install packages."""
from pathlib import Path
import datetime
import os
import platform
import shutil

root = Path(__file__).resolve().parent
home = Path.home().resolve()
os_name = 'macos' if platform.system() == 'Darwin' else 'debian'
if platform.system() not in ('Darwin', 'Linux'):
    raise SystemExit('Supported platforms: macOS and Debian Linux')
backup = home / '.dotfiles-backups' / ('native-' + datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f'))

def preserve(target):
    if target.exists() or target.is_symlink():
        saved = backup / target.relative_to(home)
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(target), str(saved))
    target.parent.mkdir(parents=True, exist_ok=True)

def link(source, relative):
    target = home / relative
    if target.is_symlink() and target.resolve() == source.resolve():
        return
    preserve(target)
    target.symlink_to(os.path.relpath(source, target.parent))
    print('Linked', relative)

def write(relative, content):
    target = home / relative
    if not target.is_symlink() and target.exists() and target.read_text() == content:
        return
    preserve(target)
    target.write_text(content)
    print('Wrote', relative)

for source, target in {
    'zshenv': '.zshenv', 'zprofile': '.zprofile', 'zshrc': '.zshrc',
    'gitconfig': '.gitconfig', 'aphrodite.zsh-theme': '.zsh/aphrodite.zsh-theme',
    'nvim': '.config/nvim', 'helix': '.config/helix',
}.items():
    link(root / 'common' / source, target)

ghostty = f'config-file = {root}/common/ghostty.conf\ncommand = /bin/zsh -l\n'
if os_name == 'macos':
    ghostty += f'config-file = {root}/macos/ghostty-macos.conf\n'
write('.config/ghostty/config', ghostty)
# Keep this Mac's existing TLS setup. Other machines default to sharing off.
zellij = (root / 'common/zellij.kdl').read_text().replace('@HOME@', str(home))
if os_name != 'macos' or not (home / '.config/zellij/certs/localhost+5.pem').exists():
    zellij = '\n'.join(line for line in zellij.split('\n') if not line.startswith('web_server_'))
    zellij = zellij.replace('web_server true', 'web_server false').replace('web_sharing "on"', 'web_sharing "off"')
write('.config/zellij/config.kdl', zellij)
# Detach the optional Nix CLI's config from Home Manager too.
nix_config = home / '.config/nix/nix.conf'
if nix_config.is_symlink() and str(nix_config.resolve()).startswith('/nix/store/'):
    write('.config/nix/nix.conf', nix_config.read_text())
# Herdr local plugins live in the repo but must be linked once per machine.
herdr = shutil.which('herdr')
plugins = home / '.config/herdr/local-plugins'
if herdr and plugins.is_dir():
    import json, subprocess
    listed = subprocess.run([herdr, 'plugin', 'list'], capture_output=True, text=True).stdout
    for plugin in sorted(p for p in plugins.iterdir() if (p / 'herdr-plugin.toml').exists()):
        if str(plugin) in listed:
            continue
        r = subprocess.run([herdr, 'plugin', 'link', str(plugin)], capture_output=True, text=True)
        print('Linked herdr plugin', plugin.name if r.returncode == 0 else f'{plugin.name} FAILED: {r.stderr.strip() or r.stdout.strip()}')
if backup.exists():
    print('Previous files saved to', backup)
