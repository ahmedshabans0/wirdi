import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:quran/quran.dart' as quran;

/// A model to represent a single reciter.
class Reciter {
  final int id;
  final String name;
  final String identifier;
  final String server;

  Reciter({
    required this.id,
    required this.name,
    required this.identifier,
    required this.server,
  });

  factory Reciter.fromJson(Map<String, dynamic> json) {
    return Reciter(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      identifier: json['identifier'] ?? '',
      server: json['Server'] ?? '',
    );
  }
}

/// A model to represent a verse on a page.
class VerseInfo {
  final int surah;
  final int verse;
  final String text;

  VerseInfo({required this.surah, required this.verse, required this.text});
}

class QuranReadingScreen extends StatefulWidget {
  final int initialPage;

  const QuranReadingScreen({super.key, required this.initialPage});

  @override
  State<QuranReadingScreen> createState() => _QuranReadingScreenState();
}

class _QuranReadingScreenState extends State<QuranReadingScreen> {
  late PageController _pageController;
  int _currentPage = 1;

  // Audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isLoadingAudio = false;

  // Verse selection
  int? _selectedVerseGlobalIndex; // Global index across Quran (for audio URL)
  int? _selectedSurah;
  int? _selectedVerse;

  // Reciters
  List<Reciter> _reciters = [];
  Reciter? _selectedReciter;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage - 1);
    _loadReciters();

    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _playNextVerse();
          }
        });
      }
    });
  }

  Future<void> _loadReciters() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/quraters.json',
      );
      final List<dynamic> data = jsonDecode(jsonString);
      setState(() {
        _reciters = data.map((e) => Reciter.fromJson(e)).toList();
        _selectedReciter = _reciters.isNotEmpty ? _reciters[0] : null;
      });
    } catch (e) {
      debugPrint('Error loading reciters: $e');
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int pageIndex) {
    setState(() {
      _currentPage = pageIndex + 1;
    });
  }

  String _getSurahNameForPage(int pageNumber) {
    final pageData = quran.getPageData(pageNumber);
    if (pageData.isEmpty) return '';
    final firstSurahNumber = pageData.first['surah'];
    return quran.getSurahNameArabic(firstSurahNumber);
  }

  List<VerseInfo> _getVersesForPage(int pageNumber) {
    final pageData = quran.getPageData(pageNumber);
    final List<VerseInfo> verses = [];

    for (var data in pageData) {
      int surah = data['surah'];
      int start = data['start'];
      int end = data['end'];

      for (int i = start; i <= end; i++) {
        final verseText = quran.getVerse(surah, i, verseEndSymbol: true);
        verses.add(VerseInfo(surah: surah, verse: i, text: verseText));
      }
    }

    return verses;
  }

  /// Calculate the global verse number for audio URL.
  int _getGlobalVerseNumber(int surah, int verse) {
    int global = 0;
    for (int s = 1; s < surah; s++) {
      global += quran.getVerseCount(s);
    }
    global += verse;
    return global;
  }

  void _onVerseTap(VerseInfo verseInfo) {
    final globalIndex = _getGlobalVerseNumber(verseInfo.surah, verseInfo.verse);
    setState(() {
      if (_selectedVerseGlobalIndex == globalIndex) {
        _selectedVerseGlobalIndex = null;
        _selectedSurah = null;
        _selectedVerse = null;
        _audioPlayer.stop();
      } else {
        _selectedVerseGlobalIndex = globalIndex;
        _selectedSurah = verseInfo.surah;
        _selectedVerse = verseInfo.verse;
        _playSelectedVerse(); // تفعيل التشغيل التلقائي عند الضغط
      }
    });
  }

  Future<void> _playSelectedVerse() async {
    if (_selectedVerseGlobalIndex == null || _selectedReciter == null) return;

    setState(() => _isLoadingAudio = true);

    try {
      await _audioPlayer.stop(); // Stop any current audio

      // Build audio URL: server/{globalVerseNumber}.mp3
      final audioUrl =
          '${_selectedReciter!.server}/$_selectedVerseGlobalIndex.mp3';

      await _audioPlayer.setUrl(audioUrl);
      await _audioPlayer.play();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر تشغيل الصوت ❌',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            backgroundColor: Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingAudio = false);
    }
  }

  void _playNextVerse() {
    if (_selectedSurah == null || _selectedVerse == null) return;

    int nextSurah = _selectedSurah!;
    int nextVerse = _selectedVerse! + 1;

    if (nextVerse > quran.getVerseCount(nextSurah)) {
      // Move to next surah
      nextSurah++;
      nextVerse = 1;
      if (nextSurah > 114) return; // End of Quran
    }

    // Check if the next verse is on the current page
    final versesOnPage = _getVersesForPage(_currentPage);
    bool foundOnPage = false;
    for (var v in versesOnPage) {
      if (v.surah == nextSurah && v.verse == nextVerse) {
        foundOnPage = true;
        break;
      }
    }

    if (!foundOnPage) {
      // Advance to next page
      final nextPageIndex = _currentPage; // 0-indexed = _currentPage
      if (nextPageIndex < 604) {
        _pageController.animateToPage(
          nextPageIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }

    final globalIndex = _getGlobalVerseNumber(nextSurah, nextVerse);
    setState(() {
      _selectedSurah = nextSurah;
      _selectedVerse = nextVerse;
      _selectedVerseGlobalIndex = globalIndex;
    });
    _playSelectedVerse();
  }

  void _playPreviousVerse() {
    if (_selectedSurah == null || _selectedVerse == null) return;

    int prevSurah = _selectedSurah!;
    int prevVerse = _selectedVerse! - 1;

    if (prevVerse < 1) {
      prevSurah--;
      if (prevSurah < 1) return; // Start of Quran
      prevVerse = quran.getVerseCount(prevSurah);
    }

    final globalIndex = _getGlobalVerseNumber(prevSurah, prevVerse);
    setState(() {
      _selectedSurah = prevSurah;
      _selectedVerse = prevVerse;
      _selectedVerseGlobalIndex = globalIndex;
    });
    _playSelectedVerse();
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _audioPlayer.pause();
    } else {
      if (_selectedVerseGlobalIndex != null) {
        if (_audioPlayer.processingState == ProcessingState.ready ||
            _audioPlayer.processingState == ProcessingState.buffering) {
          _audioPlayer.play();
        } else {
          _playSelectedVerse();
        }
      }
    }
  }

  void _showReciterPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFDF8F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Icon(
                      Icons.headphones,
                      color: Color(0xFF1B4332),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'اختر القارئ',
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1B4332),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Divider(),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _reciters.length,
                  itemBuilder: (context, index) {
                    final reciter = _reciters[index];
                    final isSelected = _selectedReciter?.id == reciter.id;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isSelected
                            ? const Color(0xFF2D6A4F)
                            : Colors.grey[300],
                        child: Icon(
                          isSelected ? Icons.check : Icons.person,
                          color: isSelected ? Colors.white : Colors.grey[600],
                          size: 20,
                        ),
                      ),
                      title: Text(
                        reciter.name,
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? const Color(0xFF1B4332)
                              : Colors.black87,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF2D6A4F),
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedReciter = reciter;
                        });
                        Navigator.pop(context);
                        // If currently playing, restart with new reciter
                        if (_isPlaying && _selectedVerseGlobalIndex != null) {
                          _playSelectedVerse();
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPage(int pageNumber) {
    final verses = _getVersesForPage(pageNumber);

    return Container(
      color: const Color(0xFFFDF8F0),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF8F0),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 15,
                spreadRadius: 2,
                offset: Offset(0, 5),
              ),
            ],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD4C5A9), width: 2),
          ),
          child: SingleChildScrollView(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Wrap(
                alignment: WrapAlignment.center,
                children: verses.map((verseInfo) {
                  final globalIndex = _getGlobalVerseNumber(
                    verseInfo.surah,
                    verseInfo.verse,
                  );
                  final isSelected = _selectedVerseGlobalIndex == globalIndex;

                  return GestureDetector(
                    onTap: () => _onVerseTap(verseInfo),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF2D6A4F).withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: isSelected
                            ? Border.all(
                                color: const Color(
                                  0xFF2D6A4F,
                                ).withValues(alpha: 0.4),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Text(
                        verseInfo.text,
                        textAlign: TextAlign.justify,
                        style: GoogleFonts.amiriQuran(
                          fontSize: 24,
                          color: isSelected
                              ? const Color(0xFF1B4332)
                              : Colors.black87,
                          height: 2.0,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudioBar() {
    if (_selectedVerseGlobalIndex == null) {
      return const SizedBox.shrink();
    }

    final surahName = _selectedSurah != null
        ? quran.getSurahNameArabic(_selectedSurah!)
        : '';
    final verseLabel = _selectedVerse != null ? 'آية $_selectedVerse' : '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: Color(0xFF1B4332),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              // Verse info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$surahName - $verseLabel',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_selectedReciter != null)
                      Text(
                        _selectedReciter!.name,
                        style: GoogleFonts.cairo(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),

              // Previous Verse
              IconButton(
                onPressed: _playPreviousVerse,
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                iconSize: 28,
                tooltip: 'الآية السابقة',
              ),

              // Play / Pause
              _isLoadingAudio
                  ? const SizedBox(
                      width: 40,
                      height: 40,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  : IconButton(
                      onPressed: _togglePlayPause,
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: Colors.white,
                      ),
                      iconSize: 40,
                    ),

              // Next Verse
              IconButton(
                onPressed: _playNextVerse,
                icon: const Icon(Icons.skip_next, color: Colors.white),
                iconSize: 28,
                tooltip: 'الآية التالية',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surahName = _getSurahNameForPage(_currentPage);

    return Scaffold(
      backgroundColor: const Color(0xFFF4ECD8),
      appBar: AppBar(
        title: Text(
          surahName,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1B4332),
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFDF8F0),
        foregroundColor: const Color(0xFF1B4332),
        elevation: 0,
        actions: [
          // Reciter picker
          IconButton(
            onPressed: _showReciterPicker,
            icon: const Icon(Icons.headphones),
            tooltip: 'اختر القارئ',
          ),
          // Bookmark
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'تم حفظ موضع القراءة ✅',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  backgroundColor: const Color(0xFF1B4332),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_border),
            tooltip: 'حفظ الموضع',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quran pages
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                  },
                ),
                child: PageView.builder(
                  controller: _pageController,
                  reverse: true,
                  itemCount: 604,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final pageNumber = index + 1;
                    return _buildPage(pageNumber);
                  },
                ),
              ),
            ),

            // Audio bar (shown when a verse is selected)
            _buildAudioBar(),

            // Page number bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFFDF8F0),
                border: Border(top: BorderSide(color: Colors.black12)),
              ),
              child: SafeArea(
                top: false,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous Page
                      IconButton(
                        onPressed: _currentPage > 1
                            ? () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_forward_ios),
                        color: const Color(0xFF1B4332),
                        tooltip: 'الصفحة السابقة',
                      ),
                      // Page Number
                      Text(
                        'صفحة $_currentPage من 604',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          color: const Color(0xFF1B4332),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Next Page
                      IconButton(
                        onPressed: _currentPage < 604
                            ? () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.arrow_back_ios),
                        color: const Color(0xFF1B4332),
                        tooltip: 'الصفحة التالية',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
