import 'dart:io';

/// How the Terminal tab launches Claude Code: the unmodified `claude` CLI,
/// started through the user's shell as an interactive, non-login shell, the
/// way GNOME Terminal starts one, so the user's rc file (~/.bashrc, ~/.zshrc,
/// fish config) sets PATH as in their own terminal. Not a login shell: on
/// Debian, /etc/profile resets PATH for login shells, and a bash login shell
/// reads ~/.profile, which need not source ~/.bashrc; on a Debian 13 desktop
/// whose ~/.profile does not, `bash -l -c claude` found nothing (checked
/// 2026-12-18). `exec` makes the shell step aside, so the tab ends when
/// Claude Code does. `-i -c` works in bash, zsh and fish.
const claudeLaunchArgs = ['-i', '-c', 'exec claude'];

/// Exit status a POSIX shell reports when the command is not found.
const claudeNotFoundExit = 127;

/// Desktop-session variables passed through from the app's own environment.
///
/// flutter_pty copies only a short allowlist (HOME, PATH, USER, DISPLAY, ...),
/// which keeps AppImage-only variables such as LD_LIBRARY_PATH out of child
/// processes, so this list is deliberately an allowlist too. It adds what
/// Claude Code needs to behave as in a normal terminal: Wayland and D-Bus for
/// opening the browser at sign-in, and the SSH agent for git over SSH.
const _passThrough = {
  'SHELL',
  'WAYLAND_DISPLAY',
  'XDG_RUNTIME_DIR',
  'DBUS_SESSION_BUS_ADDRESS',
  'XDG_SESSION_TYPE',
  'XDG_CURRENT_DESKTOP',
  'SSH_AUTH_SOCK',
};

/// The environment for a Claude Code session, on top of flutter_pty's base
/// (which already sets TERM=xterm-256color and LANG).
///
/// CLAUDE_CODE_NO_FLICKER=1 selects Claude Code's fullscreen renderer
/// (alternate screen, changed-cells-only frames, mouse support); it is a
/// research preview in Claude Code, documented at
/// https://code.claude.com/docs/en/fullscreen. Its frames are wrapped in DEC
/// synchronized updates (mode 2026) only when the terminal reports support
/// for that mode, which xterm2 does (see test/terminal_sync_output_test.dart).
///
/// PATH gets `~/.local/bin` appended when it is missing: that is where Claude
/// Code's native installer puts `claude`, and an rc file that never adds it
/// would otherwise leave the tab with "command not found". Appended, so any
/// `claude` the user's own PATH finds first still wins.
Map<String, String> claudeSessionEnvironment(Map<String, String> parent) {
  final home = parent['HOME'];
  final path = parent['PATH'] ?? '/usr/local/bin:/usr/bin:/bin';
  final localBin = home == null ? null : '$home/.local/bin';
  return {
    for (final k in _passThrough)
      if (parent[k] != null && parent[k]!.isNotEmpty) k: parent[k]!,
    if (localBin != null && !path.split(':').contains(localBin))
      'PATH': '$path:$localBin',
    'COLORTERM': 'truecolor',
    'CLAUDE_CODE_NO_FLICKER': '1',
  };
}

/// Expands a leading `~` and trims; returns null for an empty entry.
String? expandHome(String raw, String? home) {
  final p = raw.trim();
  if (p.isEmpty) return null;
  if (home != null && (p == '~' || p.startsWith('~/'))) {
    return home + p.substring(1);
  }
  return p;
}

/// The folder the picker opens on: `~/Projects` when it exists, else home.
String defaultClaudeFolder(String? home) {
  if (home == null) return Directory.current.path;
  final projects = '$home/Projects';
  return Directory(projects).existsSync() ? projects : home;
}

/// Up to [max] visible subfolders of [root], by name, offered as one-tap
/// choices in the picker. Unreadable or missing roots give an empty list.
List<String> claudeFolderSuggestions(String root, {int max = 24}) {
  try {
    final dirs = Directory(root)
        .listSync(followLinks: false)
        .whereType<Directory>()
        .map((d) => d.path)
        .where((p) => !p.split('/').last.startsWith('.'))
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return dirs.take(max).toList();
  } on FileSystemException {
    return const [];
  }
}
