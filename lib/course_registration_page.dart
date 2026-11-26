import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'data/timetable_data.dart';

enum CourseRegistrationState {
  available,
  selected,
  registered,
  prerequisiteBlocked,
  closed,
}

class CourseOfferingItem {
  final String code;
  final String title;
  final int credits;
  final String? prerequisite;
  final String lecturer;
  final CourseRegistrationState state;
  final String? blockedReason;

  const CourseOfferingItem({
    required this.code,
    required this.title,
    required this.credits,
    this.prerequisite,
    required this.lecturer,
    required this.state,
    this.blockedReason,
  });
}

class CourseRegistrationPage extends StatefulWidget {
  const CourseRegistrationPage({
    super.key,
    this.track,
    this.initialRegisteredCodes,
    this.registrationClosed = false,
    this.hasFeeRestriction = false,
  });

  /// Optional: pre-select a program (its department is selected automatically).
  /// If null, the student chooses a department and program from the dropdowns.
  final TimetableTrack? track;

  /// Codes already registered for [track] (only used when [track] is given).
  final Set<String>? initialRegisteredCodes;
  final bool registrationClosed;
  final bool hasFeeRestriction;

  @override
  State<CourseRegistrationPage> createState() => _CourseRegistrationPageState();
}

class _CourseRegistrationPageState extends State<CourseRegistrationPage> {
  // Deadline string
  static const String registrationDeadline =
      'Deadline: 15 November 2026 • 23:59 GMT+1';

  // ─────────────────────────────────────────────────────────────
  // COURSE DATA SETTINGS
  // ─────────────────────────────────────────────────────────────

  // Default for courses without a curriculum-specific credit value.
  static const int _defaultCredits = 4;

  // Course codes = first 3 letters of the title + a number starting here
  // (201, 202, 203 ...), counted separately for each program.
  static const int _firstCodeNumber = 201;

  // false = only lecture subjects become courses.
  // true  = Lab / Studio / Bootcamp sessions are listed as courses too.
  static const bool _includePracticals = false;

  // Optional prerequisites (none given yet). Key = course title,
  // value = title of the prerequisite course, e.g.
  // 'Relational Database Design': 'Advanced Object Programming',
  static const Map<String, String> _prerequisites = {};

  String? _selectedDepartment;
  TimetableTrack? _selectedTrack;
  List<CourseOfferingItem> _allEligibleCourses = [];

  // Registered codes are kept per program, so switching programs
  // never mixes up registrations.
  final Map<String, Set<String>> _registeredByTrack = {};
  final Set<String> _selectedCourseCodes = {};
  bool _isSubmitting = false;

  Set<String> get _registeredCourseCodes {
    final id = _selectedTrack?.id;
    if (id == null) return <String>{};
    return _registeredByTrack.putIfAbsent(id, () => <String>{});
  }

  String _trackLabel(TimetableTrack t) =>
      t.level == 'Certification' ? t.name : '${t.level} ${t.name}';

  String? _departmentOf(String trackId) {
    for (final entry in kTimetableDepartments.entries) {
      if (entry.value.contains(trackId)) return entry.key;
    }
    return null;
  }

  /// Builds the course list for one program from the timetable data.
  List<CourseOfferingItem> _coursesFromTrack(TimetableTrack track) {
    final titles = timetableCourseTitles(
      track,
      includePracticals: _includePracticals,
    );
    final codeByTitle = timetableCourseCodes(
      track,
      firstCodeNumber: _firstCodeNumber,
    );

    return [
      for (final title in titles)
        CourseOfferingItem(
          code: codeByTitle[title]!,
          title: title,
          credits: kTimetableCreditsByTitle[title] ?? _defaultCredits,
          lecturer: kTimetableLecturersByTitle[title] ?? 'To be assigned',
          prerequisite: _prerequisiteText(title, codeByTitle),
          state: CourseRegistrationState.available,
        ),
    ];
  }

  String? _prerequisiteText(String title, Map<String, String> codeByTitle) {
    final prereq = _prerequisites[title];
    if (prereq == null) return null;
    final code = codeByTitle[prereq];
    return code != null ? '$code ($prereq)' : prereq;
  }

  void _loadTrack(TimetableTrack track) {
    _selectedTrack = track;
    _allEligibleCourses = _coursesFromTrack(track);
    _selectedCourseCodes.clear();
  }

  @override
  void initState() {
    super.initState();
    final preset = widget.track;
    if (preset != null) {
      _selectedDepartment = _departmentOf(preset.id);
      _loadTrack(preset);
      if (widget.initialRegisteredCodes != null) {
        _registeredByTrack[preset.id] = Set<String>.from(
          widget.initialRegisteredCodes!,
        );
      }
    }
  }

