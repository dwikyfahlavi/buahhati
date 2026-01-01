import 'package:buah_hati/data/models/myth_fact_model.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:flutter/material.dart';

class MythFactPage extends StatefulWidget {
  final List<MythFact> mythsFacts;
  final Function(bool, int)? onExpansionChanged;
  const MythFactPage(this.mythsFacts, this.onExpansionChanged, {super.key});

  @override
  State<MythFactPage> createState() => _MythFactPageState();
}

class _MythFactPageState extends State<MythFactPage> {
  late List<MythFact> _items;
  static const hivRed = Color(0xFFE10600);

  @override
  void initState() {
    super.initState();
    _items = widget.mythsFacts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Mitos & Fakta",
          style: TextStyle(
            color: AppColors.secondaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: hivRed),
      ),
      body: _items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final isMyth = item.question.toLowerCase().contains('mitos');
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 5,
                  color: Colors.white,
                  shadowColor: hivRed.withOpacity(0.2),
                  child: ExpansionTile(
                    key: PageStorageKey(item.question),
                    initiallyExpanded: item.isExpanded,
                    onExpansionChanged: (expanded) {
                      setState(() {
                        _items[index] = item.copyWith(isExpanded: expanded);
                      });
                      widget.onExpansionChanged?.call(expanded, index);
                    },
                    tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    collapsedIconColor: hivRed,
                    iconColor: hivRed,
                    title: Row(
                      children: [
                        Icon(
                          isMyth ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                          color: isMyth ? hivRed : Colors.green,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.question,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: hivRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: hivRed.withOpacity(0.07),
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                        ),
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          item.answer,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
