enum PrinterConnectionType { bluetooth, network, usb }

/// Status of the printer connection
enum PrinterStatus { disconnected, connecting, connected, printing, error }

/// Represents a discovered printer
class PrinterDevice {
  final String name;
  final String address; // IP:port or BT address
  final PrinterConnectionType type;

  PrinterDevice({
    required this.name,
    required this.address,
    required this.type,
  });

  @override
  String toString() => '$name ($address)';

  Map<String, dynamic> toJson() => {
    'name': name,
    'address': address,
    'type': type.name,
  };

  factory PrinterDevice.fromJson(Map<String, dynamic> json) {
    return PrinterDevice(
      name: json['name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      type: PrinterConnectionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => PrinterConnectionType.bluetooth,
      ),
    );
  }
}

/// Abstract class defining the contract for printer operations
abstract class PrinterAdapter {
  /// Connects to a specific printer device
  Future<bool> connect(PrinterDevice device);

  /// Disconnects from the current printer
  Future<void> disconnect();

  /// Prints raw bytes
  Future<bool> printBytes(List<int> bytes);

  /// Prints text
  Future<bool> printText(String text);

  /// Discovers available printers
  Future<List<PrinterDevice>> discover(
    PrinterConnectionType type, {
    void Function(List<PrinterDevice> devices)? onUpdate,
  });
}
