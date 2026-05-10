import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/aerator_model.dart';

class AppProvider extends ChangeNotifier {
  bool _isOnboarded = false;
  bool _isApproved = false;
  int _currentTab = 0;
  final List<AeratorDevice> _devices = [];
  final List<RelayZone> _relays = [];
  final Random _rng = Random();
  Timer? _liveTimer;
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isAlarmActive = false;
  bool get isAlarmActive => _isAlarmActive;

  bool get isOnboarded => _isOnboarded;
  bool get isApproved => _isApproved;

  // Profile Data
  String _userName = 'Kanna Reddy';
  String _userRole = 'Field Engineer · Zone A';
  String _userEmail = 'kanna@smartsynergies.io';

  // Notifications
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'System Online',
      'body': 'All systems are operating normally.',
      'time': '2m ago',
      'type': 'info'
    },
    {
      'title': 'Device #04 Fault',
      'body': 'Unexpected shutdown detected in Zone B.',
      'time': '15m ago',
      'type': 'error'
    },
  ];

  // Shared Access
  final List<Map<String, String>> _sharedUsers = [
    {'name': 'Rahul Kumar', 'email': 'rahul.k@example.com'},
    {'name': 'Priya Singh', 'email': 'priya.s@example.com'},
  ];

  // Refresh state
  bool _isRefreshing = false;

  // Phase data
  double _rPhase = 0;
  double _yPhase = 0;
  double _bPhase = 0;
  final List<double> _rHistory = [];
  final List<double> _yHistory = [];
  final List<double> _bHistory = [];

  // Alert toggles
  bool powerAlert = true;
  bool faultAlert = true;
  bool overcurrentAlert = false;

  // Settings
  bool darkMode = false;
  bool autoRefresh = true;
  bool soundAlerts = false;

  // Getters
  int get currentTab => _currentTab;
  List<AeratorDevice> get devices => _devices;
  List<RelayZone> get relays => _relays;
  int get totalDevices => _devices.length;
  int get workingCount => _devices.where((d) => d.isOn && !d.hasFault).length;
  int get faultCount => _devices.where((d) => d.hasFault).length;
  int get offlineCount => _devices.where((d) => !d.isOnline).length;
  int get onlineCount => _devices.where((d) => d.isOnline).length;
  List<Map<String, String>> get sharedUsers => _sharedUsers;

  String get userName => _userName;
  String get userRole => _userRole;
  String get userEmail => _userEmail;
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isRefreshing => _isRefreshing;

  double get rPhase => _rPhase;
  double get yPhase => _yPhase;
  double get bPhase => _bPhase;
  List<double> get rHistory => _rHistory;
  List<double> get yHistory => _yHistory;
  List<double> get bHistory => _bHistory;

  AppProvider() {
    _initDevices();
    _startStatusPolling();
    _initLocalNotifications();
  }

  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(initializationSettings);
    
    // Request permission for Android 13+
    await Permission.notification.request();
  }

  void _initDevices() {
    _devices.clear();
    _relays.clear();

    // We want exactly 9 working and 3 faulty.
    // Let's create an array of statuses.
    List<Map<String, dynamic>> statuses = List.generate(12, (index) {
      if (index < 9) {
        return {'isOn': true, 'hasFault': false};
      } else {
        return {'isOn': false, 'hasFault': true};
      }
    });
    statuses.shuffle(_rng); // Shuffle to randomize which ones are faulty

    final zoneNames = ['Zone A', 'Zone B', 'Zone C'];

    for (int i = 0; i < 3; i++) {
      List<AeratorDevice> relayDevices = [];
      for (int j = 0; j < 4; j++) {
        int deviceIndex = i * 4 + j;
        var status = statuses[deviceIndex];
        var device = AeratorDevice.random(deviceIndex,
            forceIsOn: status['isOn'], forceHasFault: status['hasFault']);
        // Overwrite the zone with a mutable field? Oh wait, zone is final.
        // I need to use copyWith or just modify the class if `zone` isn't final, but wait, `zone` is final in `aerator_model.dart`.
        // Wait, no, `zone` is `final String zone;` Let me recreate it.
        // Actually, let me check `aerator_model.dart`.
        // Let's just create it directly.
        device = AeratorDevice(
            id: device.id,
            name: device.name,
            zone: zoneNames[i],
            isOn: device.isOn,
            isOnline: device.isOnline,
            hasFault: device.hasFault,
            currentAmps: device.currentAmps,
            history: device.history,
            lastCalibrated: device.lastCalibrated);

        relayDevices.add(device);
        _devices.add(device);
      }
      _relays.add(RelayZone(
          id: 'RELAY-${i + 1}', name: zoneNames[i], devices: relayDevices));
    }

    _updateRelayPhases();
    _updatePhaseData();
  }

  void _updateRelayPhases() {
    for (var relay in _relays) {
      double total =
          relay.devices.fold(0.0, (sum, device) => sum + device.currentAmps);
      // Mock distribution across phases
      relay.phaseR = total * 0.33 + (_rng.nextDouble() - 0.5);
      relay.phaseY = total * 0.34 + (_rng.nextDouble() - 0.5);
      relay.phaseB = total * 0.33 + (_rng.nextDouble() - 0.5);

      // Ensure positive values
      relay.phaseR = max(0, relay.phaseR);
      relay.phaseY = max(0, relay.phaseY);
      relay.phaseB = max(0, relay.phaseB);
    }
  }

  void _updatePhaseData() {
    _rPhase = 10 + _rng.nextDouble() * 5;
    _yPhase = 9 + _rng.nextDouble() * 6;
    _bPhase = 11 + _rng.nextDouble() * 4;

    _rHistory.add(_rPhase);
    _yHistory.add(_yPhase);
    _bHistory.add(_bPhase);

    if (_rHistory.length > 20) _rHistory.removeAt(0);
    if (_yHistory.length > 20) _yHistory.removeAt(0);
    if (_bHistory.length > 20) _bHistory.removeAt(0);
  }

  // === DEVICE API ENDPOINTS ===
  // GET /status/:id
  void _startStatusPolling() {
    _liveTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_isRefreshing || !autoRefresh || !_isApproved) return;
      _updatePhaseData();
      
      bool faultFound = false;
      bool overcurrentFound = false;

      for (var d in _devices) {
        if (d.isOn) {
          double prevAmps = d.currentAmps;
          d.currentAmps = (d.currentAmps + (_rng.nextDouble() - 0.5) * 1.5)
              .clamp(6.0, 20.0);
          
          // Simulate immediate overcurrent notification
          if (d.currentAmps > 18.0 && prevAmps <= 18.0 && overcurrentAlert) {
            _addNotification(
              title: 'Overcurrent Alert',
              body: 'Device ${d.name} is drawing excessive current: ${d.currentAmps.toStringAsFixed(1)}A',
              type: 'warning',
            );
          }
        }
        
        // Randomly simulate a fault
        if (_rng.nextDouble() < 0.005 && d.isOnline && !d.hasFault && faultAlert) {
          d.hasFault = true;
          d.isOn = false;
          _addNotification(
            title: 'Device Fault',
            body: 'Critical error detected in ${d.name} (${d.zone}). Unit stopped.',
            type: 'error',
          );
        }
      }

      // Randomly simulate a power failure
      if (_rng.nextDouble() < 0.002 && powerAlert) {
        _addNotification(
          title: 'Power Failure',
          body: 'Main power supply interrupted. System running on backup.',
          type: 'error',
        );
      }
      _updateRelayPhases();
      notifyListeners();
    });
  }

  void _addNotification({required String title, required String body, required String type}) {
    _notifications.insert(0, {
      'title': title,
      'body': body,
      'time': 'Just now',
      'type': type,
    });
    if (_notifications.length > 20) _notifications.removeLast();
    
    // Show system notification
    _showSystemNotification(title, body);
    
    // Trigger Alarm
    _startAlarm();
    
    notifyListeners();
  }

  Future<void> _startAlarm() async {
    _isAlarmActive = true;
    notifyListeners();
    try {
      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.play(AssetSource('alarm.mp3'));
    } catch (e) {
      debugPrint('Error playing alarm: $e');
    }
  }

  Future<void> stopAlarm() async {
    _isAlarmActive = false;
    await _audioPlayer.stop();
    notifyListeners();
  }

  Future<void> _showSystemNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails('aerator_alerts', 'Aerator Alerts',
            importance: Importance.max,
            priority: Priority.high,
            showWhen: true);
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await _notificationsPlugin.show(
      _rng.nextInt(10000),
      title,
      body,
      platformChannelSpecifics,
    );
  }

  void removeNotification(int index) {
    if (index >= 0 && index < _notifications.length) {
      _notifications.removeAt(index);
      notifyListeners();
    }
  }

  // POST /settings/alerts
  Future<void> updateAlertSettings() async {
    // Simulate server sync
    await Future.delayed(const Duration(milliseconds: 500));
    notifyListeners();
  }

  void togglePowerAlert(bool v) {
    powerAlert = v;
    updateAlertSettings();
    notifyListeners();
  }

  void toggleFaultAlert(bool v) {
    faultAlert = v;
    updateAlertSettings();
    notifyListeners();
  }

  void toggleOvercurrentAlert(bool v) {
    overcurrentAlert = v;
    updateAlertSettings();
    notifyListeners();
  }

  // POST /:id/calibrate
  Future<void> calibrateDevice(String deviceId) async {
    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      await Future.delayed(const Duration(seconds: 1));
      _devices[index].lastCalibrated = DateTime.now();
      notifyListeners();
    }
  }

  // POST /:id/toggle-relay
  Future<void> toggleRelay(String deviceId) async {
    final index = _devices.indexWhere((d) => d.id == deviceId);
    if (index == -1) return;
    final device = _devices[index];
    await Future.delayed(const Duration(milliseconds: 500));
    device.isOn = !device.isOn;
    if (device.isOn) {
      device.currentAmps = 8.0 + _rng.nextDouble() * 8;
      device.hasFault = false;
    } else {
      device.currentAmps = 0.0;
    }
    notifyListeners();
  }

  // Helper for "All ON/OFF"
  void setAllDevices(bool on) {
    for (var d in _devices) {
      d.isOn = on;
      if (on) {
        d.currentAmps = 8.0 + _rng.nextDouble() * 8;
        d.hasFault = false;
      } else {
        d.currentAmps = 0.0;
      }
    }
    notifyListeners();
  }

  // === USER API ENDPOINTS ===
  // POST /register
  Future<void> completeOnboarding() async {
    _isRefreshing = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 2));
    _isOnboarded = true;
    _isRefreshing = false;
    notifyListeners();
    Future.delayed(const Duration(seconds: 5), () => simulateAdminApproval());
  }

  // GET /me
  Future<void> fetchUserProfile() async {
    // Mock
  }

  // POST /share
  Future<void> shareAccess(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    _sharedUsers.add({'name': 'New User', 'email': email});
    notifyListeners();
  }

  // DELETE /:email/devices/:deviceId
  Future<void> removeSharedUser(int index) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _sharedUsers.removeAt(index);
    notifyListeners();
  }

  // PUT /settings/alert-sound
  Future<void> toggleSoundAlerts(bool val) async {
    await Future.delayed(const Duration(milliseconds: 300));
    soundAlerts = val;
    notifyListeners();
  }

  // Admin simulation
  void simulateAdminApproval() {
    _isApproved = true;
    notifyListeners();
  }

  // UI State Helpers
  void setTab(int index) {
    _currentTab = index;
    notifyListeners();
  }

  void toggleDarkMode(bool val) {
    darkMode = val;
    notifyListeners();
  }

  void toggleAutoRefresh(bool val) {
    autoRefresh = val;
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  void updateProfile(String name, String role, String email) {
    _userName = name;
    _userRole = role;
    _userEmail = email;
    notifyListeners();
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }
}
