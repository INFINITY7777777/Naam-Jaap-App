import 'package:flutter/material.dart';

class StreaksScreen extends StatefulWidget {
  const StreaksScreen({super.key});

  @override
  State<StreaksScreen> createState() => _StreaksScreenState();
}

class _StreaksScreenState extends State<StreaksScreen> {
  // --- 1. LOGIC & STATE ---

  // Current view of the calendar (defaults to Dec 2024)
  DateTime _currentDate = DateTime(2024, 12, 1);

  // The dates the user has completed (Format: YYYY-MM-DD)
  // This is read-only now (visual only)
  final Set<String> _completedDates = {
    '2024-12-02', '2024-12-03', '2024-12-05',
    '2024-12-20', '2024-12-21', '2024-12-22', '2024-12-23', '2024-12-24',
  };

  // Helper: Format date to string key
  String _formatDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  // Helper: Get Month Name
  String _monthName(int month) {
    const months = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return months[month - 1];
  }

  // Logic: Calculate current streak
  int _calculateStreak() {
    if (_completedDates.isEmpty) return 0;

    List<DateTime> sorted = _completedDates.map((e) => DateTime.parse(e)).toList();
    sorted.sort((a, b) => b.compareTo(a)); // Sort newest first

    int streak = 0;
    DateTime checkDate = sorted.first;

    // Standard streak logic: count consecutive days backwards
    for (int i = 0; i < sorted.length; i++) {
      if (_formatDateKey(sorted[i]) == _formatDateKey(checkDate)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break; 
      }
    }
    return streak;
  }

  // Logic: Change Month
  void _changeMonth(int offset) {
    setState(() {
      _currentDate = DateTime(_currentDate.year, _currentDate.month + offset, 1);
    });
  }

  // --- 2. UI BUILD ---

  @override
  Widget build(BuildContext context) {
    // Calendar Grid Calculations
    final int daysInMonth = DateUtils.getDaysInMonth(_currentDate.year, _currentDate.month);
    final DateTime firstDayOfMonth = DateTime(_currentDate.year, _currentDate.month, 1);
    // Monday = 0, Sunday = 6
    final int firstWeekdayOffset = firstDayOfMonth.weekday - 1; 

    final int currentStreakCount = _calculateStreak();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.deepOrange),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Your Consistency",
          style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. HERO STREAK SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.orange.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded, 
                      size: 60, 
                      color: Colors.deepOrange
                    ),
                  ),
                  const SizedBox(height: 20),
                  // DYNAMIC STREAK NUMBER
                  Text(
                    "$currentStreakCount",
                    style: const TextStyle(
                      fontSize: 60, 
                      fontWeight: FontWeight.bold, 
                      color: Colors.black87,
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    "Day Streak",
                    style: TextStyle(
                      fontSize: 18, 
                      color: Colors.grey, 
                      fontWeight: FontWeight.w500
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (currentStreakCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "You're on fire! 🔥",
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 2. CALENDAR VIEW
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Navigation Row (Still clickable to view other months)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () => _changeMonth(-1), 
                        icon: const Icon(Icons.chevron_left, color: Colors.orangeAccent)
                      ),
                      Text(
                        "${_monthName(_currentDate.month)} ${_currentDate.year}",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown),
                      ),
                      IconButton(
                        onPressed: () => _changeMonth(1), 
                        icon: const Icon(Icons.chevron_right, color: Colors.orangeAccent)
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Days of Week Header
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _DayHeader("M"), _DayHeader("T"), _DayHeader("W"), _DayHeader("T"),
                      _DayHeader("F"), _DayHeader("S"), _DayHeader("S"),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Dynamic Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    // Total items = Padding days (before 1st) + Actual days
                    itemCount: daysInMonth + firstWeekdayOffset,
                    itemBuilder: (context, index) {
                      // 1. Render Empty slots for days before the 1st
                      if (index < firstWeekdayOffset) {
                        return const SizedBox();
                      }

                      // 2. Render Actual Date Cells
                      final day = index - firstWeekdayOffset + 1;
                      final date = DateTime(_currentDate.year, _currentDate.month, day);
                      final isCompleted = _completedDates.contains(_formatDateKey(date));
                      
                      // NOTE: Removed GestureDetector/onTap here.
                      // It is now just a purely visual Container.
                      return Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCompleted 
                              ? Colors.deepOrange 
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: isCompleted 
                              ? null 
                              : Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          "$day",
                          style: TextStyle(
                            color: isCompleted ? Colors.white : Colors.grey[600],
                            fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    },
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

// Keep your existing DayHeader helper
class _DayHeader extends StatelessWidget {
  final String text;
  const _DayHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30, 
      child: Text(
        text, 
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.bold)
      )
    );
  }
}