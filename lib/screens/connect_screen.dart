import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ConnectRestaurantScreen extends StatefulWidget {
  const ConnectRestaurantScreen({super.key});

  @override
  State<ConnectRestaurantScreen> createState() =>
      _ConnectRestaurantScreenState();
}

class _ConnectRestaurantScreenState extends State<ConnectRestaurantScreen> {
  bool _isProcessing = false;
  final TextEditingController _manualIdController = TextEditingController();

  // هذه الدالة تتنفذ عند نجاح قراءة الرمز
  void _onQRViewCreated(BarcodeCapture capture) {
    if (_isProcessing) return; // منع التكرار السريع

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        _handleConnection(barcode.rawValue!);
        break; // نكتفي بأول رمز صحيح
      }
    }
  }

  void _handleConnection(String code) {
    setState(() {
      _isProcessing = true;
    });

    // إيقاف الكاميرا مؤقتاً أو إظهار لودينج
    // هنا تضع منطق الاتصال بـ Supabase
    print("Connecting to Restaurant ID: $code");

    // محاكاة الاتصال
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        // إذا نجح الاتصال
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("تم الاتصال بنجاح: $code"),
            backgroundColor: Colors.green,
          ),
        );
        // الانتقال للصفحة الرئيسية للنادل
        // Navigator.pushReplacementNamed(context, '/waiter_home');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark Mode للكاميرا
      appBar: AppBar(
        title: const Text("ربط بالمطعم"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // 1. الكاميرا (الخلفية)
          MobileScanner(
            controller: MobileScannerController(
              detectionSpeed: DetectionSpeed.normal,
              facing: CameraFacing.back,
              torchEnabled: false,
            ),
            onDetect: _onQRViewCreated,
          ),

          // 2. تصميم الواجهة فوق الكاميرا (Overlay)
          _buildOverlay(),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.black54, // تعتيم الجزء العلوي
            child: const Center(
              child: Text(
                "وجه الكاميرا نحو رمز QR في شاشة الكاشير",
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        Container(
          height: 250, // منطقة المسح الشفافة
          width: 250,
          decoration: BoxDecoration(
            border: Border.all(
              color: const Color(0xFFF3A402),
              width: 2,
            ), // إطار ذهبي
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        Expanded(
          child: Container(
            color: Colors.black54, // تعتيم الجزء السفلي
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "أو أدخل الرمز يدوياً",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualIdController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "مثلاً: PF-2026-X92",
                          hintStyle: const TextStyle(color: Colors.white30),
                          filled: true,
                          fillColor: Colors.white10,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF3A402), // ذهبي
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                      onPressed: () {
                        if (_manualIdController.text.isNotEmpty) {
                          _handleConnection(_manualIdController.text);
                        }
                      },
                      child: const Icon(Icons.arrow_forward),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
