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
  final HomePageBloc _bloc = HomePageBloc();

  @override
  void initState() {
    _bloc.initData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> pages = [
      StreamBuilder(
          stream: _bloc.contentListStream,
          builder: (context, snapshot) {
            List<ContentItem>? contentList = snapshot.data;
            if (contentList == null) {
              return const SizedBox();
            }

            return EducationScreen(contentList);
          }),
      StreamBuilder(
        stream: _bloc.mythsFactsListStream,
        builder: (context, snapshot) {
          List<MythFact>? mythsFactsList = snapshot.data;
          if (mythsFactsList == null) {
            return const SizedBox();
          }
          return MythFactPage(mythsFactsList, (isExpanded, index) {
            _bloc.changeExpandedState(isExpanded, index);
          });
        },
      ),
      const MedicineTrackerPage(),
      const MedicineTrackerAdminPage(),
      const SettingsPage(),
    ];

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
          child: StreamBuilder(
              stream: _bloc.indexPageStream,
              builder: (context, snapshot) {
                int? index = snapshot.data;
                if (index == null) {
                  return const SizedBox();
                }
                return BottomNavigationBar(
                  type: BottomNavigationBarType.shifting,
                  currentIndex: index,
                  backgroundColor: AppColors.secondaryColor,
                  selectedItemColor: AppColors.onSecondaryColor,
                  unselectedItemColor: AppColors.onBackgroundColor,
                  onTap: (v) => _bloc.changeIndexPage(v),
                  items: const [
                    BottomNavigationBarItem(
                      backgroundColor: AppColors.secondaryColor,
                      activeIcon: Icon(
                        Icons.school,
                        size: 24,
                      ),
                      icon: Icon(
                        Icons.school_outlined,
                        size: 24,
                      ),
                      label: 'Edukasi',
                    ),
                    BottomNavigationBarItem(
                      backgroundColor: AppColors.secondaryColor,
                      activeIcon: Icon(
                        Icons.chat_bubble,
                        size: 24,
                      ),
                      icon: Icon(
                        Icons.chat_bubble_outline,
                        size: 24,
                      ),
                      label: 'Mitos & Fakta',
                    ),
                    BottomNavigationBarItem(
                      backgroundColor: AppColors.secondaryColor,
                      activeIcon: Icon(
                        Icons.medication,
                        size: 24,
                      ),
                      icon: Icon(
                        Icons.medication_outlined,
                        size: 24,
                      ),
                      label: 'Pengingat',
                    ),
                    BottomNavigationBarItem(
                      backgroundColor: AppColors.secondaryColor,
                      activeIcon: Icon(
                        Icons.settings,
                        size: 24,
                      ),
                      icon: Icon(
                        Icons.settings_outlined,
                        size: 24,
                      ),
                      label: 'Dashboard Pengingat',
                    ),
                    BottomNavigationBarItem(
                      backgroundColor: AppColors.secondaryColor,
                      activeIcon: Icon(
                        Icons.settings,
                        size: 24,
                      ),
                      icon: Icon(
                        Icons.settings_outlined,
                        size: 24,
                      ),
                      label: 'Pengaturan',
                    ),
                  ],
                );
              }),
        ),
        body: StreamBuilder(
            stream: _bloc.indexPageStream,
            builder: (context, snapshot) {
              int? index = snapshot.data;
              if (index == null) {
                return const SizedBox();
              }
              return pages.elementAt(index);
            }));
  }
}
