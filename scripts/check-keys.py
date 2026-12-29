#!/usr/bin/env python3
"""Compare the master key table (references/keybinds.md) with real config files, and look for clashes.

  check-keys.py linux   [--home DIR]    hyprland.lua, kitty.conf, Neovim
  check-keys.py windows [--home DIR]    GlazeWM config, Windows Terminal settings
  check-keys.py macos   [--home DIR]    OmniWM settings.luau, kitty.conf if present
Without --home it checks the files bundled in assets/. With --home ~ it checks the installed ones.
For macos, --home is required: that config lives in its own repository.
Needs only Python 3 and, for Lua files, nvim.
"""
import json, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODS = ['ctrl', 'super', 'option', 'alt', 'shift', 'cmd']
ALIAS = {'control': 'ctrl', 'win': 'super', 'lwin': 'super', 'windows': 'super', 'command': 'cmd', 'return': 'enter',
         'escape': 'esc', 'grave': '`', 'oem_tilde': '`', 'comma': ',', 'oem_comma': ',', 'period': '.', 'oem_period': '.',
         'slash': '/', 'oem_question': '/', 'bracketleft': '[', 'bracketright': ']', 'leftbracket': '[', 'rightbracket': ']',
         'delete': 'del', 'backslash': '\\', 'mouse:272': 'mouse1', 'mouse:273': 'mouse2'}


def norm(combo):
    parts = [p.strip().lower() for p in re.split(r'\+(?!$)', combo.replace(' ', ''))]
    parts = [ALIAS.get(p, p) for p in parts]
    return '+'.join(sorted((p for p in parts if p in MODS), key=MODS.index) + [p for p in parts if p not in MODS])


def expand(cell):
    """`Super+{H,J}` or `Super+0`; {1-0} means 1..9 then 0. Several alternatives are separate code spans."""
    out = []
    for span in re.findall(r'`` ?(.+?) ?``|`([^`]+)`', cell):
        s = span[0] or span[1]
        m = re.search(r'\{(.+?)\}', s)
        if not m:
            out.append(norm(s)); continue
        body = m.group(1)
        items = list('1234567890') if body == '1-0' else list('123456789') if body == '1-9' else body.split(',')
        out += [norm(s[:m.start()] + i + s[m.end():]) for i in items]
    return out


def table(section, column):
    text = open(os.path.join(ROOT, 'references', 'keybinds.md'), encoding='utf-8').read()
    part = re.search(r'^## ' + re.escape(section) + r'\n(.*?)(?=^## |\Z)', text, re.S | re.M).group(1)
    rows = [[c.strip() for c in re.split(r'(?<!\\)\|', l.strip().strip('|'))] for l in part.splitlines() if l.startswith('|')]
    i = rows[0].index(column)
    return [(k, r[0]) for r in rows[2:] for k in expand(r[i])]


def lua(code, *args):
    with tempfile.NamedTemporaryFile('w', suffix='.lua', delete=False) as f:
        f.write(code)
    try:
        r = subprocess.run(['nvim', '--clean', '-l', f.name, *args], capture_output=True, text=True, timeout=30)
        if r.returncode:
            sys.exit('cannot read ' + args[0] + ': ' + r.stderr.strip())
        return (r.stdout + r.stderr).splitlines()
    finally:
        os.unlink(f.name)


def hyprland(path):
    """Run the config with a stand-in for Hyprland's API that only writes down the binds."""
    return [norm(l[5:]) for l in lua('''
local any; any = setmetatable({}, { __index = function() return any end, __call = function() return any end })
hl = setmetatable({ bind = function(k) print("BIND " .. k) end }, { __index = function() return any end })
package.path = vim.fs.dirname(arg[1]) .. "/?.lua;" .. package.path
dofile(arg[1])''', path) if l.startswith('BIND ')]


def kitty(path):
    keys = []
    for l in open(path, encoding='utf-8'):
        m = re.match(r'map\s+(?:--new-mode\s+\S+\s+(?:--on-unknown\s+\S+\s+)?|--mode\s+(\S+)\s+)?(\S+)', l)
        if m:
            keys.append((m.group(1) + ': ' if m.group(1) else '') + norm(m.group(2)))
    return keys


def glazewm(path):
    text = re.sub(r'^\s*#.*$', '', open(path, encoding='utf-8').read(), flags=re.M)
    return [norm(k) for b in re.findall(r'bindings:\s*\[(.*?)\]', text.split('\nkeybindings:')[1]) for k in re.findall(r"'([^']+)'", b)]


