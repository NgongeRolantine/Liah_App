import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'data/timetable_data.dart';

class StudentAttendancePage extends StatefulWidget {
  const StudentAttendancePage({super.key});

  @override
  State<StudentAttendancePage> createState() => _StudentAttendancePageState();
}

class _StudentAttendancePageState extends State<StudentAttendancePage> {
  String _selectedCourseCode = 'ALL';
  String? _selectedDepartment;
  TimetableTrack? _selectedTrack;

  List<Map<String, dynamic>> get _allSessions {
    final track = _selectedTrack;
    return track == null ? [] : _sessionsForTrack(track);
  }

  List<String> _attendanceCourseTitles(TimetableTrack track) {
    final titles = <String>[];
    for (final day in track.days) {
      for (final title in day.take(2)) {
        if (!titles.contains(title)) titles.add(title);
      }
    }
    return titles;
  }

  List<Map<String, dynamic>> _sessionsForTrack(TimetableTrack track) {
    final codeByTitle = timetableCourseCodes(track);
    final sessions = <Map<String, dynamic>>[];
    final firstTuesday = DateTime(2026, 10, 27);
    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    for (var occurrence = 0; occurrence < 2; occurrence++) {
      for (
        var dayIndex = 0;
        dayIndex < track.days.length && dayIndex < kTimetableDayNames.length;
        dayIndex++
      ) {
        final day = track.days[dayIndex];
        for (var slot = 0; slot < day.length && slot < 2; slot++) {
          final title = day[slot];
          final date = firstTuesday.add(
            Duration(days: dayIndex + occurrence * 7),
          );
          sessions.add({
            'courseCode': codeByTitle[title]!,
            'courseTitle': title,
            'date': '${date.day} ${monthNames[date.month - 1]} ${date.year}',
            'time': kTimetableSessionTimes[slot],
            'topic':
                '${kTimetableDayNames[dayIndex]} class session ${occurrence + 1}',
            'status': 'Present',
            'room': 'To be assigned',
            'lecturer': kTimetableLecturersByTitle[title] ?? 'To be assigned',
          });
        }
      }
    }

    return sessions.reversed.toList();
  }

  String _trackLabel(TimetableTrack track) => track.level == 'Certification'
      ? track.name
      : '${track.level} ${track.name}';

  List<Map<String, dynamic>> get _courseSummaries {
    final track = _selectedTrack;
    if (track == null) return [];

    final titles = _attendanceCourseTitles(track);
    final codeByTitle = timetableCourseCodes(track);
    return [
      for (final title in titles)
        () {
          final code = codeByTitle[title]!;
          final sessions = _allSessions
              .where((session) => session['courseCode'] == code)
              .toList();
          final attended = sessions
              .where((session) => session['status'] != 'Absent')
              .length;
          final total = sessions.length;
          return {
            'code': code,
            'title': title,
            'attended': attended,
            'total': total,
            'percentage': total == 0 ? null : attended * 100 / total,
          };
        }(),
    ];
  }

  List<String> get _courseCodes => [
    'ALL',
    for (final summary in _courseSummaries) summary['code'] as String,
  ];

  List<Map<String, dynamic>> get _filteredSessions {
    final courseCodes = _courseCodes.skip(1).toSet();
    return _allSessions.where((session) {
      final matchesTrack = courseCodes.contains(session['courseCode']);
      final matchesCourse =
          _selectedCourseCode == 'ALL' ||
          session['courseCode'] == _selectedCourseCode;
      return _selectedTrack != null && matchesTrack && matchesCourse;
    }).toList();
  }

