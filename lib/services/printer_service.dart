import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/transaction_model.dart';
import '../models/business_model.dart';
import '../models/store_model.dart';
import 'receipt_service.dart';

class PrinterService {
  static final PrinterService _instance = PrinterService._internal();
  factory PrinterService() => _instance;
  PrinterService._internal();

  final ReceiptService _receiptService = ReceiptService();

  BluetoothDevice? _connectedDevice;
  BluetoothCharacteristic? _printCharacteristic;
  StreamSubscription<BluetoothConnectionState>? _connectionSubscription;

  bool get isConnected => _connectedDevice != null;
  String? get connectedDeviceName => _connectedDevice?.platformName;

  // Scan for devices (returns simple map format for UI)
  Future<List<Map<String, dynamic>>> scanDevices() async {
    final scanResults = await scanForPrinters();
    return scanResults
        .map(
          (result) => {
            'name': result.device.platformName.isNotEmpty
                ? result.device.platformName
                : 'Unknown Device',
            'address': result.device.remoteId.toString(),
            'device': result.device,
          },
        )
        .toList();
  }

  // Scan for Bluetooth printers
  Future<List<ScanResult>> scanForPrinters({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final List<ScanResult> results = [];

    try {
      // Check if Bluetooth is on
      if (await FlutterBluePlus.isSupported == false) {
        throw Exception('Bluetooth not supported on this device');
      }

      // Start scanning
      await FlutterBluePlus.startScan(timeout: timeout);

      // Listen for scan results
      FlutterBluePlus.scanResults.listen((scanResults) {
        for (var r in scanResults) {
          // Filter for printers (usually have "print" in name or specific service UUIDs)
          if (r.device.platformName.toLowerCase().contains('print') ||
              r.device.platformName.toLowerCase().contains('pos') ||
              r.device.platformName.toLowerCase().contains('thermal')) {
            if (!results.any(
              (existing) => existing.device.remoteId == r.device.remoteId,
            )) {
              results.add(r);
            }
          }
        }
      });

      // Wait for scan to complete
      await Future.delayed(timeout);
      await FlutterBluePlus.stopScan();
    } catch (e) {
      print('Error scanning for printers: $e');
    }

    return results;
  }

  // Connect to a printer using address string
  Future<bool> connect(String address) async {
    try {
      // Find the device by address
      final scanResults = await scanForPrinters(
        timeout: const Duration(seconds: 5),
      );
      final device = scanResults
          .firstWhere(
            (result) => result.device.remoteId.toString() == address,
            orElse: () => throw Exception('Device not found'),
          )
          .device;

      return await connectToPrinter(device);
    } catch (e) {
      print('Error connecting to printer: $e');
      return false;
    }
  }

  // Connect to a printer
  Future<bool> connectToPrinter(BluetoothDevice device) async {
    try {
      await device.connect();
      _connectedDevice = device;

      // Listen for disconnection
      _connectionSubscription = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          _connectedDevice = null;
          _printCharacteristic = null;
        }
      });

      // Discover services and find print characteristic
      final services = await device.discoverServices();
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.write ||
              characteristic.properties.writeWithoutResponse) {
            _printCharacteristic = characteristic;
            break;
          }
        }
        if (_printCharacteristic != null) break;
      }

      return _printCharacteristic != null;
    } catch (e) {
      print('Error connecting to printer: $e');
      _connectedDevice = null;
      return false;
    }
  }

  // Disconnect from printer
  Future<void> disconnect() async {
    await _connectionSubscription?.cancel();
    await _connectedDevice?.disconnect();
    _connectedDevice = null;
    _printCharacteristic = null;
  }

  // Print receipt
  Future<bool> printReceipt({
    required TransactionModel transaction,
    required BusinessModel business,
    required StoreModel store,
  }) async {
    if (!isConnected || _printCharacteristic == null) {
      return false;
    }

    try {
      final receiptText = _receiptService.generateReceiptText(
        transaction: transaction,
        business: business,
        store: store,
      );

      // Convert text to ESC/POS commands
      final bytes = _textToEscPos(receiptText);

      // Send to printer in chunks
      const chunkSize = 20;
      for (var i = 0; i < bytes.length; i += chunkSize) {
        final end = (i + chunkSize > bytes.length)
            ? bytes.length
            : i + chunkSize;
        final chunk = bytes.sublist(i, end);
        await _printCharacteristic!.write(chunk, withoutResponse: true);
        await Future.delayed(const Duration(milliseconds: 50));
      }

      // Cut paper
      await _printCharacteristic!.write([
        0x1D,
        0x56,
        0x00,
      ], withoutResponse: true);

      return true;
    } catch (e) {
      print('Error printing receipt: $e');
      return false;
    }
  }

  List<int> _textToEscPos(String text) {
    final List<int> bytes = [];

    // Initialize printer
    bytes.addAll([0x1B, 0x40]); // ESC @ - Initialize
    bytes.addAll([0x1B, 0x61, 0x01]); // ESC a 1 - Center align

    // Add text
    final lines = text.split('\n');
    for (var line in lines) {
      if (line.startsWith('=') || line.startsWith('-')) {
        // Separator lines
        bytes.addAll(line.codeUnits);
      } else if (line.toUpperCase() == line && line.isNotEmpty) {
        // Bold for uppercase lines (headers)
        bytes.addAll([0x1B, 0x45, 0x01]); // ESC E 1 - Bold on
        bytes.addAll(line.codeUnits);
        bytes.addAll([0x1B, 0x45, 0x00]); // ESC E 0 - Bold off
      } else {
        bytes.addAll([0x1B, 0x61, 0x00]); // ESC a 0 - Left align
        bytes.addAll(line.codeUnits);
      }
      bytes.add(0x0A); // Line feed
    }

    // Add some spacing before cut
    bytes.addAll([0x0A, 0x0A, 0x0A]);

    return bytes;
  }

  // Test print
  Future<bool> testPrint() async {
    if (!isConnected || _printCharacteristic == null) {
      return false;
    }

    try {
      final testText =
          '''
================================
        TEST PRINT
================================
Printer connected successfully!
Device: ${_connectedDevice?.platformName ?? 'Unknown'}

Tanggal: ${DateTime.now()}
================================
''';

      final bytes = _textToEscPos(testText);

      const chunkSize = 20;
      for (var i = 0; i < bytes.length; i += chunkSize) {
        final end = (i + chunkSize > bytes.length)
            ? bytes.length
            : i + chunkSize;
        final chunk = bytes.sublist(i, end);
        await _printCharacteristic!.write(chunk, withoutResponse: true);
        await Future.delayed(const Duration(milliseconds: 50));
      }

      await _printCharacteristic!.write([
        0x1D,
        0x56,
        0x00,
      ], withoutResponse: true);

      return true;
    } catch (e) {
      print('Error test printing: $e');
      return false;
    }
  }
}