def windows_terminal(path):
    data = json.loads(re.sub(r'^\s*//.*$', '', open(path, encoding='utf-8').read(), flags=re.M))
    keys = []
    for b in data.get('keybindings', []) + data.get('actions', []):
        k = b.get('keys')
        if k and b.get('id', b.get('command')) not in (None, 'unbound'):
            keys += [norm(x) for x in ([k] if isinstance(k, str) else k)]
    return keys


def omniwm(path):
    t = open(path, encoding='utf-8').read()
    return [norm(b) for b in re.findall(r'binding = "([^"]+)"', t) if b != 'Unassigned']


def neovim():
    code = '''vim.defer_fn(function() local out = {}
for _, k in ipairs(vim.json.decode(vim.env.DEV_KEYS)) do
  if k[2] == "" then else local mode, lhs = k[2], k[1]
    if vim.tbl_isempty(vim.fn.maparg(lhs, mode, false, true)) then out[#out+1] = lhs .. " (" .. mode .. ")" end end end
vim.fn.writefile(out, vim.env.DEV_OUT) vim.cmd("qa!") end, 1200)'''
    text = open(os.path.join(ROOT, 'references', 'keybinds.md'), encoding='utf-8').read()
    part = re.search(r'^## Neovim\n(.*?)(?=^## |\Z)', text, re.S | re.M).group(1)
    keys = []
    for l in part.splitlines():
        c = [x.strip() for x in re.split(r'(?<!\\)\|', l.strip().strip('|'))]
        if l.startswith('|') and len(c) == 3 and c[1] in ('n', 'i', 'x', 't'):
            keys += [[k.replace('\\|', '|'), c[1]] for k in re.findall(r'`([^`]+)`', c[0] + ' ' ) ]
    out = tempfile.mktemp()
    env = dict(os.environ, DEV_KEYS=json.dumps(keys), DEV_OUT=out)
    subprocess.run(['nvim', '--headless', '-c', 'lua ' + code.replace('\n', ' ')], env=env, capture_output=True, timeout=60)
    missing = open(out).read().split('\n')[:-1] if os.path.exists(out) else ['nvim did not start']
    return len(keys), missing


def compare(name, want, have, optional=()):
    missing = [(k, a) for k, a in want if k not in have]
    double = sorted({k for k in have if have.count(k) > 1})
    print(f'{name}: {len(want) - len(missing)} of {len(want)} keys match')
    for k, a in missing:
        print(f'  missing  {k}  ({a})')
    for k in double:
        print(f'  twice    {k}')
    extra = [k for k in dict.fromkeys(have) if k not in {w for w, _ in want}]
    if extra:
        print('  not in the table:', ', '.join(extra))
    return len(missing) + len(double)


def main():
    if len(sys.argv) < 2 or sys.argv[1] not in ('linux', 'windows', 'macos'):
        sys.exit(__doc__)
    system, home = sys.argv[1], os.path.expanduser(sys.argv[sys.argv.index('--home') + 1]) if '--home' in sys.argv else None
    a, bad, column = os.path.join(ROOT, 'assets'), 0, {'linux': 'Linux', 'windows': 'Windows', 'macos': 'macOS'}[system]
    wm, term = table('Windows and desktop', column), table('Terminal', column)
    if system == 'linux':
        bad += compare('Hyprland', wm, hyprland(home + '/.config/hypr/hyprland.lua' if home else a + '/hypr/hyprland.lua'))
        bad += compare('kitty', term, kitty(home + '/.config/kitty/kitty.conf' if home else a + '/kitty/kitty.conf'))
        if home:
            n, missing = neovim()
            print(f'Neovim: {n - len(missing)} of {n} keys match'); [print('  missing ', k) for k in missing]
            bad += len(missing)
    elif system == 'windows':
        wt = '/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json'
        bad += compare('GlazeWM', wm, glazewm(home + '/.glzr/glazewm/config.yaml' if home else a + '/windows/glazewm.yaml'))
        bad += compare('Windows Terminal', term, windows_terminal(home + wt if home else a + '/windows/terminal.json'))
    else:
        if not home:
            sys.exit('macos needs --home')
        bad += compare('OmniWM', wm, omniwm(home + '/.config/omniwm/settings.luau'))
        k = home + '/.config/kitty/kitty.conf'
        if os.path.exists(k):
            bad += compare('kitty', term, kitty(k))
    print('all keys match' if not bad else f'{bad} problems')
    sys.exit(1 if bad else 0)


main()
