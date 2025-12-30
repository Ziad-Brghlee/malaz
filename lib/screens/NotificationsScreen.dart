import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class NotificationsScreen extends StatefulWidget {
  final String lang;

  const NotificationsScreen({super.key, required this.lang});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> notifications = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList('notifications') ?? [];
    setState(() {
      notifications = rawList
          .map((jsonStr) => jsonDecode(jsonStr) as Map<String, dynamic>)
          .toList()
          .reversed
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lang == "ar" ? "الإشعارات" : "Notifications"),
        centerTitle: true,
      ),
      body: notifications.isEmpty
          ? Center(
              child: Text(
                widget.lang == "ar"
                    ? "لا توجد إشعارات بعد"
                    : "No notifications yet",
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text(notif['title'] ?? ''),
                  subtitle: Text(notif['message'] ?? ''),
                  trailing: Text(
                    notif['timestamp'] != null
                        ? notif['timestamp'].toString().substring(11, 16)
                        : '',
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            ),
    );
  }
}
