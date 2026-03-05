import 'dart:io';
import 'dart:convert';

void main() async {
  final url =
      'https://raw.githubusercontent.com/asellam/HisnElMuslim/main/hisn.json';
  final client = HttpClient();

  try {
    print('[Script] Fetching: $url');
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();

    print('[Script] Status Code: ${response.statusCode}');
    if (response.statusCode == 200) {
      final body = await response.transform(utf8.decoder).join();
      print('[Script] Downloaded data length: ${body.length} chars');

      final Map<String, dynamic> rawData = jsonDecode(body);
      print('[Script] Decoded JSON. Found ${rawData.length} categories.');

      List<Map<String, dynamic>> finalCategories = [];
      int categoryId = 1;
      int zikrId = 1;

      rawData.forEach((categoryName, details) {
        if (details is Map && details.containsKey('Adhkar')) {
          List<dynamic> adhkarList = details['Adhkar'];
          List<Map<String, dynamic>> processedAzkar = [];

          for (var item in adhkarList) {
            processedAzkar.add({
              "id": zikrId++,
              "text": item['Text'] ?? "",
              "source":
                  (item['Reference'] as String?)?.replaceAll("\r\n", " ") ?? "",
              "repeat": (item['Count'] is int) ? item['Count'] : 1,
            });
          }

          finalCategories.add({
            "id": categoryId++,
            "name": categoryName,
            "azkar": processedAzkar,
          });
        }
      });

      final finalJson = {"categories": finalCategories};
      final File file = File('assets/data/azkar.json');
      const encoder = JsonEncoder.withIndent('  ');
      await file.writeAsString(encoder.convert(finalJson));

      print(
        '✅ تحديث موفق! تم إضافة ${finalCategories.length} فئة و ${zikrId - 1} ذكراً.',
      );
    } else {
      print('❌ فشل التحميل: ${response.statusCode}');
    }
  } catch (e, st) {
    print('❌ خطأ: $e');
    print(st);
  } finally {
    client.close();
  }
}
