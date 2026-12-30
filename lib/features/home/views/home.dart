import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/services/database.dart';
import 'package:zsquadfitness/core/utils/query_docs_helper.dart';
import 'package:zsquadfitness/shared/ui/components/custom_appbar.dart';
import 'package:zsquadfitness/features/home/views/home_card.dart';
import 'package:zsquadfitness/features/home/views/week_calendar.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/shared/ui/components/stream_builder_view.dart';
import 'package:zsquadfitness/shared/ui/extensions/context_extensions.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Fixed for the lifetime of the page so the query isn't rebuilt on every frame,
  // classes that pass while the app is open are filtered by upcomingOnly
  final DateTime _startOfToday = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firestore = FirebaseFirestore.instance;
    final uid = user?.uid;

    return Scaffold(
      appBar: context.isWide ? null : const CustomAppbar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            gapH20,
            Padding(
              padding: paddingH16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (uid == null)
                    const Text(
                      AppStrings.welcomeDots,
                      style: AppTextStyles.cinzel24LG,
                    )
                  else
                    // Welcome text with user profilename
                    SimpleStreamView<DocumentSnapshot>(
                      stream: DatabaseService().getUserData(uid),
                      loading: const Text(
                        AppStrings.welcomeDots,
                        style: AppTextStyles.cinzel24LG,
                      ),
                      empty: const Text(
                        '${AppStrings.welcome}, ${AppStrings.zsquader}!',
                        style: AppTextStyles.cinzel24LG,
                      ),
                      isEmpty: (doc) => !doc.exists,
                      builder: (doc) {
                        final data = doc.data() as Map<String, dynamic>?;
                        final welcomeName =
                            data?['Name'] as String? ?? AppStrings.zsquader;

                        return Text(
                          '${AppStrings.welcome}, $welcomeName!',
                          style: AppTextStyles.cinzel24LG,
                        );
                      },
                    ),

                  gapH5,
                  Text(AppStrings.bookClassText, style: AppTextStyles.geist18T),
                ],
              ),
            ),
            gapH20,

            // Load classes once and split into upcoming/past
            SimpleStreamView<QuerySnapshot<Map<String, dynamic>>>(
              stream: firestore
                  .collection('classes')
                  .where(
                    'dateRaw',
                    isGreaterThanOrEqualTo: Timestamp.fromDate(_startOfToday),
                  )
                  .orderBy('dateRaw')
                  .snapshots(),
              loading: cpi,
              empty: const Center(
                child: Padding(
                  padding: paddingAll24,
                  child: Text(
                    AppStrings.noClasses,
                    style: AppTextStyles.geist22W,
                  ),
                ),
              ),
              isEmpty: (qs) => qs.docs.isEmpty,
              builder: (qs) {
                final upcoming = QueryDocsHelper.upcomingOnly(qs.docs);
                //Not signed in: schedule loades with no booked state
                if (uid == null) {
                  return Column(
                    children: [
                      WeekCalendar(
                        key: const PageStorageKey('week_calendar'),
                        classes: upcoming,
                      ),
                      gapH10,
                      HomeCard(classes: upcoming, bookedClassIds: const {}),
                    ],
                  );
                }

                //Signed in: loading all user bookings once
                return SimpleStreamView<QuerySnapshot<Map<String, dynamic>>>(
                  stream: firestore
                      .collection('users')
                      .doc(uid)
                      .collection('bookings')
                      .snapshots(),
                  loading: Column(
                    children: [
                      WeekCalendar(
                        key: const PageStorageKey('week_calendar'),
                        classes: upcoming,
                      ),
                      gapH10,
                      HomeCard(classes: upcoming, bookedClassIds: const {}),
                    ],
                  ),
                  empty: Column(
                    children: [
                      WeekCalendar(
                        key: const PageStorageKey('week_calendar'),
                        classes: upcoming,
                      ),
                      gapH10,
                      HomeCard(classes: upcoming, bookedClassIds: const {}),
                    ],
                  ),
                  isEmpty: (bookingQs) => bookingQs.docs.isEmpty,
                  builder: (bookingQs) {
                    final bookedClassIds = bookingQs.docs
                        .map((d) => d.data()['classId'] as String?)
                        .whereType<String>()
                        .toSet();

                    return Column(
                      children: [
                        WeekCalendar(
                          key: const PageStorageKey('week_calendar'),
                          classes: upcoming,
                          bookedClassIds: bookedClassIds,
                        ),
                        gapH10,
                        HomeCard(
                          classes: upcoming,
                          bookedClassIds: bookedClassIds,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            gapBottom,
            gapH5,
          ],
        ),
      ),
    );
  }
}
