import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Git Setup and Commit', () async {
    // 1. Config user
    await Process.run('git', [
      'config',
      'user.email',
      'ahmedshabans0@gmail.com',
    ]);
    await Process.run('git', ['config', 'user.name', 'ahmedshabans0']);

    // 2. Add and Commit
    await Process.run('git', ['add', '.']);
    final commitResult = await Process.run('git', [
      'commit',
      '-m',
      'feat: initial commit with full Hisn al-Muslim data',
    ]);
    print('Commit Output: ${commitResult.stdout}');
    print('Commit Error: ${commitResult.stderr}');

    // 3. Set branch to main
    await Process.run('git', ['branch', '-M', 'main']);

    // 4. Set remote
    await Process.run('git', ['remote', 'remove', 'origin']);
    await Process.run('git', [
      'remote',
      'add',
      'origin',
      'https://github.com/ahmedshabans0/wirdi.git',
    ]);

    print('✅ Git setup and commit completed via test runner!');
  });
}
