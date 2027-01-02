import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/services/pass_service.dart';
import 'package:zsquadfitness/core/utils/date_utils.dart';
import 'package:zsquadfitness/features/admin/widgets/pass_dialog.dart';
import 'package:zsquadfitness/shared/ui/components/border_card.dart';
import 'package:zsquadfitness/shared/ui/components/custom_textfield.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

/// Admin list of clients with their clips and membership
class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Text(AppStrings.customersTitle, style: AppTextStyles.cinzel24LG),
          divider300,
          Padding(
            padding: paddingAll8.copyWith(left: 16, right: 16),
            child: CustomTextfield(
              labelText: AppStrings.searchCustomer,
              labelStyle: AppTextStyles.geist16LG,
              controller: _searchController,
              prefixIcon: const Icon(Icons.search, color: AppColors.lightGrey),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, usersSnap) {
                return StreamBuilder<Map<String, UserPass>>(
                  stream: PassService().streamAll(),
                  builder: (context, passesSnap) {
                    final users = usersSnap.data?.docs;
                    final passes = passesSnap.data;
                    if (users == null || passes == null) return cpi;

                    final rows =
                        users.where((d) => d.data()['isAdmin'] != true).where((
                          d,
                        ) {
                          if (_query.isEmpty) return true;
                          final data = d.data();
                          return '${data['Name'] ?? ''} ${data['Email'] ?? ''}'
                              .toLowerCase()
                              .contains(_query);
                        }).toList()..sort(
                          (a, b) => '${a.data()['Name'] ?? ''}'
                              .toLowerCase()
                              .compareTo(
                                '${b.data()['Name'] ?? ''}'.toLowerCase(),
                              ),
                        );

                    if (rows.isEmpty) {
                      return Center(
                        child: Text(
                          AppStrings.noCustomers,
                          style: AppTextStyles.geist16LG,
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: paddingH16.copyWith(bottom: 40),
                      itemCount: rows.length,
                      itemBuilder: (context, i) => _CustomerRow(
                        uid: rows[i].id,
                        data: rows[i].data(),
                        pass: passes[rows[i].id] ?? const UserPass(),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerRow extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> data;
  final UserPass pass;

  const _CustomerRow({
    required this.uid,
    required this.data,
    required this.pass,
  });

  @override
  Widget build(BuildContext context) {
    final name = data['Name'] as String? ?? AppStrings.unknown;
    final email = data['Email'] as String? ?? '';

    return BorderCard(
      margin: marginOnlyB,
      padding: paddingZero,
      alpha: 0.4,
      child: ListTile(
        onTap: () =>
            PassDialog.show(context, uid: uid, name: name, email: email),
        title: Text(name, style: AppTextStyles.vidaLoka20LG),
        subtitle: Text(
          email,
          style: AppTextStyles.geist14LG,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${pass.clips} ${AppStrings.clipsLeft}',
              style: AppTextStyles.geist14W.copyWith(
                color: pass.clips > 0
                    ? AppColors.neonGreen
                    : AppColors.lightGrey,
              ),
            ),
            if (pass.isMember)
              Text(
                '${AppStrings.memberUntil} ${pass.membershipUntil!.shortSv}',
                style: AppTextStyles.geist14W.copyWith(color: AppColors.gold),
              ),
          ],
        ),
      ),
    );
  }
}
