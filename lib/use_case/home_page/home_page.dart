import 'package:buah_hati/data/models/content_list_model.dart';
import 'package:buah_hati/data/models/myth_fact_model.dart';
import 'package:buah_hati/use_case/drug/medicine_tracker_admin_page.dart';
import 'package:buah_hati/use_case/drug/medicine_tracker_page.dart';
import 'package:buah_hati/use_case/education/education_page.dart';
import 'package:buah_hati/use_case/home_page/home_page_bloc.dart';
import 'package:buah_hati/use_case/myth_fact/myth_fact_page.dart';
import 'package:buah_hati/use_case/settings/setting_page.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomePageBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = HomePageBloc();
    _bloc.initData();
  }

  List<Widget> _buildPages(bool isAdmin) {
    return [
      StreamBuilder(
        stream: _bloc.contentListStream,
        builder: (context, snapshot) {
          List<ContentItem>? contentList = snapshot.data;
          if (contentList == null) return const SizedBox();
          return EducationScreen(contentList);
        },
      ),
      StreamBuilder(
        stream: _bloc.mythsFactsListStream,
        builder: (context, snapshot) {
          List<MythFact>? mythsFactsList = snapshot.data;
          if (mythsFactsList == null) return const SizedBox();
          return MythFactPage(mythsFactsList, (isExpanded, index) {
            _bloc.changeExpandedState(isExpanded, index);
          });
        },
      ),
      !isAdmin ? const MedicineTrackerPage() : const MedicineTrackerAdminPage(),
      SettingsPage(isAdmin),
    ];
  }

  List<BottomNavigationBarItem> _buildNavItems(bool isAdmin) {
    return [
      const BottomNavigationBarItem(
        backgroundColor: AppColors.secondaryColor,
        activeIcon: Icon(Icons.school, size: 24),
        icon: Icon(Icons.school_outlined, size: 24),
        label: 'Edukasi',
      ),
      const BottomNavigationBarItem(
        backgroundColor: AppColors.secondaryColor,
        activeIcon: Icon(Icons.chat_bubble, size: 24),
        icon: Icon(Icons.chat_bubble_outline, size: 24),
        label: 'Mitos & Fakta',
      ),
      !isAdmin
          ? const BottomNavigationBarItem(
              backgroundColor: AppColors.secondaryColor,
              activeIcon: Icon(Icons.medication, size: 24),
              icon: Icon(Icons.medication_outlined, size: 24),
              label: 'Pengingat',
            )
          : const BottomNavigationBarItem(
              backgroundColor: AppColors.secondaryColor,
              activeIcon: Icon(Icons.dashboard, size: 24),
              icon: Icon(Icons.dashboard_outlined, size: 24),
              label: 'Dashboard Pengingat',
            ),
      const BottomNavigationBarItem(
        backgroundColor: AppColors.secondaryColor,
        activeIcon: Icon(Icons.settings, size: 24),
        icon: Icon(Icons.settings_outlined, size: 24),
        label: 'Pengaturan',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor,
              blurRadius: 10,
            ),
          ],
        ),
        child: StreamBuilder<bool>(
          stream: _bloc.isAdminStream,
          builder: (context, adminSnap) {
            final isAdmin = adminSnap.data ?? false;
            final navItems = _buildNavItems(isAdmin);
            return StreamBuilder<int>(
              stream: _bloc.indexPageStream,
              builder: (context, indexSnap) {
                final index = indexSnap.data ?? 0;
                return BottomNavigationBar(
                  type: BottomNavigationBarType.shifting,
                  currentIndex: index,
                  backgroundColor: AppColors.secondaryColor,
                  selectedItemColor: AppColors.onSecondaryColor,
                  unselectedItemColor: AppColors.onBackgroundColor,
                  onTap: (v) => _bloc.changeIndexPage(v),
                  items: navItems,
                );
              },
            );
          },
        ),
      ),
      body: StreamBuilder<bool>(
        stream: _bloc.isAdminStream,
        builder: (context, adminSnap) {
          final isAdmin = adminSnap.data ?? false;
          final pages = _buildPages(isAdmin);
          return StreamBuilder<int>(
            stream: _bloc.indexPageStream,
            builder: (context, indexSnap) {
              final index = indexSnap.data ?? 0;
              if (index < 0 || index >= pages.length) return const SizedBox();
              return pages[index];
            },
          );
        },
      ),
    );
  }
}
