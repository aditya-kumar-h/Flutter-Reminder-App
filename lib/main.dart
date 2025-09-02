import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Reminder App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ReminderScreen(),
    );
  }
}

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final FlutterLocalNotificationsPlugin _notifs =
      FlutterLocalNotificationsPlugin();

  final List<String> daysOfWeek = const [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday"
  ];

  final List<String> activities = const [
    "Wake up",
    "Go to gym",
    "Breakfast",
    "Meetings",
    "Lunch",
    "Quick nap",
    "Go to library",
    "Dinner",
    "Go to sleep"
  ];

  String? selectedDay;
  TimeOfDay? selectedTime;
  String? selectedActivity;

  final List<_Reminder> reminders = [];

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _notifs.initialize(initSettings);

    await _notifs
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    const androidChannel = AndroidNotificationChannel(
      'reminder_channel',
      'Reminders',
      description: 'Daily/weekly reminders',
      importance: Importance.high,
    );
    await _notifs
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  int _weekdayIndex(String day) {
    return daysOfWeek.indexOf(day) + 1;
  }

  tz.TZDateTime _nextInstanceForWeekly(TimeOfDay time, int targetWeekday) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    while (scheduled.weekday != targetWeekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }
    return scheduled;
  }

  Future<void> _scheduleWeeklyReminder(
      {required String day,
      required TimeOfDay time,
      required String activity,
      required dynamic UILocalNotificationDateInterpretation}) async {
    final id = reminders.isEmpty ? 1 : (reminders.last.id + 1);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'reminder_channel',
        'Reminders',
        channelDescription: 'Daily/weekly reminders',
        importance: Importance.high,
        priority: Priority.high,
        ticker: 'Reminder',
      ),
    );

    final when = _nextInstanceForWeekly(time, _weekdayIndex(day));

    await _notifs.zonedSchedule(
      id,
      'Reminder: $activity',
      'It\'s time for $activity',
      when,
      details,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      androidScheduleMode: null,
    );

    setState(() {
      reminders.add(_Reminder(
        id: id,
        day: day,
        time: time,
        activity: activity,
      ));
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Reminder set: $day • ${time.format(context)} • $activity')));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => selectedTime = picked);
    }
  }

  void _addReminder() {
    if (selectedDay == null ||
        selectedTime == null ||
        selectedActivity == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please choose day, time, and activity'),
      ));
      return;
    }
    _scheduleWeeklyReminder(
      day: selectedDay!,
      time: selectedTime!,
      activity: selectedActivity!, UILocalNotificationDateInterpretation: null,
    );
  }

  Future<void> _cancelReminder(_Reminder r) async {
    await _notifs.cancel(r.id);
    setState(() {
      reminders.removeWhere((e) => e.id == r.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Reminder'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Day of week'),
              items: daysOfWeek
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => selectedDay = v),
              initialValue: selectedDay,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                selectedTime == null
                    ? 'Choose time'
                    : 'Time: ${selectedTime!.format(context)}',
              ),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Activity'),
              items: activities
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (v) => setState(() => selectedActivity = v),
              initialValue: selectedActivity,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addReminder,
              icon: const Icon(Icons.alarm_add),
              label: const Text('Add Reminder'),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text('Scheduled Reminders',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: reminders.isEmpty
                  ? const Center(child: Text('No reminders yet'))
                  : ListView.builder(
                      itemCount: reminders.length,
                      itemBuilder: (context, index) {
                        final r = reminders[index];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.alarm),
                            title: Text('${r.day} • ${r.time.format(context)}'),
                            subtitle: Text(r.activity),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _cancelReminder(r),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reminder {
  final int id;
  final String day;
  final TimeOfDay time;
  final String activity;

  _Reminder({
    required this.id,
    required this.day,
    required this.time,
    required this.activity,
  });
}