  Widget _buildCourseSelectors() {
    final trackIds = _selectedDepartment == null
        ? <String>[]
        : kTimetableDepartments[_selectedDepartment]!;
    final tracks = [
      for (final id in trackIds)
        kTimetableTracks.firstWhere((track) => track.id == id),
    ];

    InputDecoration decoration(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 12),
      filled: true,
      fillColor: AppColors.navy,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 0.8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border, width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.gold, width: 0.8),
      ),
    );

    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('attendance-department'),
          initialValue: _selectedDepartment,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: AppColors.onNavy, fontSize: 13),
          iconEnabledColor: AppColors.gold,
          decoration: decoration('Department'),
          hint: const Text(
            'Select department',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          items: [
            for (final department in kTimetableDepartments.keys)
              DropdownMenuItem(
                value: department,
                child: Text(department, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (department) {
            setState(() {
              _selectedDepartment = department;
              _selectedTrack = null;
              _selectedCourseCode = 'ALL';
            });
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          key: ValueKey('attendance-program-$_selectedDepartment'),
          initialValue: _selectedTrack?.id,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: AppColors.onNavy, fontSize: 13),
          iconEnabledColor: AppColors.gold,
          decoration: decoration('Program'),
          hint: const Text(
            'Select program',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          disabledHint: const Text(
            'Select a department first',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          items: [
            for (final track in tracks)
              DropdownMenuItem(
                value: track.id,
                child: Text(
                  _trackLabel(track),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _selectedDepartment == null
              ? null
              : (id) {
                  if (id == null) return;
                  setState(() {
                    _selectedTrack = kTimetableTracks.firstWhere(
                      (track) => track.id == id,
                    );
                    _selectedCourseCode = 'ALL';
                  });
                },
        ),
      ],
    );
  }

  void _showSessionDetailModal(Map<String, dynamic> session) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final isPresent = session['status'] == 'Present';
        final isLate = session['status'] == 'Late';
        final color = isPresent
            ? const Color(0xFF34D399)
            : (isLate ? Colors.orange : const Color(0xFFF87171));

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${session['courseCode']} Attendance Session',
                    style: const TextStyle(
                      color: AppColors.onNavy,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: color),
                    ),
                    child: Text(
                      session['status'],
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                session['topic'],
                style: const TextStyle(
                  color: AppColors.onNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              _buildModalRow(
                Icons.calendar_today,
                'Session Date',
                session['date'],
              ),
              const SizedBox(height: 6),
              _buildModalRow(
                Icons.access_time,
                'Lecture Time',
                session['time'],
              ),
              const SizedBox(height: 6),
              _buildModalRow(
                Icons.location_on_outlined,
                'Lecture Hall',
                session['room'],
              ),
              const SizedBox(height: 6),
              _buildModalRow(
                Icons.person_outline,
                'Signing Lecturer',
                session['lecturer'],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  minimumSize: const Size.fromHeight(42),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    color: AppColors.navyDeep,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.gold),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.onNavy,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSessions = _filteredSessions;

    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        title: const Text(
          'Attendance Records',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. MINESUP Regulatory Policy Warning
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF261D05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.6),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.gavel, color: AppColors.gold, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'MINESUP Regulation: Minimum 75% course attendance is required to be certified for final semester examinations.',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _buildCourseSelectors(),
              const SizedBox(height: 20),

              // 2. Course Attendance Summary Carousel / Horizontal Cards
              const Text(
                'COURSE ATTENDANCE RATIOS',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              if (_selectedTrack == null)
                const Text(
                  'Select a department and program to view its timetable courses.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                )
              else
                SizedBox(
                  height: 145,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _courseSummaries.length,
                    itemBuilder: (context, i) {
                      final item = _courseSummaries[i];
                      final pct = item['percentage'] as num?;
                      final isLow = pct != null && pct < 75.0;

                      return Container(
                        width: 170,
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isLow
                                ? const Color(0xFFF87171)
                                : AppColors.border,
                            width: isLow ? 1.2 : 0.8,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  item['code'],
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                if (isLow)
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    color: Color(0xFFF87171),
                                    size: 16,
                                  ),
                              ],
                            ),
                            Text(
                              item['title'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.onNavy,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              pct == null
                                  ? 'No data'
                                  : '${pct.toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: pct == null
                                    ? AppColors.muted
                                    : (isLow
                                          ? const Color(0xFFF87171)
                                          : const Color(0xFF34D399)),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${item['attended']}/${item['total']} Sessions',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 20),

              // 3. Filter Selector
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  const Text(
                    'LOGGED SESSIONS',
                    style: TextStyle(
                      color: AppColors.onNavy,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCourseCode,
                        dropdownColor: AppColors.surface,
                        icon: const Icon(
                          Icons.filter_list,
                          size: 16,
                          color: AppColors.gold,
                        ),
                        items: _courseCodes.map((c) {
                          return DropdownMenuItem<String>(
                            value: c,
                            child: Text(
                              c,
                              style: const TextStyle(
                                color: AppColors.onNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null)
                            setState(() => _selectedCourseCode = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 4. Session Records List
              if (filteredSessions.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'No attendance records logged for this course yet.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              else
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: filteredSessions.length,
                  itemBuilder: (context, i) {
                    final session = filteredSessions[i];
                    final isPresent = session['status'] == 'Present';
                    final isLate = session['status'] == 'Late';
                    final badgeColor = isPresent
                        ? const Color(0xFF0F5132)
                        : (isLate
                              ? const Color(0xFF3B2F0F)
                              : const Color(0xFF5E1717));
                    final textColor = isPresent
                        ? const Color(0xFF34D399)
                        : (isLate ? Colors.orange : const Color(0xFFF87171));

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: Text(
                                session['courseCode'].substring(0, 3),
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${session['courseCode']}: ${session['courseTitle']}',
                                style: const TextStyle(
                                  color: AppColors.onNavy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  session['status'],
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 3),
                              Text(
                                session['topic'],
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session['date']} • ${session['time']} • ${session['room']}',
                                style: const TextStyle(
                                  color: AppColors.gold,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          onTap: () => _showSessionDetailModal(session),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
