import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sto_recap/drawer/custom_drawer.dart';
import 'package:sto_recap/page/count_qty.dart';
import 'package:sto_recap/main.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CountPage extends StatefulWidget {
  final  void Function(int) onItemTapped;

  CountPage({super.key, required this.onItemTapped});

  @override
  _CountPageState createState() => _CountPageState();
}

class _CountPageState extends State<CountPage> with RouteAware {
  bool isFlashOn = false;
  late MobileScannerController cameraController;

  TextEditingController manualInputController = TextEditingController();
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    cameraController = MobileScannerController();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    cameraController.dispose();
    manualInputController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // subscribe to route changes
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    // Restart camera here
    cameraController.start();
  }

  Future<bool> _fetchDataFromApi(String code) async {
    final url = Uri.parse('https://mspin.newarmada.biz/sto/documentation/get-store?barcode=$code');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData != null) {
          String idTag = responseData['id_tag'] ?? '';
          String area = responseData['area'] ?? '';
          String job_no = responseData['job_number'] ?? '';
          String part_no = responseData['part_number'] ?? '';
          String part_desc = responseData['material_description'] ?? '';
          String plant = responseData['plant'] ?? '';
          String customer = responseData['customer'] ?? '';

          cameraController.stop();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CountQty(
                  nomorTag: idTag,
                  area: area,
                  job_no: job_no,
                  part_no: part_no,
                  part_desc: part_desc,
                  plant: customer + ' - ' + plant,
                  onItemTapped: widget.onItemTapped,
              ),
            ),
          );
          return true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Data tidak ditemukan di database")),
          );
          return false;
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal mengambil data dari server")),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Terjadi kesalahan: $e")),
      );
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scan Tag"),
        // leading: Builder(
        //   builder: (context) => IconButton(
        //     icon: Icon(Icons.menu),
        //     onPressed: () {
        //       Scaffold.of(context).openDrawer();
        //     },
        //   ),
        // ),
      ),
      // drawer: CustomDrawer(),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                String? code = barcode.rawValue;
                if (code != null) {
                  _fetchDataFromApi(code);
                }
              }
            },
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Arahkan QR Code / Barcode ke area ini",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                SizedBox(height: 20),
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: IconButton(
                icon: Icon(
                  isFlashOn ? Icons.flashlight_on : Icons.flashlight_off,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () {
                  setState(() {
                    isFlashOn = !isFlashOn;
                    cameraController.toggleTorch();
                  });
                },
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 16,
            right: 16,
            child: TextField(
              controller: manualInputController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Masukkan kode barcode/QR manual',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (value) async {
                final code = value.trim();
                if (code.isNotEmpty && !isProcessing) {
                  setState(() {
                    isProcessing = true;
                  });
                  await _fetchDataFromApi(code);
                  setState(() {
                    isProcessing = false;
                  });
                  manualInputController.clear();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Kode tidak boleh kosong")),
                  );
                }
              },
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black,
    );
  }
}
