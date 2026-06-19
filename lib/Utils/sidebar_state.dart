import 'package:flutter/material.dart';

/// Currently active sidebar item
ValueNotifier<String> activeSidebarItem = ValueNotifier("Dashboard");

/// 🔔 Notification badge count
ValueNotifier<int> notificationCount = ValueNotifier(0);

/// ⭐ Review badge count
ValueNotifier<int> reviewCount = ValueNotifier(0);

/// 🔄 Notifier to trigger dashboard refresh
final ValueNotifier<int> dashboardRefreshNotifier = ValueNotifier<int>(0);

/// 🗝️ Global key for the root Scaffold holding the bottom navigation bar
final GlobalKey<ScaffoldState> baseScaffoldKey = GlobalKey<ScaffoldState>();
