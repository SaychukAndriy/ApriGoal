import 'package:flutter/material.dart';



import '../../../core/theme.dart';

import '../../../l10n/l10n_ext.dart';

import '../../dashboard/repository/dashboard_repository.dart';



/// Підсумки по прийому їжі для модального вікна «ⓘ».

class MealDetailBottomSheet extends StatelessWidget {

  const MealDetailBottomSheet({

    super.key,

    required this.mealTitle,

    required this.entries,

  });



  final String mealTitle;

  final List<DashboardMealEntry> entries;



  static Future<void> show(

    BuildContext context, {

    required String mealTitle,

    required List<DashboardMealEntry> entries,

  }) {

    return showModalBottomSheet<void>(

      context: context,

      isScrollControlled: true,

      showDragHandle: true,

      backgroundColor: ApriGoalColors.surface,

      builder: (ctx) => MealDetailBottomSheet(

        mealTitle: mealTitle,

        entries: entries,

      ),

    );

  }



  @override

  Widget build(BuildContext context) {

    final l10n = context.l10n;

    final p =

        entries.fold<double>(0, (s, e) => s + e.proteinsG.toDouble());

    final c = entries.fold<double>(0, (s, e) => s + e.carbsG.toDouble());

    final f = entries.fold<double>(0, (s, e) => s + e.fatsG.toDouble());

    final fib =

        entries.fold<double>(0, (s, e) => s + (e.fiberG ?? 0));



    final h = MediaQuery.sizeOf(context).height * 0.72;



    return SizedBox(

      height: h,

      child: SafeArea(

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [

            Padding(

              padding: const EdgeInsets.fromLTRB(8, 0, 4, 0),

              child: Row(

                children: [

                  Expanded(

                    child: Text(

                      mealTitle,

                      style: const TextStyle(

                        fontWeight: FontWeight.w800,

                        fontSize: 18,

                      ),

                    ),

                  ),

                  IconButton(

                    onPressed: () => Navigator.pop(context),

                    icon: const Icon(Icons.close_rounded),

                    tooltip: l10n.close,

                  ),

                ],

              ),

            ),

            const Divider(height: 1),

            Expanded(

              child: DefaultTabController(

                length: 2,

                child: Column(

                  children: [

                    TabBar(

                      labelStyle: const TextStyle(

                        fontWeight: FontWeight.w800,

                        fontSize: 11,

                        letterSpacing: 0.2,

                      ),

                      tabs: [

                        Tab(text: l10n.nutritionalValueTab),

                        Tab(text: l10n.foodAdditivesTab),

                      ],

                    ),

                    Expanded(

                      child: TabBarView(

                        children: [

                          ListView(

                            padding: const EdgeInsets.all(16),

                            children: [

                              _macroRow(

                                context,

                                l10n.protein,

                                p.toStringAsFixed(2),

                              ),

                              _macroRow(

                                context,

                                l10n.carbs,

                                c.toStringAsFixed(2),

                              ),

                              _macroRow(

                                context,

                                l10n.fat,

                                f.toStringAsFixed(2),

                              ),

                              _macroRow(

                                context,

                                l10n.fiber,

                                fib.toStringAsFixed(0),

                                showChevron: false,

                              ),

                            ],

                          ),

                          Center(

                            child: Padding(

                              padding: const EdgeInsets.all(24),

                              child: Text(

                                l10n.dataUnavailable,

                                style: const TextStyle(

                                  fontSize: 16,

                                  color: ApriGoalColors.textSecondary,

                                ),

                              ),

                            ),

                          ),

                        ],

                      ),

                    ),

                  ],

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }



  Widget _macroRow(

    BuildContext context,

    String label,

    String value, {

    bool showChevron = true,

  }) {

    final l10n = context.l10n;

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 10),

      child: Row(

        children: [

          Expanded(

            child: Text(

              l10n.macroValue(label, value),

              style: const TextStyle(

                fontSize: 16,

                fontWeight: FontWeight.w600,

              ),

            ),

          ),

          if (showChevron)

            const Icon(Icons.chevron_right_rounded,

                color: ApriGoalColors.textHint),

        ],

      ),

    );

  }

}


