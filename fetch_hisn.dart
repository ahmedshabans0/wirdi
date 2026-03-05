import 'dart:io';
import 'dart:convert';

void main() async {
  final client = HttpClient();
  try {
    final url =
        'https://raw.githubusercontent.com/rn0x/hisn_almuslim_json/main/hisn_almuslim.json';
    print('Fetching Hisn al-Muslim from: $url');
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close();

    if (res.statusCode == 200) {
      final body = await res.transform(utf8.decoder).join();
      final File file = File(
        'd:\\werdy\\flutter_application_1\\assets\\data\\hisn_almuslim.json',
      );
      await file.writeAsString(body);
      print('Successfully saved to ${file.path}');

      // Parse to check structure
      final data = jsonDecode(body);
      if (data is Map) {
        print('Structure: Map with keys: ${data.keys.take(5).toList()}');
      } else if (data is List) {
        print('Structure: List with ${data.length} items');
        if (data.isNotEmpty) {
          print('First item sample: ${data[0]}');
        }
      }
    } else {
      print('Failed to fetch: ${res.statusCode}');
    }
  } catch (e) {
    print('Error: $e');
  } finally {
    client.close();
  }
}
