import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const DiceApp());
}

class DiceApp extends StatelessWidget {
  const DiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Zar Oyunu',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pinkAccent,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: const DiceHome(),
    );
  }
}

class DiceHome extends StatefulWidget {
  const DiceHome({super.key});

  @override
  State<DiceHome> createState() => _DiceHomeState();
}

class _DiceHomeState extends State<DiceHome> {
  final Random _random = Random();
  int _dice1 = 1;
  int _dice2 = 1;
  bool _isRolling = false;

  final List<ScoreRow> _scoreRows = [];

  late final TextEditingController _group1NameController;
  late final TextEditingController _group2NameController;

  int _group1Total = 0;
  int _group2Total = 0;

  @override
  void initState() {
    super.initState();
    _addRow(); // başlangıçta bir satır olsun

    _group1NameController = TextEditingController(text: 'Mavi Takım');
    _group2NameController = TextEditingController(text: 'Kırmızı Takım');
  }

  void _rollDice() async {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
    });

    HapticFeedback.mediumImpact();

    for (int i = 0; i < 12; i++) {
      await Future.delayed(const Duration(milliseconds: 60));
      setState(() {
        _dice1 = _random.nextInt(6) + 1;
        _dice2 = _random.nextInt(6) + 1;
      });
    }

    setState(() {
      _isRolling = false;
    });
  }

  void _addRow() {
    setState(() {
      _scoreRows.add(ScoreRow());
    });
  }

  void _calculateTotals() {
    int total1 = 0;
    int total2 = 0;

    for (final row in _scoreRows) {
      final v1 = int.tryParse(row.left.text.trim()) ?? 0;
      final v2 = int.tryParse(row.right.text.trim()) ?? 0;
      total1 += v1;
      total2 += v2;
    }

    final group1Name =
        _group1NameController.text.isEmpty
            ? 'Grup 1'
            : _group1NameController.text;
    final group2Name =
        _group2NameController.text.isEmpty
            ? 'Grup 2'
            : _group2NameController.text;

    setState(() {
      _group1Total = total1;
      _group2Total = total2;
    });

    HapticFeedback.selectionClick();

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return _WinnerDialog(
          group1Name: group1Name,
          group2Name: group2Name,
          group1Total: total1,
          group2Total: total2,
        );
      },
    );
  }

  @override
  void dispose() {
    for (final row in _scoreRows) {
      row.dispose();
    }
    _group1NameController.dispose();
    _group2NameController.dispose();
    super.dispose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // 👈 klavye açılınca alanı daralt
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bottomInset = MediaQuery.of(context).viewInsets.bottom;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFF1F5), // üstte pembe
                  Color(0xFFE5EDFF), // altta hafif mor
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                // 👇 klavye açılınca alttan boşluk ekle
                padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
                child: ConstrainedBox(
                  // içerik ekran yüksekliğinden küçükse bile tam doldursun
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      // ÜST KART (BAŞLIK + ZARLAR + BUTON)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              "Zar Oyunu",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFEEF3),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                "Zarları at, puan tablosunu doldur, en düşük skor kazansın.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // ZARLAR
                            GestureDetector(
                              onTap: _rollDice,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _DiceBox(value: _dice1),
                                      const SizedBox(width: 16),
                                      _DiceBox(value: _dice2),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Zar alanına dokunarak at",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            // ZAR AT BUTONU
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _rollDice,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF3D70),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  elevation: 6,
                                  shadowColor: const Color(
                                    0xFFFF3D70,
                                  ).withOpacity(0.4),
                                ),
                                child: Text(
                                  _isRolling ? "Zar atılıyor..." : "Zar At",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ALT KART (PUAN TABLOSU)
                      _ScoreBoard(
                        rows: _scoreRows,
                        onAddRow: _addRow,
                        onCalculateTotals: _calculateTotals,
                        group1NameController: _group1NameController,
                        group2NameController: _group2NameController,
                        group1Total: _group1Total,
                        group2Total: _group2Total,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Zar kutusu (görünüm) – Stitch kartlarına yakın
class _DiceBox extends StatelessWidget {
  final int value;

  const _DiceBox({required this.value});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: _DiceFace(value: value),
      ),
    );
  }
}

/// Zar yüzeyindeki noktalar
class _DiceFace extends StatelessWidget {
  final int value;

  const _DiceFace({required this.value});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final double pipSize = size.shortestSide * 0.18;

        List<Offset> positions = _pipPositions(value);

        return Stack(
          children:
              positions
                  .map(
                    (offset) => Positioned(
                      left: offset.dx * size.width - pipSize / 2,
                      top: offset.dy * size.height - pipSize / 2,
                      child: Container(
                        width: pipSize,
                        height: pipSize,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF973AF), // pembe ton
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
        );
      },
    );
  }

  List<Offset> _pipPositions(int value) {
    const center = Offset(0.5, 0.5);
    const topLeft = Offset(0.25, 0.25);
    const topRight = Offset(0.75, 0.25);
    const bottomLeft = Offset(0.25, 0.75);
    const bottomRight = Offset(0.75, 0.75);
    const midLeft = Offset(0.25, 0.5);
    const midRight = Offset(0.75, 0.5);

    switch (value) {
      case 1:
        return [center];
      case 2:
        return [topLeft, bottomRight];
      case 3:
        return [topLeft, center, bottomRight];
      case 4:
        return [topLeft, topRight, bottomLeft, bottomRight];
      case 5:
        return [topLeft, topRight, center, bottomLeft, bottomRight];
      case 6:
        return [topLeft, topRight, midLeft, midRight, bottomLeft, bottomRight];
      default:
        return [center];
    }
  }
}

