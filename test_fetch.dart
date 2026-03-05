import 'dart:io';
import 'dart:convert';

void main() async {
  final client = HttpClient();

  // Fetch quraters.json
  final req = await client.getUrl(
    Uri.parse(
      'https://raw.githubusercontent.com/m4hmoud-atef/Islamic-and-quran-data/main/quran/quraters.json',
    ),
  );
  final res = await req.close();
  final body = await res.transform(utf8.decoder).join();

  // Parse and print first 2 items
  final data = jsonDecode(body);
  if (data is List) {
    print('Total reciters: ${data.length}');
    print('---');
    for (int i = 0; i < 2 && i < data.length; i++) {
      print(jsonEncode(data[i]));
      print('---');
    }
  } else if (data is Map) {
    print('Type: Map with keys: ${data.keys.take(5).toList()}');
    // Print first entry
    final firstKey = data.keys.first;
    final firstVal = data[firstKey];
    if (firstVal is List && firstVal.isNotEmpty) {
      print('First entry ($firstKey): ${firstVal.length} items');
      print(jsonEncode(firstVal[0]));
    } else {
      print('First entry ($firstKey): $firstVal');
    }
  }

  client.close();
}
