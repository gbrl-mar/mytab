import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'grafik_pengeluaran.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExpenseTracker(),
    );
  }
}

class ExpenseTracker extends StatefulWidget {
  @override
  _ExpenseTrackerState createState() => _ExpenseTrackerState();
}

class _ExpenseTrackerState extends State<ExpenseTracker> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  double saldo = 500000;
  List<Map<String, dynamic>> transactions = [];

  final TextEditingController namaController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();
  final TextEditingController saldoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    double currentSaldo = await dbHelper.getSaldo();
    List<Map<String, dynamic>> transaksiList = await dbHelper.getTransaksi();
    setState(() {
      saldo = currentSaldo;
      transactions = transaksiList;
    });
  }

  Future<void> _tambahTransaksi() async {
    String nama = namaController.text;
    double harga = double.tryParse(hargaController.text) ?? 0;
    if (nama.isNotEmpty && harga > 0) {
      await dbHelper.tambahTransaksi(nama, harga);
      namaController.clear();
      hargaController.clear();
      _loadData();
    }
  }

  Future<void> _tambahSaldo() async {
    double tambahanSaldo = double.tryParse(saldoController.text) ?? 0;
    if (tambahanSaldo > 0) {
      await dbHelper.tambahSaldo(tambahanSaldo);
      saldoController.clear();
      _loadData();
    }
  }

  Future<void> _hapusTransaksi(int id, double harga) async {
    await dbHelper.hapusTransaksi(id, harga);
    _loadData();
  }

  Future<void> _editSaldo(double jumlah) async {
    double saldoSekarang = await dbHelper.getSaldo();
    double saldoBaru = saldoSekarang + jumlah;
    await dbHelper.updateSaldo(saldoBaru);
    _loadData();
  }

  Future<void> _updateSaldo(double jumlah) async {
    await dbHelper.updateSaldo(jumlah);
    _loadData();
  }


  void _showTambahSaldoDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Tambah Saldo"),
          content: TextField(
            controller: saldoController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: "Masukkan jumlah saldo"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                double jumlah = double.tryParse(saldoController.text) ?? 0;
                if (jumlah > 0) {
                  _editSaldo(jumlah);
                }
                Navigator.of(context).pop();
              },
              child: Text("Tambah"),
            ),
          ],
        );
      },
    );
  }

  void _showEditSaldoDialog() {
    saldoController.text = saldo.toString();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Saldo"),
          content: TextField(
            controller: saldoController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: "Masukkan saldo baru"),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                double jumlah = double.tryParse(saldoController.text) ?? saldo;
                _updateSaldo(jumlah);
                Navigator.of(context).pop();
              },
              child: Text("Simpan"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blueGrey,
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              title: Text('Catat Pengeluaran'),
              onTap: () {
                Navigator.pop(context);
                _tambahTransaksi();
              },
            ),
            ListTile(
              title: Text('Print PDF'),
              onTap: () {
                Navigator.pop(context);
                // Implementasi print PDF
              },
            ),
            ListTile(
              title: Text('Grafik Pengeluaran'),
              onTap: () {
                Navigator.pop(context);
            Navigator.push(
            context,
               MaterialPageRoute(builder: (context) => GrafikPengeluaran()),
    );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.grey[300],
        elevation: 0,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.0),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Rp. ${saldo.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(width: 8),
                        IconButton(
                          icon: Icon(Icons.add, color: Colors.black),
                          onPressed: _showTambahSaldoDialog,
                        ),
                        IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: _showEditSaldoDialog,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: namaController,
              decoration: InputDecoration(labelText: 'Nama Barang'),
            ),
            TextField(
              controller: hargaController,
              decoration: InputDecoration(labelText: 'Harga Barang'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[700]),
                  onPressed: _tambahTransaksi,
                  child: Text('Tambah', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('History',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: transactions.length,
                itemBuilder: (context, index) {
                  final transaksi = transactions[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      title: Text(transaksi['nama_barang']),
                      subtitle: Text('Rp. ${transaksi['harga'].toStringAsFixed(0)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _hapusTransaksi(transaksi['id'], transaksi['harga']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),
    );
  }
}
