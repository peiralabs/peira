// Why the Terminal tab uses xterm2 rather than xterm 4.0.0.
//
// Claude Code's fullscreen renderer wraps each frame in a DEC synchronized
// update (CSI ? 2026 h ... CSI ? 2026 l) only when the terminal answers its
// DECRQM query for mode 2026. Observed 2026-12-18 with Claude Code 2.1.349
// driven in a pty: answered by xterm2's core, it queried modes 2026 and 1016
// and wrapped every frame; with xterm 4.0.0's replies (DA1 only) it never
// queried 2026 and drew unsynchronized frames, which is the flicker.
import 'package:flutter_test/flutter_test.dart';
import 'package:xterm2/xterm.dart';

void main() {
  List<String> replies(Terminal t, String input) {
    final out = <String>[];
    t.onOutput = out.add;
    t.write(input);
    return out;
  }

  test('reports mode 2026 as supported (reset) to DECRQM', () {
    final t = Terminal();
    expect(replies(t, '\x1b[?2026\$p'), ['\x1b[?2026;2\$y']);
  });

  test('reports mode 2026 as set inside a synchronized update', () {
    final t = Terminal();
    t.write('\x1b[?2026h');
    expect(replies(t, '\x1b[?2026\$p'), ['\x1b[?2026;1\$y']);
    t.write('\x1b[?2026l');
    expect(replies(t, '\x1b[?2026\$p'), ['\x1b[?2026;2\$y']);
  });

  test('answers the startup probes Claude Code sends', () {
    final t = Terminal();
    // XTVERSION and DA1. With xterm2's answers to its startup probes Claude
    // Code went on to query mode 2026; with a DA1 answer alone it did not.
    // Which answer gates the query was not isolated.
    final xtversion = replies(t, '\x1b[>0q').join();
    expect(xtversion, startsWith('\x1bP>|'));
    expect(replies(t, '\x1b[c'), isNotEmpty);
  });
}
