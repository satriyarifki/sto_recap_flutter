import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sto_recap/page/count_sto.dart';
import 'dart:async';
import 'dart:convert';


class CountQty extends StatefulWidget {
  // final String nik;
  final String nomorTag;
  final String area;
  final String job_no;
  final String part_no;
  final String part_desc;
  final String plant;
  final  void Function(int) onItemTapped;

  // final String qty;

  CountQty({required this.onItemTapped,required this.nomorTag, required this.area, required this.job_no, required this.part_no,required this.part_desc,required this.plant});

  @override
  _CountQtyState createState() => _CountQtyState();
}

class _CountQtyState extends State<CountQty> {
  final _formKey = GlobalKey<FormState>();
  final _textController_1 = TextEditingController();
  late TextEditingController _textController_2;
  final _textController_3 = TextEditingController();
  late TextEditingController _textController_4;
  late TextEditingController _textController_5;
  late TextEditingController _textController_6;
  late TextEditingController _textController_7;
  late TextEditingController _textController_8;
  String? _selectedGroup;


  @override
  void initState() {
    super.initState();
    // _textController_1 = TextEditingController(text: widget.nik);
    _textController_2 = TextEditingController(text: widget.nomorTag);
    // _textController_3 = TextEditingController(text: widget.qty);
    _textController_4 = TextEditingController(text: widget.area);
    _textController_5 = TextEditingController(text: widget.job_no);
    _textController_6 = TextEditingController(text: widget.part_no);
    _textController_7 = TextEditingController(text: widget.part_desc);
    _textController_8 = TextEditingController(text: widget.plant);
    _loadSavedNIK();
    _loadSavedGroup();
  }

  Future<void> _loadSavedNIK() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedNIK = prefs.getString('saved_nik');
    if (savedNIK != null) {
      setState(() {
        _textController_1.text = savedNIK;
      });
    }
  }

  Future<void> _loadSavedGroup() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedGroup = prefs.getString('saved_group');
    if (savedGroup != null) {
      setState(() {
        _selectedGroup = savedGroup;
      });
    }
  }

  Future<void> _showCustomDialog(BuildContext context, String title,
      String message) {
    return showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      String nik = _textController_1.text;
      String tagSto = _textController_2.text;
      String qty = _textController_3.text;
      String area = _textController_4.text;
      String group = _selectedGroup ?? '';

      String apiUrl = 'https://mspin.newarmada.biz/sto/documentation/update-store';

      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'nik': nik,
            'group': group,
            'tag_sto': tagSto,
            'area': area,
            'qty': qty,
          },
        );

        final responseData = jsonDecode(response.body);

        // Tambahkan debug log
        print("Response Status Code: ${response.statusCode}");
        print("Response Body: ${response.body}");

        if (response.statusCode == 200 && responseData['status'] == true) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('saved_nik', nik);
          await prefs.setString('saved_group', group);

          _showCustomDialog(context, "Berhasil", responseData['message']).then((_) {
            Navigator.pop(context);

            // Navigator.pushNamed(context, '/scan');
            // widget.onItemTapped(1);
          });
        } else {
          _showCustomDialog(context, "Gagal", responseData['message']);
        }
      } catch (e) {
        _showCustomDialog(
            context, "Error", "Terjadi masalah dengan koneksi: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recap STO"),
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   onPressed: () {
        //     Navigator.pushReplacement(
        //       context,
        //       MaterialPageRoute(builder: (context) => CountPage(onItemTapped: widget.onItemTapped)),
        //     );
        //   },
        // ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Image.asset('assets/img/icon-maj.png', width: 100),
                      const SizedBox(height: 20),
                      const Text("Recap STO", style: TextStyle(fontSize: 28)),
                      const SizedBox(height: 20),
                      const Text("PT Mekar Armada Jaya",
                          style: TextStyle(fontSize: 18)),
                      const SizedBox(height: 30),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_2,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Nomor TAG STO',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Nomor TAG STO',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.confirmation_number,
                              color: Colors.grey[600]),
                          // Border saat error muncul
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                        validator: (value) =>
                        value!.isEmpty
                            ? 'Harap masukkan Nomor TAG STO'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      widget.area.trim().isEmpty
                          ? DropdownButtonFormField<String>(
                        value: null,
                        decoration: InputDecoration(
                          labelText: 'Area',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Pilih Area Anda',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.location_on, color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle:
                          TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                        items: ['IFP', 'KORIDOR', 'METAL FINISH', 'WELDING'].map((area) {
                          return DropdownMenuItem<String>(
                            value: area,
                            child: Text(area),
                          );
                        }).toList(),
                        onChanged: (value) {
                          _textController_4.text = value!;
                        },
                        validator: (value) =>
                        (value == null || value.isEmpty) ? 'Harap pilih Area' : null,
                      )
                          : TextFormField(
                        controller: _textController_4,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Area',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Area Anda',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.location_on, color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle:
                          TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                        validator: (value) =>
                        value!.isEmpty ? 'Harap masukkan Area' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_5,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Job Number',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Job Number Anda',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.construction,
                              color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                        // validator: (value) =>
                        // value!.isEmpty
                        //     ? 'Harap masukkan Job Number'
                        //     : null,
                        validator: null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_6,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Part Number',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Part Number',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.build,
                              color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                        validator: (value) =>
                        value!.isEmpty
                            ? 'Harap masukkan Part Number'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_7,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Part Description',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Part Description',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.precision_manufacturing,
                              color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                        validator: (value) =>
                        value!.isEmpty
                            ? 'Harap masukkan Part Description'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_8,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Customer',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan Customer',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.location_city,
                              color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                        ),
                        validator: (value) =>
                        value!.isEmpty
                            ? 'Harap masukkan Customer'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Group',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Pilih Group',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.group, color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                        value: _selectedGroup, // Tetapkan nilai awal dropdown
                        items: ['A', 'B'].map((String group) {
                          return DropdownMenuItem<String>(
                            value: group,
                            child: Text(group),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedGroup = value; // Perbarui nilai _selectedGroup
                          });
                        },
                        validator: (value) => value == null ? 'Harap pilih Group' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_1,
                        decoration: InputDecoration(
                          labelText: 'NIK',
                          labelStyle: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                          hintText: 'Masukkan NIK Anda (Contoh: A.8945)',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.perm_identity, color: Colors.grey[600]),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                        validator: (value) {
                          final regex = RegExp(r'^[A-Z]\.\d+$');
                          if (value == null || value.isEmpty) {
                            return 'Harap masukkan NIK';
                          } else if (!regex.hasMatch(value)) {
                            return 'Format NIK tidak valid (Contoh: A.0000, B.0000)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _textController_3,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Qty Part/Material',
                          labelStyle: TextStyle(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          hintText: 'Masukkan jumlah part/material',
                          hintStyle: TextStyle(color: Colors.grey[400]),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey[300]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.blue, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: Icon(Icons.production_quantity_limits,
                              color: Colors.grey[600]),
                          // Border saat error muncul
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Colors.red, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          // Border saat error dan field dalam fokus
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.red, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorStyle: TextStyle(color: Colors.red,
                              fontWeight: FontWeight.w500),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16,
                              vertical: 14),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harap masukkan jumlah part/material';
                          } else if (int.tryParse(value) == null ||
                              int.parse(value) <= 0) {
                            return 'Masukkan angka yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25)),
                          ),
                          child: const Text("Simpan", style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
