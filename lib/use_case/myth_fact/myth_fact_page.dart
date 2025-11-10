import 'package:buah_hati/data/models/myth_fact_model.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:flutter/material.dart';

class MythFactPage extends StatelessWidget {
  final List<MythFact> mythsFacts;
  final Function(bool, int)? onExpansionChanged;
  const MythFactPage(this.mythsFacts, this.onExpansionChanged, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mitos & Fakta",
            style: TextStyle(
              color: AppColors.secondaryColor,
            )),
        backgroundColor: AppColors.backgroundColor,
      ),
      body: mythsFacts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                ExpansionPanelList(
                  elevation: 1,
                  expandedHeaderPadding: const EdgeInsets.all(0),
                  expansionCallback: (index, isExpanded) {
                    if (onExpansionChanged != null) {
                      onExpansionChanged!(isExpanded, index);
                    }
                  },
                  children: mythsFacts.map((item) {
                    return ExpansionPanel(
                      backgroundColor: AppColors.secondaryColor,
                      headerBuilder: (context, isExpanded) {
                        return ListTile(
                          title: Text(
                            item.question,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        );
                      },
                      body: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          item.answer,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white),
                        ),
                      ),
                      isExpanded: item.isExpanded,
                    );
                  }).toList(),
                ),
              ],
            ),
    );
  }
}
