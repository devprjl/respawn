# Overlay half of sessions.py: shows the fuzzy list, then switches to the choice.
import importlib.util
import os


def _mod():
    spec = importlib.util.spec_from_file_location(
        'rex_sessions', os.path.expanduser('~/.config/kitty/sessions.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main(args):
    return _mod().main(args)


def handle_result(args, answer, target_window_id, boss):
    if answer:
        _mod().goto(boss, answer)
