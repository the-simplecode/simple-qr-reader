import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ScannerScreen(),
    );
  }
}

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _controller = MobileScannerController();

  String? _scannedValue;
  bool _isScanning = true;
  bool _hasPermission = false;
  bool _isLoading = true;

  final List<String> _history = [];

  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _requestCameraPermission();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation = Tween<double>(begin: 0, end: 250).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _requestCameraPermission() async {
    final status = await Permission.camera.request();

    setState(() {
      _hasPermission = status.isGranted;
      _isLoading = false;
    });

    if (!status.isGranted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Camera permission required')),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) async {
    if (!_isScanning) return;

    final barcode = capture.barcodes.first;

    // ✅ Handle invalid scan
    if (barcode.rawValue == null || barcode.rawValue!.trim().isEmpty) {
      return; // silently ignore invalid scans
    }

    final value = barcode.rawValue!.trim();

    setState(() {
      _scannedValue = value;
      _isScanning = false;
      _history.insert(0, value);
    });

    await _controller.stop();

    await Clipboard.setData(ClipboardData(text: value));

    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 120);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Copied"),
                 duration: Duration(milliseconds: 300),),
      );
    }
  }

  void _scanAgain() {
    setState(() {
      _scannedValue = null;
      _isScanning = true;
    });
    _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildScanner() {
    return Container(
      height: 320,
      margin: const EdgeInsets.all(16),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_hasPermission
              ? Center(
                  child: ElevatedButton(
                    onPressed: _requestCameraPermission,
                    child: const Text('Grant Camera Permission'),
                  ),
                )
              : Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: MobileScanner(
                        controller: _controller,
                        onDetect: _onDetect,
                      ),
                    ),

                    /// Dark overlay
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),

                    /// Scan box
                    Center(
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    /// Laser animation
                    if (_isScanning)
                      AnimatedBuilder(
                        animation: _scanAnimation,
                        builder: (context, child) {
                          return Positioned(
                            top: 35 + _scanAnimation.value,
                            left: MediaQuery.of(context).size.width / 2 - 125,
                            child: Container(
                              width: 250,
                              height: 2,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Colors.greenAccent,
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
    );
  }

  Widget _buildResult() {
    if (_isScanning) return const SizedBox();

    return Column(
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 60),
        const SizedBox(height: 10),
        Text(
          _scannedValue ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _scanAgain,
          child: const Text("Scan Again"),
        ),
      ],
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text("No history yet"),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: _history.length,
        itemBuilder: (_, i) {
          final item = _history[i];
          return ListTile(
            leading: const Icon(Icons.history),
            title: Text(item),
            onTap: () async {
              await Clipboard.setData(ClipboardData(text: item));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Copied"),
                 duration: Duration(milliseconds: 300),),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scanner Pro"),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          _buildScanner(),
          _buildResult(),
          const Divider(),
          const Text("History", style: TextStyle(fontSize: 18)),
          _buildHistory(),
        ],
      ),
    );
  }
}