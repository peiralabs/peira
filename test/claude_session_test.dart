import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:peira/core/terminal/claude_session.dart';

void main() {
  group('claudeSessionEnvironment', () {
    test('selects the fullscreen renderer and truecolor', () {
      final env = claudeSessionEnvironment(const {});
      expect(env['CLAUDE_CODE_NO_FLICKER'], '1');
      expect(env['COLORTERM'], 'truecolor');
    });

    test('passes desktop-session variables through', () {
      final env = claudeSessionEnvironment(const {
        'WAYLAND_DISPLAY': 'wayland-0',
        'XDG_RUNTIME_DIR': '/run/user/1000',
        'DBUS_SESSION_BUS_ADDRESS': 'unix:path=/run/user/1000/bus',
        'SSH_AUTH_SOCK': '/run/user/1000/ssh-agent',
        'SHELL': '/bin/bash',
      });
      expect(env['WAYLAND_DISPLAY'], 'wayland-0');
      expect(env['XDG_RUNTIME_DIR'], '/run/user/1000');
      expect(env['DBUS_SESSION_BUS_ADDRESS'], 'unix:path=/run/user/1000/bus');
      expect(env['SSH_AUTH_SOCK'], '/run/user/1000/ssh-agent');
      expect(env['SHELL'], '/bin/bash');
    });

    test('keeps AppImage and unrelated variables out', () {
      final env = claudeSessionEnvironment(const {
        'LD_LIBRARY_PATH': '/tmp/.mount_HomeLab/usr/bin/lib',
        'APPDIR': '/tmp/.mount_HomeLab',
        'APPIMAGE': '/home/u/Applications/HomeLab-x86_64.AppImage',
        'ANTHROPIC_API_KEY': 'should-not-leak',
        'WAYLAND_DISPLAY': '',
      });
      expect(env.containsKey('LD_LIBRARY_PATH'), isFalse);
      expect(env.containsKey('APPDIR'), isFalse);
      expect(env.containsKey('APPIMAGE'), isFalse);
      expect(env.containsKey('ANTHROPIC_API_KEY'), isFalse);
      expect(env.containsKey('WAYLAND_DISPLAY'), isFalse,
          reason: 'empty values are not passed');
    });

    test('appends ~/.local/bin to PATH when missing', () {
      final env = claudeSessionEnvironment(
          const {'HOME': '/home/u', 'PATH': '/usr/bin:/bin'});
      expect(env['PATH'], '/usr/bin:/bin:/home/u/.local/bin');
    });

    test('leaves PATH alone when ~/.local/bin is already on it', () {
      final env = claudeSessionEnvironment(
          const {'HOME': '/home/u', 'PATH': '/home/u/.local/bin:/usr/bin'});
      expect(env.containsKey('PATH'), isFalse,
          reason: 'flutter_pty then copies the parent PATH unchanged');
    });
  });

  test('launches the unmodified claude CLI through an interactive shell', () {
    // Interactive, not login: a Debian login shell resets PATH, and a bash
    // login shell reads ~/.bashrc only if ~/.profile sources it (see
    // claudeLaunchArgs).
    expect(claudeLaunchArgs, ['-i', '-c', 'exec claude']);
  });

  group('expandHome', () {
    test('expands ~ and ~/', () {
      expect(expandHome('~', '/home/u'), '/home/u');
      expect(expandHome(' ~/Projects/app ', '/home/u'), '/home/u/Projects/app');
    });
    test('leaves other paths alone and rejects empty', () {
      expect(expandHome('/srv/x', '/home/u'), '/srv/x');
      expect(expandHome('~other/x', '/home/u'), '~other/x');
      expect(expandHome('   ', '/home/u'), isNull);
    });
  });

  group('folders', () {
    late Directory home;
    setUp(() => home = Directory.systemTemp.createTempSync('claude-home-'));
    tearDown(() => home.deleteSync(recursive: true));

    test('default is ~/Projects when it exists, else home', () {
      expect(defaultClaudeFolder(home.path), home.path);
      Directory('${home.path}/Projects').createSync();
      expect(defaultClaudeFolder(home.path), '${home.path}/Projects');
    });

    test('suggestions are visible subfolders, sorted, capped', () {
      for (final n in ['beta', 'Alpha', '.hidden', 'gamma']) {
        Directory('${home.path}/$n').createSync();
      }
      File('${home.path}/notes.txt').writeAsStringSync('x');
      final got = claudeFolderSuggestions(home.path)
          .map((p) => p.split('/').last)
          .toList();
      expect(got, ['Alpha', 'beta', 'gamma']);
      expect(claudeFolderSuggestions(home.path, max: 2).length, 2);
    });

    test('a missing root gives no suggestions', () {
      expect(claudeFolderSuggestions('${home.path}/nope'), isEmpty);
    });
  });
}
