import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:zsquadfitness/features/admin/views/admin_dashboard.dart';
import 'package:zsquadfitness/features/bookings/views/bookings.dart';
import 'package:zsquadfitness/features/home/views/home.dart';
import 'package:zsquadfitness/features/practice/views/practice.dart';
import 'package:zsquadfitness/features/profile/views/profile.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/shared/ui/components/desktop_nav_bar.dart';
import 'package:zsquadfitness/shared/ui/extensions/context_extensions.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Main bottom navigation bar
/// Swaps first tab by role (admin/user)
class BottomNav extends StatefulWidget {
  static final GlobalKey<BottomNavState> globalKey = GlobalKey();

  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => BottomNavState();
}

/// Tab indexes in the IndexedStack; profile and practice share the menu item
const int _profileTab = 2;
const int _practiceTab = 3;

class BottomNavState extends State<BottomNav> {
  int currentTabIndex = 1;
  final _curvedNavKey = GlobalKey<CurvedNavigationBarState>();

  int get _navIndex =>
      currentTabIndex >= _profileTab ? _profileTab : currentTabIndex;

  Future<void> _openMenu() async {
    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: paddingOnlyTB,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _menuTile(
                context,
                Icons.person_rounded,
                AppStrings.navProfile,
                _profileTab,
              ),
              _menuTile(
                context,
                Icons.ondemand_video_rounded,
                AppStrings.navPractice,
                _practiceTab,
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (choice != null) {
      setState(() => currentTabIndex = choice);
    } else {
      // The curved bar already moved to the menu item; move it back
      _curvedNavKey.currentState?.setPage(_navIndex);
    }
  }

  Widget _menuTile(BuildContext context, IconData icon, String label, int tab) {
    final selected = currentTabIndex == tab;
    final color = selected ? AppColors.neonGreen : AppColors.lightGrey;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: AppTextStyles.geist18W.copyWith(color: color)),
      onTap: () => Navigator.pop(context, tab),
    );
  }

  // Funtion used to jump directly to bookings/admin tab
  void switchToBookings() {
    setState(() {
      currentTabIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      // Listen ifs user role changes to isAdmin for other content
      stream: user != null
          ? FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots()
          : null,
      builder: (context, snapshot) {
        bool isAdmin = false;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data();
          isAdmin = data?['isAdmin'] == true;
        }
        final tabs = [
          isAdmin
              ? const AdminDashboard(key: PageStorageKey('admin'))
              : const BookingsPage(key: PageStorageKey('bookings')),
          const HomePage(key: PageStorageKey('home')),
          const ProfilePage(key: PageStorageKey('profile')),
          const PracticePage(key: PageStorageKey('practice')),
        ];
        // Hidden tabs keep their state but don't animate, so the 10-card
        // punch plays when the profile is actually shown
        final pages = IndexedStack(
          index: currentTabIndex,
          children: [
            for (var i = 0; i < tabs.length; i++)
              TickerMode(enabled: i == currentTabIndex, child: tabs[i]),
          ],
        );

        if (context.isWide) {
          return Scaffold(
            appBar: DesktopNavBar(
              currentIndex: currentTabIndex,
              onTap: (index) => setState(() => currentTabIndex = index),
              items: [
                const DesktopNavItem(1, Icons.home_rounded, AppStrings.navHome),
                isAdmin
                    ? const DesktopNavItem(
                        0,
                        Icons.dashboard_rounded,
                        AppStrings.navAdmin,
                      )
                    : const DesktopNavItem(
                        0,
                        Icons.calendar_month_rounded,
                        AppStrings.navBookings,
                      ),
                const DesktopNavItem(
                  _practiceTab,
                  Icons.ondemand_video_rounded,
                  AppStrings.navPractice,
                ),
                const DesktopNavItem(
                  _profileTab,
                  Icons.person_rounded,
                  AppStrings.navProfile,
                ),
              ],
            ),
            body: pages,
          );
        }

        return Scaffold(
          extendBody: true,
          body: pages,
          bottomNavigationBar: CurvedNavigationBar(
            height: 70,
            backgroundColor: Colors.transparent,
            color: AppColors.lightBg,
            buttonBackgroundColor: const Color.fromRGBO(157, 255, 0, 0.18),
            animationDuration: duration500,
            key: _curvedNavKey,
            index: _navIndex,
            onTap: (int index) {
              if (index == _profileTab) {
                _openMenu();
                return;
              }
              setState(() {
                currentTabIndex = index;
              });
            },
            items: [
              Padding(
                padding: paddingOnlyTB,
                child: Icon(
                  isAdmin
                      ? Icons.dashboard_rounded
                      : Icons.calendar_month_rounded,
                  size: 40,
                  color: currentTabIndex == 0
                      ? AppColors.neonGreen
                      : AppColors.lightGrey,
                ),
              ),
              Padding(
                padding: paddingOnlyTB,
                child: Icon(
                  Icons.home_rounded,
                  size: 40,
                  color: currentTabIndex == 1
                      ? AppColors.neonGreen
                      : AppColors.lightGrey,
                ),
              ),
              Padding(
                padding: paddingOnlyTB,
                child: Icon(
                  Icons.menu_rounded,
                  size: 40,
                  color: currentTabIndex >= _profileTab
                      ? AppColors.neonGreen
                      : AppColors.lightGrey,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
