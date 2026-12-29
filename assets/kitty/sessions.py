# Named sessions for kitty, like Rex: fuzzy picker, next/previous, rename, new.
# Used from kitty.conf as:  kitten sessions.py pick|next|prev|rename|new
import os
import subprocess
import sys

DIR = os.path.expanduser('~/.config/kitty/sessions')
EXT = '.kitty-session'


def main(args):
    """Fuzzy picker, shown in an overlay. args[1:] = open sessions, then '--', then saved ones."""
    names = args[1:]
    cut = names.index('--') if '--' in names else len(names)
    lines = [f'{n}\topen' for n in names[:cut]] + [f'{n}\tsaved' for n in names[cut + 1:]]
    p = subprocess.run(
        ['fzf', '--reverse', '--print-query', '--prompt=session> ', '--delimiter=\t',
         '--header=Enter: switch. A new name creates a session.'],
        input='\n'.join(lines), text=True, stdout=subprocess.PIPE)
    out = p.stdout.splitlines()
    if p.returncode == 0 and len(out) > 1:
        return out[1].split('\t')[0]
    if p.returncode == 1 and out:      # nothing matched: use the typed text
        return out[0].strip()
    return ''


def saved():
    try:
        return sorted(f[:-len(EXT)] for f in os.listdir(DIR) if f.endswith(EXT))
    except FileNotFoundError:
        return []


def goto(boss, name):
    from kitty.session import goto_session, switch_to_session
    name = name.strip().replace('/', '-')
    if not name:
        return
    if switch_to_session(boss, name, only_if_actual_windows_present=True):
        return
    os.makedirs(DIR, exist_ok=True)
    path = os.path.join(DIR, name + EXT)
    if not os.path.exists(path):
        with open(path, 'w') as f:
            f.write('launch\n')
    goto_session(boss, [path])


def rename(boss, old, new):
    from kitty import session
    new = new.strip().replace('/', '-')
    target = os.path.join(DIR, new + EXT)
    if not new or new == old:
        return
    if new in set(boss.all_loaded_session_names) | set(saved()):
        boss.show_error('Rename session', f'A session named "{new}" already exists.')
        return
    for tm in boss.os_window_map.values():
        for obj in [tm, *tm.tabs]:
            if obj.created_in_session_name == old:
                obj.created_in_session_name = new
    for w in boss.window_id_map.values():
        if w.created_in_session_name == old:
            w.created_in_session_name = new
    session.goto_session_history[:] = [new if n == old else n for n in session.goto_session_history]
    source = os.path.join(DIR, old + EXT)
    if old and old != 'main' and os.path.exists(source):
        os.rename(source, target)
    session.seen_session_paths.pop(old, None)
    for tm in boss.os_window_map.values():
        tm.mark_tab_bar_dirty()


def handle_result(args, answer, target_window_id, boss):
    action = args[1] if len(args) > 1 else 'pick'
    current = boss.active_session
    loaded = sorted(set(boss.all_loaded_session_names))
    window = boss.window_id_map.get(target_window_id)
    if action == 'pick':
        others = [n for n in loaded if n != current]
        names = others + ([current] if current else []) + ['--'] + [n for n in saved() if n not in loaded]
        boss.run_kitten_with_metadata(
            os.path.abspath(os.path.expanduser('~/.config/kitty/session_picker.py')), args=names, window=window)
    elif action in ('next', 'prev') and loaded:
        i = loaded.index(current) if current in loaded else 0
        goto(boss, loaded[(i + (1 if action == 'next' else -1)) % len(loaded)])
    elif action == 'rename':
        if len(args) > 2:
            rename(boss, current, args[2])
        else:
            boss.get_line('Rename session', lambda s: rename(boss, current, s or ''), window=window,
                          prompt='name> ', initial_value=current)
    elif action == 'goto' and len(args) > 2:
        goto(boss, args[2])


handle_result.no_ui = True