  int get _totalSelectedCredits {
    int total = 0;
    for (final c in _allEligibleCourses) {
      if (_registeredCourseCodes.contains(c.code) ||
          _selectedCourseCodes.contains(c.code)) {
        total += c.credits;
      }
    }
    return total;
  }

  void _toggleSelection(CourseOfferingItem course) {
    if (_registeredCourseCodes.contains(course.code)) return;
    if (course.state == CourseRegistrationState.prerequisiteBlocked ||
        course.state == CourseRegistrationState.closed) {
      _showPrerequisiteDetails(course);
      return;
    }

    setState(() {
      if (_selectedCourseCodes.contains(course.code)) {
        _selectedCourseCodes.remove(course.code);
      } else {
        _selectedCourseCodes.add(course.code);
      }
    });
  }

  void _showPrerequisiteDetails(CourseOfferingItem course) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(
            children: [
              Icon(
                course.state == CourseRegistrationState.closed
                    ? Icons.lock_clock
                    : Icons.warning_amber_rounded,
                color: course.state == CourseRegistrationState.closed
                    ? Colors.orange
                    : const Color(0xFFF87171),
              ),
              const SizedBox(width: 8),
              Text(
                course.state == CourseRegistrationState.closed
                    ? 'Course Closed'
                    : 'Prerequisite Requirement',
                style: const TextStyle(
                  color: AppColors.onNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${course.code}: ${course.title}',
                style: const TextStyle(
                  color: AppColors.onNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (course.prerequisite != null) ...[
                const Text(
                  'Required Prerequisite:',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    course.prerequisite!,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                course.blockedReason ??
                    'You cannot select this course at this time.',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold),
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Understood',
                style: TextStyle(
                  color: AppColors.navyDeep,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showConfirmRegistrationDialog() {
    if (widget.registrationClosed) {
      _showErrorAlert(
        'Registration is currently closed by the Academic Registrar.',
      );
      return;
    }
    if (widget.hasFeeRestriction) {
      _showErrorAlert(
        'Registration blocked: Minimum 50% tuition payment required before course enrollment.',
      );
      return;
    }

    final totalCourses =
        _registeredCourseCodes.length + _selectedCourseCodes.length;
    final totalCredits = _totalSelectedCredits;
    final programLabel = _selectedTrack == null
        ? ''
        : ' in ${_trackLabel(_selectedTrack!)}';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: AppColors.gold),
              SizedBox(width: 8),
              Text(
                'Confirm Course Registration',
                style: TextStyle(
                  color: AppColors.onNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You are registering for $totalCourses courses totaling $totalCredits Credit Units$programLabel for 2026/2027 Semester 1.',
                style: const TextStyle(
                  color: AppColors.onNavy,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Selected for Submission:',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              ..._selectedCourseCodes.map((code) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.arrow_right,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      Text(
                        code,
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold),
              onPressed: () async {
                Navigator.pop(ctx);
                await _submitCourseRegistration();
              },
              child: const Text(
                'Confirm & Submit',
                style: TextStyle(
                  color: AppColors.navyDeep,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitCourseRegistration() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() {
      _registeredCourseCodes.addAll(_selectedCourseCodes);
      _selectedCourseCodes.clear();
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Course registration submitted and validated with registry!',
        ),
        backgroundColor: Color(0xFF0F5132),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorAlert(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Color(0xFFF87171)),
            SizedBox(width: 8),
            Text(
              'Registration Notice',
              style: TextStyle(
                color: AppColors.onNavy,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold),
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
  }

  InputDecoration _dropdownDecoration(String label) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: color, width: 0.8),
    );
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 12),
      filled: true,
      fillColor: AppColors.navy,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      disabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.gold),
    );
  }

  /// Department + program dropdowns.
  Widget _buildSelectors() {
    final trackIds = _selectedDepartment == null
        ? <String>[]
        : kTimetableDepartments[_selectedDepartment]!;
    final tracks = [
      for (final id in trackIds) kTimetableTracks.firstWhere((t) => t.id == id),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedDepartment,
            isExpanded: true,
            dropdownColor: AppColors.surface,
            style: const TextStyle(color: AppColors.onNavy, fontSize: 13),
            iconEnabledColor: AppColors.gold,
            decoration: _dropdownDecoration('Department'),
            hint: const Text(
              'Select department',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            items: [
              for (final d in kTimetableDepartments.keys)
                DropdownMenuItem(
                  value: d,
                  child: Text(d, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedDepartment = value;
                _selectedTrack = null;
                _allEligibleCourses = [];
                _selectedCourseCodes.clear();
              });
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            // New key when the department changes, so this dropdown resets.
            key: ValueKey('program-$_selectedDepartment'),
            initialValue: _selectedTrack?.id,
            isExpanded: true,
            dropdownColor: AppColors.surface,
            style: const TextStyle(color: AppColors.onNavy, fontSize: 13),
            iconEnabledColor: AppColors.gold,
            decoration: _dropdownDecoration('Program'),
            hint: const Text(
              'Select program',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            disabledHint: const Text(
              'Select a department first',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            items: [
              for (final t in tracks)
                DropdownMenuItem(
                  value: t.id,
                  child: Text(_trackLabel(t), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: _selectedDepartment == null
                ? null
                : (id) {
                    if (id == null) return;
                    final track = kTimetableTracks.firstWhere(
                      (t) => t.id == id,
                    );
                    setState(() => _loadTrack(track));
                  },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        title: const Text(
          'Course Registration',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Registration Deadline & Fee Warning Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: const Color(0xFF13204D),
              child: Row(
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    color: AppColors.gold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      registrationDeadline,
                      style: TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F5132),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Open',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Department & Program selectors
            _buildSelectors(),

            // 3. Credits Calculation Indicator Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL SELECTED CREDITS',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_totalSelectedCredits / 30 Credit Units',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Min 18 • Max 30 Cr',
                    style: TextStyle(
                      color: _totalSelectedCredits < 18
                          ? const Color(0xFFF87171)
                          : const Color(0xFF34D399),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // 4. Eligible Courses List (or a prompt until a program is chosen)
            Expanded(
              child: _selectedTrack == null
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.school_outlined,
                              color: AppColors.muted,
                              size: 40,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Select your department and program to see the courses available for registration.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _allEligibleCourses.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No timetable courses have been published for this program yet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      itemCount: _allEligibleCourses.length,
                      itemBuilder: (context, i) {
                        final course = _allEligibleCourses[i];
                        final isAlreadyRegistered = _registeredCourseCodes
                            .contains(course.code);
                        final isSelected = _selectedCourseCodes.contains(
                          course.code,
                        );
                        final isBlocked =
                            course.state ==
                            CourseRegistrationState.prerequisiteBlocked;
                        final isClosed =
                            course.state == CourseRegistrationState.closed;

                        Color badgeColor = AppColors.border;
                        String statusLabel = 'Available';
                        if (isAlreadyRegistered) {
                          badgeColor = const Color(0xFF0F5132);
                          statusLabel = 'Registered';
                        } else if (isSelected) {
                          badgeColor = AppColors.gold;
                          statusLabel = 'Selected';
                        } else if (isBlocked) {
                          badgeColor = const Color(0xFF5E1717);
                          statusLabel = 'Prerequisite Blocked';
                        } else if (isClosed) {
                          badgeColor = const Color(0xFF3B2F0F);
                          statusLabel = 'Closed';
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.gold
                                  : AppColors.border,
                              width: isSelected ? 1.5 : 0.8,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              leading: Checkbox(
                                activeColor: AppColors.gold,
                                checkColor: AppColors.navyDeep,
                                value: isAlreadyRegistered || isSelected,
                                onChanged:
                                    (isAlreadyRegistered ||
                                        isBlocked ||
                                        isClosed)
                                    ? null
                                    : (_) => _toggleSelection(course),
                              ),
                              title: Row(
                                children: [
                                  Text(
                                    course.code,
                                    style: const TextStyle(
                                      color: AppColors.gold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      course.title,
                                      style: const TextStyle(
                                        color: AppColors.onNavy,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    '${course.lecturer} • ${course.credits} Credits',
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  if (course.prerequisite != null) ...[
                                    const SizedBox(height: 3),
                                    InkWell(
                                      onTap: () =>
                                          _showPrerequisiteDetails(course),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline,
                                            size: 12,
                                            color: AppColors.gold,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              'Prereq: ${course.prerequisite!}',
                                              style: const TextStyle(
                                                color: AppColors.gold,
                                                fontSize: 10.5,
                                                decoration:
                                                    TextDecoration.underline,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.navyDeep
                                        : Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // 5. Bottom Submission Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.navyDeep,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${_selectedCourseCodes.length} New Courses Selected',
                            style: const TextStyle(
                              color: AppColors.onNavy,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'Total enrolled: $_totalSelectedCredits Credits',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.navyDeep,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: (_selectedCourseCodes.isEmpty || _isSubmitting)
                          ? null
                          : _showConfirmRegistrationDialog,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.navyDeep,
                              ),
                            )
                          : const Text(
                              'Submit Registration',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
