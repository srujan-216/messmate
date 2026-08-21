import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ManageMenuScreen extends StatefulWidget {
  final String token;

  const ManageMenuScreen({
    super.key,
    required this.token,
  });

  @override
  State<ManageMenuScreen> createState() =>
      _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  DateTime _selectedDate = DateTime.now();

  final TextEditingController _breakfastController =
      TextEditingController();

  final TextEditingController _lunchController =
      TextEditingController();

  final TextEditingController _snacksController =
      TextEditingController();

  final TextEditingController _dinnerController =
      TextEditingController();

  bool _isLoading = false;
  bool _isSaving = false;
  bool _menuExists = false;

  /// Where the items on screen came from.
  ///   DATE      a menu written for this exact date
  ///   TEMPLATE  the usual menu for this weekday
  ///   NONE      nothing set up yet
  String _source = 'NONE';

  /// false = editing this one date. true = editing every Wednesday (etc).
  ///
  /// Defaults to the single date on purpose. Changing the usual menu for
  /// every future Wednesday is the bigger action of the two and should
  /// never happen because someone did not notice which mode they were in.
  bool _editingTemplate = false;

  static const List<String> _weekdayNames = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// 0 = Sunday, matching the backend and JavaScript's getUTCDay().
  int get _weekday => _selectedDate.weekday % 7;

  String get _weekdayName => _weekdayNames[_weekday];

  String get _formattedDate {
    final year = _selectedDate.year;
    final month = _selectedDate.month.toString().padLeft(2, '0');
    final day = _selectedDate.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  /// What the admin actually reads: "Wed, 19 Aug 2026".
  String get _friendlyDate {
    final weekdayShort = _weekdayName.substring(0, 3);
    final month = _monthNames[_selectedDate.month - 1];

    return '$weekdayShort, ${_selectedDate.day} $month ${_selectedDate.year}';
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMenu();
    });
  }

  List<String> _textToList(String text) {
    return text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  String _listToText(dynamic items) {
    if (items is List) {
      return items.map((item) => item.toString()).join(', ');
    }

    return '';
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      _selectedDate = pickedDate;
    });

    await _loadMenu();
  }

  void _fillFields(Map<String, dynamic> menu) {
    _breakfastController.text = _listToText(menu['breakfast']);
    _lunchController.text = _listToText(menu['lunch']);
    _snacksController.text = _listToText(menu['snacks']);
    _dinnerController.text = _listToText(menu['dinner']);
  }

  void _clearFields() {
    _breakfastController.clear();
    _lunchController.clear();
    _snacksController.clear();
    _dinnerController.clear();
  }

  Future<void> _loadMenu() async {
    if (_editingTemplate) {
      await _loadTemplateDay();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await ApiService.getMenuByDate(
      token: widget.token,
      date: _formattedDate,
    );

    if (!mounted) {
      return;
    }

    if (result['success'] == true) {
      final Map<String, dynamic> menu =
          Map<String, dynamic>.from(result['menu']);

      _fillFields(menu);

      setState(() {
        _source = result['source']?.toString() ?? 'DATE';

        // A template menu is NOT a menu for this date -- the date still
        // has nothing of its own, so saving creates rather than updates.
        _menuExists = _source == 'DATE';
        _isLoading = false;
      });
    } else {
      _clearFields();

      setState(() {
        _source = 'NONE';
        _menuExists = false;
        _isLoading = false;
      });
    }
  }

  /// Load the usual menu for the selected weekday.
  Future<void> _loadTemplateDay() async {
    setState(() {
      _isLoading = true;
    });

    final result = await ApiService.getMenuTemplate(
      token: widget.token,
    );

    if (!mounted) {
      return;
    }

    if (result['success'] == true) {
      final List<dynamic> week = result['week'] ?? [];

      final match = week.cast<Map<String, dynamic>>().firstWhere(
            (day) => day['weekday'] == _weekday,
            orElse: () => <String, dynamic>{},
          );

      if (match.isEmpty) {
        _clearFields();
      } else {
        _fillFields(match);
      }

      setState(() {
        _menuExists = match['isSet'] == true;
        _isLoading = false;
      });
    } else {
      _clearFields();

      setState(() {
        _menuExists = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _setMode(bool template) async {
    setState(() {
      _editingTemplate = template;
    });

    await _loadMenu();
  }

  /// Drop this date's own menu so the weekday template applies again.
  Future<void> _useUsualMenu() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Use the usual menu?'),
        content: Text(
          'This removes the menu saved for $_friendlyDate. '
          'The date will follow the usual $_weekdayName menu instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result = await ApiService.deleteMenuByDate(
      token: widget.token,
      date: _formattedDate,
    );

    if (!mounted) return;

    _showMessage(
      result['message']?.toString() ?? 'Removed.',
    );

    await _loadMenu();
  }

  Future<void> _saveMenu() async {
    final breakfast =
        _textToList(_breakfastController.text);

    final lunch =
        _textToList(_lunchController.text);

    final snacks =
        _textToList(_snacksController.text);

    final dinner =
        _textToList(_dinnerController.text);

    if (breakfast.isEmpty &&
        lunch.isEmpty &&
        snacks.isEmpty &&
        dinner.isEmpty) {
      _showMessage(
        'Please enter at least one meal item.',
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    final result = _editingTemplate
        ? await ApiService.saveMenuTemplateDay(
            token: widget.token,
            weekday: _weekday,
            breakfast: breakfast,
            lunch: lunch,
            snacks: snacks,
            dinner: dinner,
          )
        : await ApiService.saveMenu(
            token: widget.token,
            date: _formattedDate,
            breakfast: breakfast,
            lunch: lunch,
            snacks: snacks,
            dinner: dinner,
          );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    if (result['success'] == true) {
      setState(() {
        _menuExists = true;
        if (!_editingTemplate) _source = 'DATE';
      });

      _showMessage(
        result['message']?.toString() ??
            (_editingTemplate
                ? 'Usual $_weekdayName menu saved.'
                : 'Mess menu saved successfully.'),
      );
    } else {
      _showMessage(
        result['message'] ?? 'Unable to save menu.',
      );
    }
  }

  String get _statusText {
    if (_editingTemplate) {
      return _menuExists
          ? 'This is the usual $_weekdayName menu. Saving updates every '
              '$_weekdayName that has no menu of its own.'
          : 'No usual $_weekdayName menu yet. Set one and it repeats every '
              'week automatically.';
    }

    switch (_source) {
      case 'DATE':
        return 'This date has its own menu. Saving will update it.';
      case 'TEMPLATE':
        return 'Showing the usual $_weekdayName menu. Saving here makes it '
            'a one-off change for $_friendlyDate only.';
      default:
        return 'Nothing set for this date, and no usual $_weekdayName menu '
            'yet. Create one below.';
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    _breakfastController.dispose();
    _lunchController.dispose();
    _snacksController.dispose();
    _dinnerController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Mess Menu',
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Select Date',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    InkWell(
                      onTap: _selectDate,
                      borderRadius:
                          BorderRadius.circular(12),
                      child: Container(
                        padding:
                            const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color:
                                Colors.grey.shade400,
                          ),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                _friendlyDate,
                                style: const TextStyle(
                                  fontSize: 16,
                                ),
                              ),
                            ),

                            const Icon(
                              Icons.arrow_drop_down,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Which menu is being edited. Explicit, because the
                    // two look identical once you are typing into them.
                    SegmentedButton<bool>(
                      segments: [
                        const ButtonSegment(
                          value: false,
                          label: Text('This date'),
                          icon: Icon(Icons.event, size: 17),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Every $_weekdayName'),
                          icon: const Icon(Icons.repeat, size: 17),
                        ),
                      ],
                      selected: {_editingTemplate},
                      onSelectionChanged: _isSaving
                          ? null
                          : (selection) => _setMode(selection.first),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _statusText,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                    ),

                    if (!_editingTemplate && _source == 'DATE') ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _isSaving ? null : _useUsualMenu,
                          icon: const Icon(Icons.undo, size: 17),
                          label: Text('Use the usual $_weekdayName menu'),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    _mealField(
                      controller:
                          _breakfastController,
                      label: 'Breakfast',
                      icon:
                          Icons.free_breakfast_outlined,
                      hint:
                          'Example: Idli, Sambar, Chutney',
                    ),

                    const SizedBox(height: 18),

                    _mealField(
                      controller: _lunchController,
                      label: 'Lunch',
                      icon: Icons.lunch_dining_outlined,
                      hint:
                          'Example: Rice, Dal, Curry, Curd',
                    ),

                    const SizedBox(height: 18),

                    _mealField(
                      controller: _snacksController,
                      label: 'Snacks',
                      icon: Icons.local_cafe_outlined,
                      hint:
                          'Example: Samosa, Tea',
                    ),

                    const SizedBox(height: 18),

                    _mealField(
                      controller: _dinnerController,
                      label: 'Dinner',
                      icon: Icons.dinner_dining_outlined,
                      hint:
                          'Example: Chapati, Rice, Curry',
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed:
                            _isSaving ? null : _saveMenu,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          _isSaving
                              ? 'Saving...'
                              : _editingTemplate
                                  ? 'Save usual $_weekdayName menu'
                                  : _menuExists
                                      ? 'Update Menu'
                                      : 'Save Menu',
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Enter multiple food items separated by commas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _mealField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      minLines: 2,
      maxLines: 3,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        prefixIcon: Padding(
          padding:
              const EdgeInsets.only(bottom: 35),
          child: Icon(icon),
        ),
        border: const OutlineInputBorder(),
      ),
    );
  }
}