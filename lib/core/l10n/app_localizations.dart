import 'package:flutter/material.dart';

/// Simple localization for FocusFlow.
/// Supports English (en) and Arabic (ar).
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String get languageCode => locale.languageCode;
  bool get isArabic => locale.languageCode == 'ar';

  String get(String key) {
    final map = _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    return map[key] ?? key;
  }

  // Convenience getters
  String get today => get('today');
  String get planner => get('planner');
  String get stats => get('stats');
  String get settings => get('settings');
  String get appearance => get('appearance');
  String get appTheme => get('app_theme');
  String get light => get('light');
  String get dark => get('dark');
  String get system => get('system');
  String get focusAndHabits => get('focus_and_habits');
  String get focusDuration => get('focus_duration');
  String get breakDuration => get('break_duration');
  String get habitRigidity => get('habit_rigidity');
  String get dataAndStorage => get('data_and_storage');
  String get offlineModeActive => get('offline_mode_active');
  String get offlineSubtitle => get('offline_subtitle');
  String get exportData => get('export_data');
  String get resetAllData => get('reset_all_data');
  String get about => get('about');
  String get aboutFocusFlow => get('about_focusflow');
  String get contactDeveloper => get('contact_developer');
  String get dailyProgress => get('daily_progress');
  String get upNext => get('up_next');
  String get remainingTasks => get('remaining_tasks');
  String get edit => get('edit');
  String get startFocus => get('start_focus');
  String get newTask => get('new_task');
  String get cancel => get('cancel');
  String get save => get('save');
  String get whatNeedsDone => get('what_needs_done');
  String get addDetails => get('add_details');
  String get estimatedTime => get('estimated_time');
  String get energyRequired => get('energy_required');
  String get low => get('low');
  String get medium => get('medium');
  String get high => get('high');
  String get focusType => get('focus_type');
  String get deepWork => get('deep_work');
  String get lightWork => get('light_work');
  String get highConcentration => get('high_concentration');
  String get adminChores => get('admin_chores');
  String get lifeArea => get('life_area');
  String get work => get('work');
  String get health => get('health');
  String get learning => get('learning');
  String get personal => get('personal');
  String get scheduledDate => get('scheduled_date');
  String get scheduledTime => get('scheduled_time');
  String get noDate => get('no_date');
  String get noTime => get('no_time');
  String get focusStreak => get('focus_streak');
  String get days => get('days');
  String get totalFocus => get('total_focus');
  String get tasksDone => get('tasks_done');
  String get completionRate => get('completion_rate');
  String get weeklyOverview => get('weekly_overview');
  String get dailyTracking => get('daily_tracking');
  String get planned => get('planned');
  String get actual => get('actual');
  String get language => get('language');
  String get english => get('english');
  String get arabic => get('arabic');
  String get habit => get('habit');
  String get strict => get('strict');
  String get flexible => get('flexible');
  String get relaxed => get('relaxed');
  String get resetWarning => get('reset_warning');
  String get reset => get('reset');
  String get designedBy => get('designed_by');
  String get highPriority => get('high_priority');
  String get unscheduled => get('unscheduled');
  String get reminderSet => get('reminder_set');
  String get reminderTitle => get('reminder_title');
  String get yourProgress => get('your_progress');
  String get keepMomentum => get('keep_momentum');
  String get currentStreak => get('current_streak');
  String get onFire => get('on_fire');
  String get startStreak => get('start_streak');
  String get total => get('total');
  String get done => get('done');
  String get rate => get('rate');
  String get weeklyFocus => get('weekly_focus');
  String get weeklyFocusSubtitle => get('weekly_focus_subtitle');
  String get plannedTime => get('planned_time');
  String get actualFocus => get('actual_focus');
  String get distribution => get('distribution');
  String get noData => get('no_data');
  String get minutesShort => get('minutes_short');
  String get hoursShort => get('hours_short');
  String get efficiency => get('efficiency');
  String get lifeBalance => get('life_balance');
  String get focusEncouragement => get('focus_encouragement');
  String get focusMode => get('focus_mode');
  String get currentObjective => get('current_objective');
  String get flowState => get('flow_state');
  String get resume => get('resume');
  String get pause => get('pause');
  String get finish => get('finish');
  String get endSessionEarly => get('end_session_early');
  String get appTagline => get('app_tagline');

  // Enums
  String get energyLow => get('energy_low');
  String get energyMedium => get('energy_medium');
  String get energyHigh => get('energy_high');
  String get taskDeep => get('task_deep');
  String get taskLight => get('task_light');
  String get deadlineNone => get('deadline_none');
  String get deadlineFlexible => get('deadline_flexible');
  String get deadlineSoon => get('deadline_soon');
  String get deadlineUrgent => get('deadline_urgent');
  String get areaWork => get('area_work');
  String get areaHealth => get('area_health');
  String get areaLearning => get('area_learning');
  String get areaPersonal => get('area_personal');
  String get schedule => get('schedule');
  String get selectDate => get('select_date');
  String get estimatedTimeCaps => get('estimated_time_caps');
  String get energyRequiredCaps => get('energy_required_caps');
  String get focusTypeCaps => get('focus_type_caps');
  String get lifeAreaCaps => get('life_area_caps');
  String get taskTitleHint => get('task_title_hint');
  String get taskDescHint => get('task_desc_hint');

  String get appDesignerDeveloper => get('app_designer_developer');
  String get taskDetails => get('task_details');
  String get deleteTask => get('delete_task');
  String get completed => get('completed');
  String get inProgress => get('in_progress');
  String get energyLevel => get('energy_level');
  String get taskType => get('task_type');
  String get deadline => get('deadline');
  String get postponed => get('postponed');
  String get times => get('times');
  String get created => get('created');
  String get scheduled => get('scheduled');
  String get startFocusSession => get('start_focus_session');
  String get markDone => get('mark_done');
  String get postpone => get('postpone');

  String get dataExportedTo => get('data_exported_to');
  String get exportFailed => get('export_failed');

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'today': 'Today',
      'planner': 'Planner',
      'stats': 'Stats',
      'settings': 'Settings',
      'appearance': 'APPEARANCE',
      'app_theme': 'App Theme',
      'light': 'Light',
      'dark': 'Dark',
      'system': 'System',
      'focus_and_habits': 'FOCUS & HABITS',
      'focus_duration': 'Focus Duration',
      'break_duration': 'Break Duration',
      'habit_rigidity': 'Habit Rigidity',
      'data_and_storage': 'DATA & STORAGE',
      'offline_mode_active': 'Offline Mode Active',
      'offline_subtitle': 'Your data stays locally on this device.',
      'export_data': 'Export Data (JSON)',
      'reset_all_data': 'Reset All Data',
      'about': 'ABOUT',
      'about_focusflow': 'About FocusFlow',
      'contact_developer': 'Contact the Developer',
      'daily_progress': 'DAILY PROGRESS',
      'up_next': 'Up Next',
      'remaining_tasks': 'Remaining Tasks',
      'edit': 'Edit',
      'start_focus': 'Start Focus',
      'new_task': 'New Task',
      'cancel': 'Cancel',
      'save': 'Save',
      'what_needs_done': 'What needs to be done?',
      'add_details': 'Add details, notes, or subtasks...',
      'estimated_time': 'ESTIMATED TIME',
      'energy_required': 'ENERGY REQUIRED',
      'low': 'Low',
      'medium': 'Medium',
      'high': 'High',
      'focus_type': 'FOCUS TYPE',
      'deep_work': 'Deep Work',
      'light_work': 'Light Work',
      'high_concentration': 'High concentration',
      'admin_chores': 'Admin & chores',
      'life_area': 'LIFE AREA',
      'work': 'Work',
      'health': 'Health',
      'learning': 'Learning',
      'personal': 'Personal',
      'scheduled_date': 'SCHEDULED DATE',
      'scheduled_time': 'SCHEDULED TIME',
      'no_date': 'No date',
      'no_time': 'No time',
      'focus_streak': 'Focus Streak',
      'days': 'days',
      'total_focus': 'Total Focus',
      'tasks_done': 'Tasks Done',
      'completion_rate': 'Completion',
      'weekly_overview': 'WEEKLY OVERVIEW',
      'daily_tracking': 'DAILY TRACKING',
      'planned': 'Planned',
      'actual': 'Actual',
      'language': 'Language',
      'english': 'English',
      'arabic': 'العربية',
      'habit': 'Habit',
      'strict': 'Strict',
      'flexible': 'Flexible',
      'relaxed': 'Relaxed',
      'reset_warning':
          'This will permanently delete all your tasks, habits, and focus sessions. This cannot be undone.',
      'reset': 'Reset',
      'designed_by': 'Designed and developed by Hamdy Nashat',
      'high_priority': 'High Priority',
      'unscheduled': 'Unscheduled',
      'reminder_set': 'Reminder set for',
      'reminder_title': 'Task Reminder',
      'your_progress': 'Your Progress',
      'keep_momentum': 'Keep the momentum going',
      'current_streak': 'CURRENT STREAK',
      'on_fire': "You're on fire! Keep going.",
      'start_streak': 'Complete a task to start your streak.',
      'total': 'TOTAL',
      'done': 'DONE',
      'rate': 'RATE',
      'weekly_focus': 'Weekly Focus',
      'weekly_focus_subtitle': 'Tasks completed over last 7 days',
      'planned_time': 'Planned Time',
      'actual_focus': 'Actual Focus',
      'distribution': 'Distribution across areas',
      'no_data': 'No data yet',
      'minutes_short': 'm',
      'hours_short': 'h',
      'efficiency': 'EFFICIENCY',
      'life_balance': 'Life Balance',
      'focus_encouragement': 'Stay with it.',
      'focus_mode': 'FOCUS MODE',
      'current_objective': 'CURRENT OBJECTIVE',
      'flow_state': 'Flow State',
      'resume': 'Resume',
      'pause': 'Pause',
      'finish': 'Finish',
      'end_session_early': 'End Session Early',
      'app_tagline': 'Do less. Do better.',
      'energy_low': 'Low',
      'energy_medium': 'Medium',
      'energy_high': 'High',
      'task_deep': 'Deep Work',
      'task_light': 'Light Work',
      'deadline_none': 'None',
      'deadline_flexible': 'Flexible',
      'deadline_soon': 'Soon',
      'deadline_urgent': 'Urgent',
      'area_work': 'Work',
      'area_health': 'Health',
      'area_learning': 'Learning',
      'area_personal': 'Personal',
      'schedule': 'SCHEDULE',
      'select_date': 'Select Date',
      'estimated_time_caps': 'ESTIMATED TIME',
      'energy_required_caps': 'ENERGY REQUIRED',
      'focus_type_caps': 'FOCUS TYPE',
      'life_area_caps': 'LIFE AREA',
      'task_title_hint': 'What needs to be done?',
      'task_desc_hint': 'Add details, notes, or subtasks...',
      'app_designer_developer': 'App Designer & Developer',
      'task_details': 'Task Details',
      'delete_task': 'Delete Task',
      'completed': 'Completed',
      'in_progress': 'In Progress',
      'energy_level': 'Energy Level',
      'task_type': 'Task Type',
      'deadline': 'Deadline',
      'postponed': 'Postponed',
      'times': 'times',
      'created': 'Created',
      'scheduled': 'Scheduled',
      'start_focus_session': 'Start Focus Session',
      'mark_done': 'Mark Done',
      'postpone': 'Postpone',
      'data_exported_to': 'Data exported to',
      'export_failed': 'Export failed',
    },
    'ar': {
      'today': 'اليوم',
      'planner': 'المخطط',
      'stats': 'الإحصائيات',
      'settings': 'الإعدادات',
      'appearance': 'المظهر',
      'app_theme': 'سمة التطبيق',
      'light': 'فاتح',
      'dark': 'داكن',
      'system': 'النظام',
      'focus_and_habits': 'التركيز والعادات',
      'focus_duration': 'مدة التركيز',
      'break_duration': 'مدة الاستراحة',
      'habit_rigidity': 'صرامة العادات',
      'data_and_storage': 'البيانات والتخزين',
      'offline_mode_active': 'وضع عدم الاتصال نشط',
      'offline_subtitle': 'بياناتك تبقى على هذا الجهاز فقط.',
      'export_data': 'تصدير البيانات (JSON)',
      'reset_all_data': 'إعادة تعيين جميع البيانات',
      'about': 'حول',
      'about_focusflow': 'حول FocusFlow',
      'contact_developer': 'تواصل مع المطور',
      'daily_progress': 'التقدم اليومي',
      'up_next': 'التالي',
      'remaining_tasks': 'المهام المتبقية',
      'edit': 'تعديل',
      'start_focus': 'ابدأ التركيز',
      'new_task': 'مهمة جديدة',
      'cancel': 'إلغاء',
      'save': 'حفظ',
      'what_needs_done': 'ما الذي يجب إنجازه؟',
      'add_details': 'أضف تفاصيل أو ملاحظات...',
      'estimated_time': 'الوقت المقدر',
      'energy_required': 'الطاقة المطلوبة',
      'low': 'منخفضة',
      'medium': 'متوسطة',
      'high': 'عالية',
      'focus_type': 'نوع التركيز',
      'deep_work': 'عمل عميق',
      'light_work': 'عمل خفيف',
      'high_concentration': 'تركيز عالي',
      'admin_chores': 'مهام إدارية',
      'life_area': 'مجال الحياة',
      'work': 'العمل',
      'health': 'الصحة',
      'learning': 'التعلم',
      'personal': 'شخصي',
      'scheduled_date': 'التاريخ المحدد',
      'scheduled_time': 'الوقت المحدد',
      'no_date': 'بلا تاريخ',
      'no_time': 'بلا وقت',
      'focus_streak': 'سلسلة التركيز',
      'days': 'أيام',
      'total_focus': 'إجمالي التركيز',
      'tasks_done': 'المهام المنجزة',
      'completion_rate': 'نسبة الإنجاز',
      'weekly_overview': 'نظرة أسبوعية',
      'daily_tracking': 'التتبع اليومي',
      'planned': 'المخطط',
      'actual': 'الفعلي',
      'language': 'اللغة',
      'english': 'English',
      'arabic': 'العربية',
      'habit': 'عادة',
      'strict': 'صارم',
      'flexible': 'مرن',
      'relaxed': 'مريح',
      'reset_warning':
          'سيؤدي هذا إلى حذف جميع المهام والعادات وجلسات التركيز نهائياً. لا يمكن التراجع عن هذا.',
      'reset': 'إعادة تعيين',
      'designed_by': 'تصميم وتطوير حمدي نشأت',
      'high_priority': 'أولوية عالية',
      'unscheduled': 'غير مجدول',
      'reminder_set': 'تم ضبط التذكير',
      'reminder_title': 'تذكير بالمهمة',
      'your_progress': 'تقدمك',
      'keep_momentum': 'حافظ على الزخم مستمراً',
      'current_streak': 'السلسلة الحالية',
      'on_fire': 'أنت متألق! استمر.',
      'start_streak': 'أكمل مهمة لتبدأ السلسلة.',
      'total': 'الإجمالي',
      'done': 'منجزة',
      'rate': 'المعدل',
      'weekly_focus': 'التركيز الأسبوعي',
      'weekly_focus_subtitle': 'المهام المنجزة في آخر 7 أيام',
      'planned_time': 'الوقت المخطط',
      'actual_focus': 'التركيز الفعلي',
      'distribution': 'التوزيع عبر المجالات',
      'no_data': 'لا توجد بيانات بعد',
      'minutes_short': 'د',
      'hours_short': 'س',
      'efficiency': 'الكفاءة',
      'life_balance': 'توازن الحياة',
      'focus_encouragement': 'واصل التركيز.',
      'focus_mode': 'وضع التركيز',
      'current_objective': 'الهدف الحالي',
      'flow_state': 'حالة التدفق',
      'resume': 'استئناف',
      'pause': 'إيقاف مؤقت',
      'finish': 'إنهاء',
      'end_session_early': 'إنهاء الجلسة مبكراً',
      'app_tagline': 'أنجز أسرع. أنجز بشكل أفضل.',
      'energy_low': 'منخفضة',
      'energy_medium': 'متوسطة',
      'energy_high': 'عالية',
      'task_deep': 'عمل عميق',
      'task_light': 'عمل خفيف',
      'deadline_none': 'بدون',
      'deadline_flexible': 'مرن',
      'deadline_soon': 'قريب',
      'deadline_urgent': 'عاجل',
      'area_work': 'عمل',
      'area_health': 'صحة',
      'area_learning': 'تعلم',
      'area_personal': 'شخصي',
      'schedule': 'الجدول',
      'select_date': 'اختر التاريخ',
      'estimated_time_caps': 'الوقت المقدر',
      'energy_required_caps': 'الطاقة المطلوبة',
      'focus_type_caps': 'نوع التركيز',
      'life_area_caps': 'مجال الحياة',
      'task_title_hint': 'ما الذي يجب القيام به؟',
      'task_desc_hint': 'إضافة تفاصيل، ملاحظات، أو مهام فرعية...',
      'app_designer_developer': 'مصمم ومطور التطبيقات',
      'task_details': 'تفاصيل المهمة',
      'delete_task': 'حذف المهمة',
      'completed': 'مكتملة',
      'in_progress': 'قيد التنفيذ',
      'energy_level': 'مستوى الطاقة',
      'task_type': 'نوع المهمة',
      'deadline': 'الموعد النهائي',
      'postponed': 'مؤجلة',
      'times': 'مرات',
      'created': 'تم الإنشاء',
      'scheduled': 'مجدولة',
      'start_focus_session': 'ابدأ جلسة التركيز',
      'mark_done': 'تحديد كمكتمل',
      'postpone': 'تأجيل',
      'data_exported_to': 'تم تصدير البيانات إلى',
      'export_failed': 'فشل التصدير',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
