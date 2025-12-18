import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin notifications =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);

  await notifications.initialize(initSettings);
  runApp(const DisciplineApp());
}

/* ===========================
   NOTIFICATION HELPERS
=========================== */

Future<void> scheduleDaily(
    int id, String title, String body, int hour, int minute) async {
  final now = tz.TZDateTime.now(tz.local);
  var scheduled =
      tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

  if (scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }

  await notifications.zonedSchedule(
    id,
    title,
    body,
    scheduled,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'discipline_channel',
        'Discipline Reminders',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

/* ===========================
   WATER REMINDERS (3 LITRES)
=========================== */

void scheduleWaterReminders() {
  int id = 100;
  for (int hour = 8; hour <= 20; hour++) {
    scheduleDaily(
      id++,
      "💧 Drink Water",
      "1 glass now (Target: 3L today)",
      hour,
      0,
    );
  }
}

/* ===========================
   WEEKDAY SCHEDULE
=========================== */

void setupWeekdayReminders() {
  scheduleDaily(1, "🏃 Workout", "45 min fat-burn workout", 6, 20);
  scheduleDaily(2, "🍽 Breakfast", "2 Idlis + sambar", 7, 30);
  scheduleDaily(3, "🚬 Cigarette 1", "Slow smoking, no deep inhale", 10, 30);
  scheduleDaily(4, "🍛 Lunch", "Protein lunch (NO juice)", 13, 0);
  scheduleDaily(5, "🚬 Cigarette 2", "Last cigarette of the day", 16, 30);
  scheduleDaily(6, "🍽 Dinner", "Light dinner, no rice", 19, 0);
  scheduleDaily(7, "😴 Sleep", "Wind down & sleep", 22, 0);

  scheduleWaterReminders();
}

/* ===========================
   WEEKEND SCHEDULE
=========================== */

void setupWeekendReminders() {
  scheduleDaily(20, "🏃 Workout", "Weekend workout (don’t skip)", 7, 45);
  scheduleDaily(21, "🍽 Breakfast", "South Indian breakfast (controlled)", 9, 0);
  scheduleDaily(22, "🚬 Cigarette 1", "Slow smoking only", 11, 0);
  scheduleDaily(23, "🍛 Lunch", "Balanced meal, no binge", 14, 0);
  scheduleDaily(24, "🚬 Cigarette 2", "Last cigarette", 17, 0);
  scheduleDaily(25, "🍽 Dinner", "Light dinner", 19, 30);
  scheduleDaily(26, "😴 Sleep", "Relax & sleep", 22, 30);

  scheduleWaterReminders();
}

/* ===========================
   AUTO DAY DETECTION
=========================== */

void setupReminders() {
  final day = DateTime.now().weekday;
  if (day == DateTime.saturday || day == DateTime.sunday) {
    setupWeekendReminders();
  } else {
    setupWeekdayReminders();
  }
}

/* ===========================
   UI
=========================== */

class DisciplineApp extends StatelessWidget {
  const DisciplineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Discipline Reminder',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFEAF4FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D47A1),
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discipline Reminder"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _infoCard(
              icon: Icons.water_drop,
              title: "Water Target",
              subtitle: "3 Litres per day",
            ),
            _infoCard(
              icon: Icons.fitness_center,
              title: "Workout",
              subtitle: "45 minutes daily",
            ),
            _infoCard(
              icon: Icons.smoking_rooms,
              title: "Smoking Control",
              subtitle: "Max 2 cigarettes/day",
            ),
            _infoCard(
              icon: Icons.schedule,
              title: "Office Friendly",
              subtitle: "8 AM – 5 PM routine",
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  setupReminders();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("✅ All reminders activated"),
                    ),
                  );
                },
                child: const Text(
                  "Activate All Reminders",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue.shade700),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
