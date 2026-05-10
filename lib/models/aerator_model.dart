import 'dart:math';

class AeratorDevice {
  final String id;
  final String name;
  final String zone;
  bool isOn;
  bool isOnline;
  bool hasFault;
  double currentAmps;
  final List<double> history;
  DateTime? lastCalibrated;

  AeratorDevice({
    required this.id,
    required this.name,
    required this.zone,
    this.isOn = true,
    this.isOnline = true,
    this.hasFault = false,
    this.currentAmps = 0.0,
    required this.history,
    this.lastCalibrated,
  });

  factory AeratorDevice.random(int index,
      {bool? forceIsOn, bool? forceHasFault}) {
    final rng = Random();
    final isOn = forceIsOn ?? rng.nextBool();
    final hasFault = forceHasFault ?? (!isOn && rng.nextDouble() < 0.4);
    final currentHistory =
        List.generate(10, (_) => isOn ? 6.0 + rng.nextDouble() * 10 : 0.0);
    return AeratorDevice(
      id: 'AER-${(100 + index).toString()}',
      name: 'Aerator ${index + 1}',
      zone: '', // This will be assigned by the RelayZone
      isOn: isOn,
      isOnline: rng.nextDouble() > 0.1, // mostly online
      hasFault: hasFault,
      currentAmps: isOn ? 8.0 + rng.nextDouble() * 8 : 0.0,
      history: currentHistory,
      lastCalibrated: DateTime.now().subtract(Duration(days: rng.nextInt(30))),
    );
  }
}

class RelayZone {
  final String id;
  final String name;
  final List<AeratorDevice> devices;
  double phaseR;
  double phaseY;
  double phaseB;

  RelayZone({
    required this.id,
    required this.name,
    required this.devices,
    this.phaseR = 0.0,
    this.phaseY = 0.0,
    this.phaseB = 0.0,
  });

  double get totalCurrent {
    return phaseR + phaseY + phaseB;
  }

  bool get hasFaultyDevice {
    return devices.any((d) => d.hasFault);
  }
}

class PhaseData {
  final String name;
  final double amps;
  final double maxAmps;
  final List<double> history;

  PhaseData({
    required this.name,
    required this.amps,
    this.maxAmps = 25.0,
    required this.history,
  });

  double get percentage => (amps / maxAmps).clamp(0.0, 1.0);
}
