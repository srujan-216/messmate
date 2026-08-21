import 'package:flutter/material.dart';

import '../services/api_service.dart';

class StudentMenuScreen extends StatefulWidget {
  final String token;

  const StudentMenuScreen({
    super.key,
    required this.token,
  });

  @override
  State<StudentMenuScreen> createState() =>
      _StudentMenuScreenState();
}

class _StudentMenuScreenState
    extends State<StudentMenuScreen> {
  DateTime _selectedDate = DateTime.now();

  bool _isLoading = false;
  Map<String, dynamic>? _menu;
  String? _message;

  /// 'DATE' when the mess posted a menu for this exact day, 'TEMPLATE'
  /// when we are showing the usual menu for that weekday. Worth telling
  /// the student apart: the usual menu is what is normally served, not a
  /// promise about this particular day.
  String _source = 'DATE';

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  String _formatApiDate(DateTime date) {
    final year = date.year.toString();

    final month =
        date.month.toString().padLeft(2, '0');

    final day =
        date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  static const List<String> _weekdays = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  /// Dart counts Monday as 1 and Sunday as 7; the list above starts at
  /// Sunday, which is also what the backend uses for the weekly menu.
  String _weekdayName(DateTime date) =>
      _weekdays[date.weekday % 7];

  String _formatDisplayDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${_weekdayName(date)}, '
        '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  Future<void> _loadMenu() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });

    final result =
        await ApiService.getMenuByDate(
      token: widget.token,
      date: _formatApiDate(_selectedDate),
    );

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() {
        _menu = Map<String, dynamic>.from(
          result['menu'],
        );

        _source =
            result['source']?.toString() ?? 'DATE';

        _isLoading = false;
      });

      return;
    }

    setState(() {
      _menu = null;

      _message =
          result['message'] ??
          'No menu available for this date.';

      _isLoading = false;
    });
  }

  Future<void> _selectDate() async {
    final selected =
        await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (selected == null) {
      return;
    }

    setState(() {
      _selectedDate = selected;
    });

    await _loadMenu();
  }

  List<String> _mealItems(
    String mealName,
  ) {
    if (_menu == null) {
      return [];
    }

    final dynamic value =
        _menu![mealName];

    if (value is List) {
      return value
          .map(
            (item) => item.toString(),
          )
          .where(
            (item) =>
                item.trim().isNotEmpty,
          )
          .toList();
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8FAF4),

      appBar: AppBar(
        title: const Text(
          'Mess Menu',
        ),
        backgroundColor:
            const Color(0xFFF8FAF4),
      ),

      body: RefreshIndicator(
        onRefresh: _loadMenu,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding:
              const EdgeInsets.all(20),

          children: [
            const Text(
              'Daily Mess Menu',
              style: TextStyle(
                fontSize: 26,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'See what is being served in the mess.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 24),

            // ===============================================
            // DATE SELECTOR
            // ===============================================

            Card(
              child: InkWell(
                borderRadius:
                    BorderRadius.circular(12),

                onTap: _selectDate,

                child: Padding(
                  padding:
                      const EdgeInsets.all(16),

                  child: Row(
                    children: [
                      const Icon(
                        Icons
                            .calendar_month_outlined,
                        size: 28,
                      ),

                      const SizedBox(
                        width: 14,
                      ),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [
                            const Text(
                              'Selected Date',
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    Colors.grey,
                              ),
                            ),

                            const SizedBox(
                              height: 4,
                            ),

                            Text(
                              _formatDisplayDate(
                                _selectedDate,
                              ),
                              style:
                                  const TextStyle(
                                fontSize: 17,
                                fontWeight:
                                    FontWeight
                                        .w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Icon(
                        Icons
                            .arrow_drop_down,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===============================================
            // LOADING
            // ===============================================

            if (_isLoading)
              const Padding(
                padding:
                    EdgeInsets.all(40),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )

            // ===============================================
            // NO MENU
            // ===============================================

            else if (_menu == null)
              _buildNoMenu()

            // ===============================================
            // MENU
            // ===============================================

            else ...[
              if (_source == 'TEMPLATE') ...[
                Row(
                  children: [
                    Icon(
                      Icons.repeat,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        'This is the usual '
                        '${_weekdayName(_selectedDate)} menu.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
              ],

              _buildMealCard(
                icon:
                    Icons.free_breakfast,
                title: 'Breakfast',
                subtitle:
                    'Start your day',
                items:
                    _mealItems(
                  'breakfast',
                ),
              ),

              const SizedBox(height: 16),

              _buildMealCard(
                icon:
                    Icons.lunch_dining,
                title: 'Lunch',
                subtitle:
                    'Afternoon meal',
                items:
                    _mealItems(
                  'lunch',
                ),
              ),

              const SizedBox(height: 16),

              _buildMealCard(
                icon:
                    Icons.local_cafe_outlined,
                title: 'Snacks',
                subtitle:
                    'Evening refreshments',
                items:
                    _mealItems(
                  'snacks',
                ),
              ),

              const SizedBox(height: 16),

              _buildMealCard(
                icon:
                    Icons.dinner_dining,
                title: 'Dinner',
                subtitle:
                    'Evening meal',
                items:
                    _mealItems(
                  'dinner',
                ),
              ),

              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNoMenu() {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          vertical: 50,
          horizontal: 24,
        ),

        child: Column(
          children: [
            const Icon(
              Icons
                  .restaurant_menu_outlined,
              size: 65,
              color: Colors.grey,
            ),

            const SizedBox(height: 16),

            const Text(
              'No Menu Available',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              _message ??
                  'The mess menu has not been added for this date.',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 18),

            OutlinedButton.icon(
              onPressed: _loadMenu,
              icon: const Icon(
                Icons.refresh,
              ),
              label: const Text(
                'Refresh',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<String> items,
  }) {
    return Card(
      elevation: 1,

      child: Padding(
        padding:
            const EdgeInsets.all(18),

        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Container(
              width: 58,
              height: 58,

              decoration:
                  BoxDecoration(
                color:
                    const Color(
                  0xFFE9EFE3,
                ),
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),

              child: Icon(
                icon,
                size: 30,
                color:
                    const Color(
                  0xFF4F7047,
                ),
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style:
                        const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 3,
                  ),

                  Text(
                    subtitle,
                    style:
                        const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (items.isEmpty)
                    const Text(
                      'No items added',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,

                      children:
                          items.map(
                        (item) {
                          return Chip(
                            label:
                                Text(item),
                          );
                        },
                      ).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}