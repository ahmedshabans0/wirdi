import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';

import 'features/dhikr/data/repositories/azkar_repository.dart';
import 'features/dhikr/domain/entities/azkar_model.dart';

class DhikrScreenTab extends StatefulWidget {
  const DhikrScreenTab({super.key});

  @override
  State<DhikrScreenTab> createState() => _DhikrScreenTabState();
}

class _DhikrScreenTabState extends State<DhikrScreenTab> {
  final AzkarRepository _repository = AzkarRepository();

  List<AzkarCategory> _categories = [];
  bool _isLoading = true;
  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final categories = await _repository.getCategories();
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  AzkarCategory? get _selectedCategory =>
      _categories.isNotEmpty ? _categories[_selectedCategoryIndex] : null;

  int get _completedCount =>
      _selectedCategory?.azkar.where((d) => d.isCompleted).length ?? 0;

  int get _totalCount => _selectedCategory?.azkar.length ?? 0;

  double get _progress => _totalCount == 0 ? 0 : _completedCount / _totalCount;

  Future<void> _increment(AzkarModel item) async {
    if (!item.isCompleted) {
      setState(() => item.currentRepeat++);
      if (item.isCompleted) {
        final hasVibrator = await Vibration.hasVibrator();
        if (hasVibrator == true) {
          Vibration.vibrate(duration: 100);
        }
      }
    }
  }

  void _decrement(AzkarModel item) {
    if (item.currentRepeat > 0) {
      setState(() => item.currentRepeat--);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D6A4F)),
        ),
      );
    }

    if (_categories.isEmpty) {
      return Center(
        child: Text(
          'تعذّر تحميل الأذكار',
          style: GoogleFonts.cairo(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        // TOP TABS
        Container(
          color: Colors.white,
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final isSelected = _selectedCategoryIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategoryIndex = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isSelected
                            ? const Color(0xFF2D6A4F)
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Text(
                    _categories[index].name,
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected ? const Color(0xFF2D6A4F) : Colors.grey,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // PROGRESS BAR
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تقدمك في الأذكار',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B4332),
                    ),
                  ),
                  Text(
                    '$_completedCount من $_totalCount ذكر',
                    style: GoogleFonts.cairo(
                      color: const Color(0xFF2D6A4F),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF2D6A4F),
                  ),
                ),
              ),
            ],
          ),
        ),

        // DHIKR LIST
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _selectedCategory?.azkar.length ?? 0,
            itemBuilder: (context, index) {
              final item = _selectedCategory!.azkar[index];
              return _buildDhikrCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDhikrCard(AzkarModel item) {
    final isCompleted = item.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFE8F5E9) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF4CAF50).withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Text Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  item.text,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 22,
                    height: 1.6,
                    color: const Color(0xFF1B4332),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  item.source,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Divider(height: 1, color: Colors.grey[200]),

          // Counter Bar
          Container(
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFFD8F3DC)
                  : const Color(0xFFF8FFF9),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Minus
                IconButton(
                  onPressed: () => _decrement(item),
                  icon: const Icon(Icons.remove_circle_outline),
                  color: item.currentRepeat > 0
                      ? const Color(0xFF2D6A4F)
                      : Colors.grey,
                  iconSize: 28,
                ),

                // Counter / Done
                Row(
                  children: [
                    if (isCompleted) ...[
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF2D6A4F),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      '${item.currentRepeat} / ${item.targetRepeat}',
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isCompleted
                            ? const Color(0xFF2D6A4F)
                            : Colors.black87,
                      ),
                    ),
                  ],
                ),

                // Plus
                IconButton(
                  onPressed: isCompleted ? null : () => _increment(item),
                  icon: const Icon(Icons.add_circle),
                  color: isCompleted ? Colors.grey : const Color(0xFF2D6A4F),
                  iconSize: 28,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
