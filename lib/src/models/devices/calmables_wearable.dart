// lib/models/calmables_wearable.dart
import 'dart:async';
import '../../../open_earable_flutter.dart' show logger;
import 'package:universal_ble/universal_ble.dart';

import '../../managers/ble_gatt_manager.dart';
import 'discovered_device.dart';
import '../wearable_factory.dart';
import 'wearable.dart';

class CalmablesWearable extends Wearable {
  CalmablesWearable(
    String name,
    dynamic disconnectNotifier,
    this._deviceId,
    this._bleManager,
    this._discoveredDevice,
  ) : super(name: name, disconnectNotifier: disconnectNotifier) {
    registerCapability<BleGattManager>(_bleManager);
  }

  final BleGattManager _bleManager;
  final String _deviceId;
  // Characteristic UUID
  final String _characteristicUuid = "6bb7da44-e8b9-3e3f-6d5a-e212c378d2df";
  final String _serviceUuid = "a542957a-968b-91fa-254c-62c7a367a692";
  final DiscoveredDevice _discoveredDevice;

  @override
  Future<void> disconnect() {
    return _bleManager.disconnect(_discoveredDevice.id);
  }

  @override
  String get deviceId => _deviceId;
  String get characteristicUuid => _characteristicUuid;
  String get serviceUuid => _serviceUuid;

  Future<void> sendData(List<int> data) async {
    final writeManager = getCapability<BleGattManager>();
    if (writeManager == null) {
      logger.w('BleGattManager is null: cannot send data');
      return;
    }
    try {
      await writeManager.write(
        deviceId: deviceId,
        serviceId: _serviceUuid,
        characteristicId: _characteristicUuid,
        byteData: data,
      );
      logger.d('Sent data to Calmables: $data');
    } catch (e) {
      logger.e('Failed to send data to Calmables: $e');
    }
  }
}

class CalmablesFactory extends WearableFactory {
  @override
  Future<bool> matches(
    DiscoveredDevice device,
    List<BleService> services,
  ) async {
    if (device.name.toLowerCase().contains('calmables')) {
      return true;
    }
    return false;
  }

  @override
  Future<Wearable> createFromDevice(
    DiscoveredDevice device, {
    Set<ConnectionOption> options = const {},
  }) async {
    if (bleManager == null) {
      throw Exception("BleGattManager is not initialized");
    }

    return CalmablesWearable(
        device.name, disconnectNotifier, device.id, bleManager!, device);
  }
}
