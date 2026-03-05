import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Fetch and transform Hisn al-Muslim data', () async {
    final url =
        'https://raw.githubusercontent.com/asellam/HisnElMuslim/main/hisn.json';
    final client = HttpClient();

    try {
      print('جاري تحميل الأذكار من: $url');
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();

      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final Map<String, dynamic> rawData = jsonDecode(body);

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
                    (item['Reference'] as String?)?.replaceAll("\r\n", " ") ??
                    "",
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

        // Save to assets/data/azkar.json
        final File file = File('assets/data/azkar.json');
        const encoder = JsonEncoder.withIndent('  ');
        await file.writeAsString(encoder.convert(finalJson));

        print(
          '✅ تم بنجاح! تم تحديث ${finalCategories.length} فئة بـ ${zikrId - 1} ذكراً.',
        );
      } else {
        fail('فشل التحميل: ${response.statusCode}');
      }
    } catch (e) {
      fail('خطأ أثناء المعالجة: $e');
    } finally {
      client.close();
    }
  });
}
