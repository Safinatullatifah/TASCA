import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasca_mobile1/pages/pomodoro.dart'; // Pastikan path ini sesuai dengan lokasi provider Pomodoro kamu

class FocusTimerScreen extends ConsumerStatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  ConsumerState<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends ConsumerState<FocusTimerScreen> {
  int selectedInterval = 0; // 0 for 25min, 1 for 50min

  @override
  void initState() {
    super.initState();
    _loadSavedInterval();
  }

  Future<void> _loadSavedInterval() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedInterval = prefs.getInt('focus_interval') ?? 0;
    });
  }

  Future<void> _saveInterval(int interval) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('focus_interval', interval);

    int focusDuration;
    int restDuration;

    if (interval == 0) {
      focusDuration = 25 * 60;
      restDuration = 5 * 60;
    } else {
      focusDuration = 50 * 60;
      restDuration = 10 * 60;
    }

    await prefs.setInt('focus_duration', focusDuration);
    await prefs.setInt('rest_duration', restDuration);

    // === INI BAGIAN PENTING ===
    // Update provider Pomodoro agar timer langsung berubah tanpa reload
    ref
        .read(pomodoroProvider.notifier)
        .updateDurations(focusDuration, restDuration);

    setState(() {
      selectedInterval = interval;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            interval == 0
                ? 'Timer set to 25 min focus, 5 min break'
                : 'Timer set to 50 min focus, 10 min break',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color hintColor = Theme.of(context).hintColor;
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color cardColor = Theme.of(context).cardColor;
    final Color shadowColor = Theme.of(context).shadowColor.withOpacity(0.1);
    final Color dividerColor = Theme.of(context).dividerColor;
    final Color radioBorderColor = Theme.of(context).dividerColor;
    // ---

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // GANTI: Icon dan Teks akan otomatis mengambil warna dari appBarTheme
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Focus Timer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        // Latar belakang biarkan, karena ini adalah gambar kustom
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: AppBar().preferredSize.height + 20),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Text(
                'Interval',
                style: TextStyle(
                  color: hintColor, // GANTI
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.9), // GANTI
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: shadowColor, // GANTI
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildIntervalOption(
                    context: context, // GANTI: Pass context
                    isSelected: selectedInterval == 0,
                    focusTime: '25 min',
                    relaxTime: '5 min',
                    onTap: () => _saveInterval(0),
                  ),
                  Divider(height: 1, thickness: 1, color: dividerColor), // GANTI
                  _buildIntervalOption(
                    context: context, // GANTI: Pass context
                    isSelected: selectedInterval == 1,
                    focusTime: '50 min',
                    relaxTime: '10 min',
                    onTap: () => _saveInterval(1),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor), // GANTI
                  children: [
                    TextSpan(
                      text: '25 minutes',
                      style: TextStyle(color: primaryColor), // GANTI
                    ),
                    TextSpan(
                      text: ' - Popular Pomodoro technique',
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 5, 20, 10),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor), // GANTI
                  children: [
                    TextSpan(
                      text: '50 minutes',
                      style: TextStyle(color: primaryColor), // GANTI
                    ),
                    TextSpan(
                      text: ' - Recommended by researchers',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Current session: ${selectedInterval == 0 ? "25/5" : "50/10"} minutes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor, // GANTI
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Changes will take effect on the next session',
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: hintColor, // GANTI
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalOption({
    required BuildContext context, // GANTI
    required bool isSelected,
    required String focusTime,
    required String relaxTime,
    required VoidCallback onTap,
  }) {
    // --- Ambil warna dari Tema ---
    final Color primaryColor = Theme.of(context).primaryColor;
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final Color radioBorderColor = Theme.of(context).dividerColor;
    // ---

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryColor : radioBorderColor, // GANTI
                  width: 2,
                ),
              ),
              child:
                  isSelected
                      ? Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primaryColor, // GANTI
                        ),
                      )
                      : null,
            ),
            const SizedBox(width: 15),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor, // GANTI
                ),
                children: [
                  TextSpan(
                    text: focusTime,
                    style: TextStyle(color: primaryColor), // GANTI
                  ),
                  const TextSpan(
                    text: ' Focus, ',
                  ),
                  TextSpan(
                    text: relaxTime,
                    style: TextStyle(color: primaryColor), // GANTI
                  ),
                  const TextSpan(
                    text: ' Relax',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}