/// Tek satır için iki kolon controller tutan model
class ScoreRow {
  final TextEditingController left;
  final TextEditingController right;

  ScoreRow() : left = TextEditingController(), right = TextEditingController();

  void dispose() {
    left.dispose();
    right.dispose();
  }
}

/// Puan tablosu kartı – Stitch tasarımına göre
class _ScoreBoard extends StatelessWidget {
  final List<ScoreRow> rows;
  final VoidCallback onAddRow;
  final VoidCallback onCalculateTotals;
  final TextEditingController group1NameController;
  final TextEditingController group2NameController;
  final int group1Total;
  final int group2Total;

  const _ScoreBoard({
    required this.rows,
    required this.onAddRow,
    required this.onCalculateTotals,
    required this.group1NameController,
    required this.group2NameController,
    required this.group1Total,
    required this.group2Total,
  });

  @override
  Widget build(BuildContext context) {
    final group1Name =
        group1NameController.text.isEmpty
            ? 'Grup 1'
            : group1NameController.text;
    final group2Name =
        group2NameController.text.isEmpty
            ? 'Grup 2'
            : group2NameController.text;

    // Öndeki gruba göre renk seçimi (az puan kazansın)
    Color color1 = Colors.black87;
    Color color2 = Colors.black87;

    if (group1Total < group2Total) {
      color1 = Colors.green.shade700;
      color2 = Colors.grey.shade700;
    } else if (group2Total < group1Total) {
      color2 = Colors.green.shade700;
      color1 = Colors.grey.shade700;
    }

    String winnerText;
    if (group1Total == 0 && group2Total == 0) {
      winnerText = "Kazanan grup: -";
    } else if (group1Total == group2Total) {
      winnerText = "Kazanan grup: Berabere";
    } else if (group1Total < group2Total) {
      winnerText = "Kazanan grup: $group1Name";
    } else {
      winnerText = "Kazanan grup: $group2Name";
    }

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Puan Tablosu",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            "Her elin puanlarını girin, Hesapla ile kazananı görün.",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 14),

          // Grup isim alanları
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: group1NameController,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: "Takım Adı",
                    hintText: "Grup 1",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: group2NameController,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: "Takım Adı",
                    hintText: "Grup 2",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Satırlar
          SizedBox(
            height: 150,
            child: ListView.builder(
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final row = rows[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Expanded(child: _ScoreField(controller: row.left)),
                      const SizedBox(width: 12),
                      Expanded(child: _ScoreField(controller: row.right)),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Toplamlar (az puan yeşil)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF2F8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "$group1Name toplam: $group1Total",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: color1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "$group2Name toplam: $group2Total",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: color2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  winnerText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        (winnerText.contains("Kazanan grup:") &&
                                !winnerText.endsWith("-"))
                            ? Colors.green.shade700
                            : Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Butonlar: Satır ekle + Hesapla
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: onAddRow,
              icon: const Icon(Icons.add, size: 18),
              label: const Text("Satır Ekle"),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFF3D70),
                backgroundColor: const Color(0xFFFFEEF3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCalculateTotals,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF111827),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                "Hesapla",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Puan giriş alanı
class _ScoreField extends StatelessWidget {
  final TextEditingController controller;

  const _ScoreField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFFDF2F8),
        hintText: "0",
        hintStyle: const TextStyle(fontSize: 12),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// Stitch tarzı kazanan popup
class _WinnerDialog extends StatelessWidget {
  final String group1Name;
  final String group2Name;
  final int group1Total;
  final int group2Total;

  const _WinnerDialog({
    required this.group1Name,
    required this.group2Name,
    required this.group1Total,
    required this.group2Total,
  });

  @override
  Widget build(BuildContext context) {
    String title;
    String description = "En düşük skor kazandı.";

    int winnerFlag; // 0: none, 1: draw, 2: g1, 3: g2

    if (group1Total == 0 && group2Total == 0) {
      title = "Puan girilmedi";
      description = "Önce her el için puanları yazıp tekrar deneyin.";
      winnerFlag = 0;
    } else if (group1Total == group2Total) {
      title = "Berabere";
      description =
          "$group1Name ve $group2Name aynı puanda.\nToplam puan: $group1Total";
      winnerFlag = 1;
    } else if (group1Total < group2Total) {
      title = "${group1Name.toUpperCase()} KAZANDI!";
      winnerFlag = 2;
    } else {
      title = "${group2Name.toUpperCase()} KAZANDI!";
      winnerFlag = 3;
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // rozet ikon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE4EC),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events,
                color: Color(0xFFFF3D70),
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),

            if (winnerFlag != 0) ...[
              _WinnerTeamRow(
                name: group1Name,
                total: group1Total,
                isWinner: winnerFlag == 2,
                color: const Color(0xFF2563EB),
              ),
              const SizedBox(height: 8),
              _WinnerTeamRow(
                name: group2Name,
                total: group2Total,
                isWinner: winnerFlag == 3,
                color: const Color(0xFFEF4444),
              ),
              const SizedBox(height: 16),
            ],

            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF3D70),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 6,
                  shadowColor: const Color(0xFFFF3D70).withOpacity(0.4),
                ),
                child: const Text(
                  "Tamam",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WinnerTeamRow extends StatelessWidget {
  final String name;
  final int total;
  final bool isWinner;
  final Color color;

  const _WinnerTeamRow({
    required this.name,
    required this.total,
    required this.isWinner,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isWinner ? const Color(0xFFFFF1F5) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(30),
        border:
            isWinner
                ? Border.all(color: const Color(0xFFFF3D70), width: 2)
                : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color,
            child: const Icon(Icons.group, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade900,
              ),
            ),
          ),
          Text(
            "Total: $total",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isWinner ? Colors.grey.shade900 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
