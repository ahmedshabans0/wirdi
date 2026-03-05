import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreenTab extends StatefulWidget {
  const SettingsScreenTab({super.key});

  @override
  State<SettingsScreenTab> createState() => _SettingsScreenTabState();
}

class _SettingsScreenTabState extends State<SettingsScreenTab> {
  // Mock Settings State
  bool isDarkMode = false;
  bool isNotificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. USER SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 24,
              bottom: 32,
              left: 24,
              right: 24,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF1B4332),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'أحمد',
                            style: GoogleFonts.cairo(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.edit,
                            color: Colors.white70,
                            size: 16,
                          ),
                        ],
                      ),
                      Text(
                        'عضو منذ رمضان 1447',
                        style: GoogleFonts.cairo(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 2. WIRD SETTINGS Section
          _buildSectionTitle('إعدادات الورد'),
          _buildSettingsList([
            _buildListTile(
              title: 'هدف القرآن اليومي',
              subtitle: '5 صفحات يومياً',
              icon: Icons.menu_book,
            ),
            _buildListTile(
              title: 'الأذكار المفعّلة',
              subtitle: '4 من 4 مجموعات',
              icon: Icons.favorite,
            ),
            _buildListTile(
              title: 'وقت الاستيقاظ',
              subtitle: '05:00 صباحاً',
              icon: Icons.access_time,
            ),
            _buildListTile(
              title: 'وقت النوم',
              subtitle: '11:00 مساءً',
              icon: Icons.nights_stay,
            ),
          ]),

          // 3. APP SETTINGS Section
          _buildSectionTitle('إعدادات التطبيق'),
          _buildSettingsList([
            _buildSwitchTile(
              title: 'الوضع الليلي',
              icon: Icons.dark_mode,
              value: isDarkMode,
              onChanged: (val) {
                setState(() => isDarkMode = val);
              },
            ),
            _buildSwitchTile(
              title: 'الإشعارات',
              icon: Icons.notifications_active,
              value: isNotificationsEnabled,
              onChanged: (val) {
                setState(() => isNotificationsEnabled = val);
              },
            ),
            _buildListTile(
              title: 'حجم الخط',
              subtitle: 'متوسط',
              icon: Icons.text_fields,
            ),
          ]),

          // 4. SUPPORT SECTION
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF2D6A4F).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'وِردي تطبيق خيري مجاني',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B4332),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ادعمنا للاستمرار في التطوير',
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D6A4F),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {},
                    icon: const Text('🤲', style: TextStyle(fontSize: 18)),
                    label: Text(
                      'تبرع الآن',
                      style: GoogleFonts.cairo(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 5. ABOUT Section
          _buildSectionTitle('عن التطبيق'),
          _buildSettingsList([
            ListTile(
              title: Text(
                'الإصدار',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              trailing: Text(
                '1.0.0',
                style: GoogleFonts.cairo(color: Colors.grey[600], fontSize: 16),
              ),
            ),
            ListTile(
              title: Text(
                'سياسة الخصوصية',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: Colors.grey,
              ),
              onTap: () {},
            ),
            ListTile(
              title: Text(
                'تواصل معنا',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: Colors.grey,
              ),
              onTap: () {},
            ),
          ]),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text(
        title,
        style: GoogleFonts.cairo(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildSettingsList(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: children.map((widget) {
            final isLast = children.last == widget;
            return Column(
              children: [
                widget,
                if (!isLast)
                  const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildListTile({
    required String title,
    String? subtitle,
    required IconData icon,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FFF9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF2D6A4F), size: 24),
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black87,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: GoogleFonts.cairo(fontSize: 13, color: Colors.grey[600]),
            )
          : null,
      trailing: const Icon(
        Icons.arrow_back_ios_new,
        size: 16,
        color: Colors.grey,
      ),
      onTap: () {},
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: const Color(0xFF2D6A4F),
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: Colors.grey[300],
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FFF9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF2D6A4F), size: 24),
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.black87,
        ),
      ),
    );
  }
}
