import 'dart:io';

void main() async {
  final client = HttpClient();

  // Download KFGQPC font
  final fontUrl =
      'https://raw.githubusercontent.com/m4hmoud-atef/Islamic-and-quran-data/main/islamic_fonts/KFGQPC%20Uthmanic%20Script%20HAFS%20Regular.otf';
  print('Downloading font...');
  final fontReq = await client.getUrl(Uri.parse(fontUrl));
  final fontRes = await fontReq.close();
  final fontFile = File(
    r'd:\werdy\flutter_application_1\assets\fonts\KFGQPC_Uthmanic_Hafs.otf',
  );
  await fontFile.create(recursive: true);
  await fontRes.pipe(fontFile.openWrite());
  print('Font downloaded: ${fontFile.lengthSync()} bytes');

  // Download quraters.json
  final quratersUrl =
      'https://raw.githubusercontent.com/m4hmoud-atef/Islamic-and-quran-data/main/quran/quraters.json';
  print('Downloading quraters.json...');
  final qReq = await client.getUrl(Uri.parse(quratersUrl));
  final qRes = await qReq.close();
  final qFile = File(
    r'd:\werdy\flutter_application_1\assets\data\quraters.json',
  );
  await qFile.create(recursive: true);
  await qRes.pipe(qFile.openWrite());
  print('Quraters downloaded: ${qFile.lengthSync()} bytes');

  client.close();
  print('Done!');
}
