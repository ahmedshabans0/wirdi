import 'dart:io';

void main() async {
  final url =
      'https://raw.githubusercontent.com/muslimpack/HisnElmoslem_App/main/hisnelmoslem/assets/db/hisn_elmoslem.db';
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode == 200) {
      final file = File('hisn_elmoslem.db');
      await response.pipe(file.openWrite());
      print('Downloaded hisn_elmoslem.db successfully');
    } else {
      print('Failed to download: ${response.statusCode}');
    }
  } catch (e) {
    print('Error: $e');
  } finally {
    client.close();
  }
}
