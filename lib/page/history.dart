import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:sto_recap/drawer/custom_drawer.dart';
import 'count_sto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:data_table_2/data_table_2.dart';

class history extends StatefulWidget {
  final  void Function(int) onItemTapped;

  history({super.key, required this.onItemTapped});


  @override
  _historyState createState() => _historyState();
}

class _historyState extends State<history> {
  String? _nik;
  String? _selectedGroup;
  List<Map<String, dynamic>> _data = [];
  List<Map<String, dynamic>> _filteredData = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterData);
    _loadNIK();
  }

  Future<void> _loadNIK() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? nik = prefs.getString('saved_nik');
    String? savedGroup = prefs.getString('saved_group');

    if (nik == null || nik.isEmpty) {
      _showAlert();
    } else {
      setState(() {
        _nik = nik;
        _selectedGroup = savedGroup;
      });
      _fetchData(nik, savedGroup!);
    }
  }

  Future<void> _fetchData(String nik, String group) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse('https://mspin.newarmada.biz/sto/documentation/get-nik'),
        body: {
          'nik': nik,
          'group': group,
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> result = json.decode(response.body);
        setState(() {
          _data = List<Map<String, dynamic>>.from(result);
          _filterData();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        _showError('Gagal mengambil data dari server');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Terjadi kesalahan, coba lagi nanti');
    }
  }

  void _filterData() {
    String query = _searchController.text.toLowerCase();

    setState(() {
      _filteredData = _data.where((item) {
        // Example: filter by "name" field
        final partNumber = item["part_number"]?.toString().toLowerCase() ?? "";
        final idTag = item["id_tag"]?.toString().toLowerCase() ?? "";
        final qty = item["qty"]?.toString().toLowerCase() ?? "";

        return partNumber.contains(query.toLowerCase()) ||
            idTag.contains(query.toLowerCase()) ||
            qty.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _showAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('NIK Tidak Ditemukan'),
        content: Text('Silakan pindah ke halaman scan dan submit terlebih dahulu.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Navigator.pushNamed(context, '/scan');
              widget.onItemTapped(1);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_nik != null ? 'Riwayat : $_nik' : 'Riwayat NIK'),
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
      body: LayoutBuilder(
        builder: (context, constraints) {
        return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _data.isNotEmpty
                  ? SizedBox(
                    height: constraints.maxHeight,
                    width: constraints.maxWidth,
                  child: DataTable2(
                    horizontalMargin: 3,
                    headingRowHeight: 56,     // height of header row
                    headingRowColor: MaterialStateProperty.all(Colors.grey[300]), // optional
                    columnSpacing: 2,
                    // minWidth: 900,

                    // 👇 this keeps header rrow always visible
                    // fixedTopRows: 1,
                    columns: [
                      DataColumn2(label: Expanded(child:Center(child: Text('Nomor Tag',textAlign: TextAlign.center))), size: ColumnSize.M),
                      DataColumn2(label:Expanded(
                          child:Center(child: Text('Part Number',textAlign: TextAlign.center))),size: ColumnSize.L),
                      DataColumn2(label:Expanded(
                          child:Center(child: Text('Qty',textAlign: TextAlign.center))),size: ColumnSize.S),
                      DataColumn2(label:Expanded(
                          child:Center(child: Text('Action',textAlign: TextAlign.center)))),
                    ],
                    rows: _filteredData.asMap().entries.map((entry) {
                      final index = entry.key;     // the index
                      final item = entry.value;
                      TextEditingController _qtyController = TextEditingController();

                      return DataRow(
                          color: MaterialStateProperty.resolveWith<Color?>(
                                (Set<MaterialState> states) {
                              // alternate row color
                              if (index % 2 == 0) {
                                return Colors.grey[100]; // even rows
                              } else {
                                return Colors.white; // odd rows
                              }
                            },
                          ),
                          cells: [
                        DataCell(Center(child:Text(item['id_tag'].toString(),textAlign: TextAlign.center))),
                        DataCell(Center(child:Text(item['part_number'].toString(),textAlign: TextAlign.center))),
                        DataCell(Center(child:Text(item['qty'].toString(),textAlign: TextAlign.center,style: TextStyle(fontWeight: FontWeight.bold)))),
                        DataCell(
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text('Ubah Qty untuk ID ${item['id_tag']}'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        TextFormField(
                                          controller: _qtyController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            labelText: 'Qty',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // Tutup modal
                                        },
                                        child: Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        onPressed: () async {
                                          String inputQty = _qtyController.text;

                                          if (inputQty.isEmpty || int.tryParse(inputQty) == null) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Qty harus diisi dengan angka')),
                                            );
                                            return;
                                          }

                                          // Tampilkan loading dialog
                                          showDialog(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (context) => AlertDialog(
                                              content: Row(
                                                children: [
                                                  CircularProgressIndicator(),
                                                  SizedBox(width: 16),
                                                  Text('Menyimpan data...'),
                                                ],
                                              ),
                                            ),
                                          );

                                          String apiUrl = 'https://mspin.newarmada.biz/sto/documentation/rev-qty';

                                          try {
                                            final response = await http.post(
                                              Uri.parse(apiUrl),
                                              headers: {
                                                'Content-Type': 'application/x-www-form-urlencoded',
                                              },
                                              body: {
                                                'id_tag': item['id_tag'].toString(),
                                                'qty': inputQty,
                                                'nik': _nik ?? '',
                                                'group': _selectedGroup ?? '',
                                              },
                                            );

                                            Navigator.of(context).pop(); // Tutup loading dialog

                                            final responseData = json.decode(response.body);

                                            if (response.statusCode == 200 && responseData['status'] == true) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(responseData['message'])),
                                              );
                                              Navigator.of(context).pop(); // Tutup modal
                                              _fetchData(_nik!, _selectedGroup!); // Refresh data
                                            } else {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(responseData['message'] ?? 'Gagal memperbarui data.'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            Navigator.of(context).pop(); // Tutup loading dialog kalau error
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Terjadi kesalahan saat mengirim data.'),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                        child: Text('Submit'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            child: Text('Edit Qty'),
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                  )

                  : Center(child: Text('Tidak ada data ditemukan')),
            ),
          ],
        ),
      );
            })
    );
  }
}
