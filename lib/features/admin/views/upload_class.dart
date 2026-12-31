import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zsquadfitness/features/admin/helpers/upload_class_helper.dart';
import 'package:zsquadfitness/features/admin/services/upload_class_service.dart';
import 'package:zsquadfitness/shared/ui/components/custom_dropdownfield.dart';
import 'package:zsquadfitness/shared/ui/components/primary_button.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/shared/ui/components/snackbar_utils.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class UploadClass extends StatefulWidget {
  final String? classId;
  final Map<String, dynamic>? initialData;

  const UploadClass({super.key, this.classId, this.initialData});

  @override
  State<UploadClass> createState() => _UploadClassState();
}

class _UploadClassState extends State<UploadClass> {
  final _formKey = GlobalKey<FormState>();
  final _uploadClassService = UploadClassService();

  // repeat upload state when creating a new class series
  bool _repeatUpload = false;
  String _repeatWeeks = AppStrings.weeksAhead4;
  final List<String> _repeatWeekOptions = [
    AppStrings.weeksAhead4,
    AppStrings.weeksAhead6,
    AppStrings.weeksAhead8,
  ];

  late TextEditingController _titleController;
  late TextEditingController _dateController;
  late TextEditingController _timeController;
  late TextEditingController _spotsTotalController;
  late TextEditingController _locationNameController;
  late TextEditingController _locationAddressController;
  late TextEditingController _descriptionController;
  late TextEditingController _roomController;
  late TextEditingController _eventPriceController;
  late bool _isEvent;

  // Date from the picker (or the saved class), so it never has to be parsed back from text
  DateTime? _pickedDate;

  /// Placeholders for my most common fields when creating new class
  @override
  void initState() {
    super.initState();
    _pickedDate = (widget.initialData?['dateRaw'] as Timestamp?)?.toDate();
    _titleController = TextEditingController(
      text: widget.initialData?['title'] ?? AppStrings.zumba,
    );
    _dateController = TextEditingController(
      text: widget.initialData?['date'] ?? '',
    );
    _timeController = TextEditingController(
      text: widget.initialData?['time'] ?? '',
    );
    _spotsTotalController = TextEditingController(
      text: widget.initialData?['spotsTotal']?.toString() ?? AppStrings.amount,
    );
    _locationNameController = TextEditingController(
      text: widget.initialData?['locationName'] ?? AppStrings.stenbyLocation,
    );
    _locationAddressController = TextEditingController(
      text: widget.initialData?['locationAddress'] ?? AppStrings.stenbyAddress,
    );
    _descriptionController = TextEditingController(
      text: widget.initialData?['description'] ?? AppStrings.descZumba,
    );
    _roomController = TextEditingController(
      text: widget.initialData?['room'] ?? AppStrings.room,
    );
    final eventPrice = widget.initialData?['eventPrice'] as num?;
    _isEvent = eventPrice != null;
    _eventPriceController = TextEditingController(
      text: eventPrice?.toInt().toString() ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _spotsTotalController.dispose();
    _locationNameController.dispose();
    _locationAddressController.dispose();
    _descriptionController.dispose();
    _roomController.dispose();
    _eventPriceController.dispose();
    super.dispose();
  }

  // Builds firestore payload from form inputs.
  // spotsBooked and createdAt are only set on create, so an edit never
  // overwrites bookings made while the form was open.
  Map<String, dynamic> _buildClassData(DateTime parsedDate) {
    final isNew = widget.classId == null;
    return {
      'title': _titleController.text.trim(),
      'dateRaw': Timestamp.fromDate(parsedDate),
      'date': _dateController.text.trim(),
      'time': _timeController.text.trim(),
      'spotsTotal': int.tryParse(_spotsTotalController.text.trim()) ?? 25,
      'locationName': _locationNameController.text.trim(),
      'locationAddress': _locationAddressController.text.trim(),
      'description': _descriptionController.text.trim(),
      'room': _roomController.text.trim(),
      // Event classes have their own price instead of the shared prices
      if (_isEvent)
        'eventPrice': int.parse(_eventPriceController.text.trim())
      else if (!isNew)
        'eventPrice': FieldValue.delete(),
      if (isNew) 'spotsBooked': 0,
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Date is selected from a picker and formatted for Swedish display
  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('sv', 'SE'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(colorScheme: colorSchemeTimeDate),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _pickedDate = picked;
        _dateController.text = UploadClassHelper.formatSwedishDisplayDate(
          picked,
        );
      });
    }
  }

  // Time range picker: start time and end time 1 hour after
  Future<void> _selectTime() async {
    final TimeOfDay? from = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
      helpText: AppStrings.startTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(colorScheme: colorSchemeTimeDate),
            child: child!,
          ),
        );
      },
    );

    if (from == null) return;
    if (!mounted) return;

    final TimeOfDay? to = await showTimePicker(
      context: context,
      initialTime: from.replacing(hour: (from.hour + 1) % 24),
      helpText: AppStrings.endTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(colorScheme: colorSchemeTimeDate),
            child: child!,
          ),
        );
      },
    );

    if (to == null) return;
    if (!mounted) return;

    final fromStr =
        '${from.hour.toString().padLeft(2, '0')}.${from.minute.toString().padLeft(2, '0')}';
    final toStr =
        '${to.hour.toString().padLeft(2, '0')}.${to.minute.toString().padLeft(2, '0')}';
    setState(() {
      _timeController.text = '$fromStr - $toStr';
    });
  }

  // Validates inputs, parses time/date and then saves
  Future<void> _saveClass() async {
    if (!_formKey.currentState!.validate()) return;

    final pickedDate = _pickedDate;
    final parsedDate = pickedDate != null
        ? UploadClassHelper.combineDateAndTime(
            date: pickedDate,
            timeTextRaw: _timeController.text,
          )
        : UploadClassHelper.parseClassDateTime(
            dateTextRaw: _dateController.text,
            timeTextRaw: _timeController.text,
          );

    if (parsedDate == null) {
      showAppSnackBar(context, message: AppStrings.errorDate);
      return;
    }

    final data = _buildClassData(parsedDate);
    final repeatWeeks = UploadClassHelper.repeatWeeksToInt(_repeatWeeks);

    try {
      await _uploadClassService.saveClass(
        classId: widget.classId,
        classData: data,
        repeatUpload: _repeatUpload,
        repeatWeeks: repeatWeeks,
      );

      if (!mounted) return;
      Navigator.pop(context);
      showAppSnackBar(context, message: (AppStrings.saveClass));
    } catch (e) {
      showAppSnackBar(context, message: ('${AppStrings.errorSave} $e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          widget.classId == null
              ? AppStrings.createNewClass
              : AppStrings.editClass,
          style: AppTextStyles.cinzel24LG.copyWith(color: AppColors.turquise),
        ),
      ),
      body: SingleChildScrollView(
        padding: paddingAll15,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: AppStrings.nameClass,
                ),
                validator: (choice) => choice!.isEmpty ? AppStrings.req : null,
              ),
              gapH10,
              TextFormField(
                controller: _dateController,
                decoration: InputDecoration(
                  labelText: AppStrings.date,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDate,
                  ),
                ),
                readOnly: true,
                validator: (choice) =>
                    choice!.isEmpty ? AppStrings.pickDate : null,
              ),
              gapH10,
              TextFormField(
                controller: _timeController,
                decoration: InputDecoration(
                  labelText: AppStrings.time,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: _selectTime,
                  ),
                ),
                readOnly: true,
                validator: (choice) =>
                    choice!.isEmpty ? AppStrings.pickTime : null,
              ),
              gapH10,
              TextFormField(
                controller: _spotsTotalController,
                decoration: const InputDecoration(
                  labelText: AppStrings.spotsAmount,
                ),
                keyboardType: TextInputType.number,
                validator: (choice) => choice!.isEmpty ? AppStrings.req : null,
              ),
              TextFormField(
                controller: _roomController,
                decoration: const InputDecoration(labelText: AppStrings.roomNr),
              ),
              gapH10,
              TextFormField(
                controller: _locationNameController,
                decoration: const InputDecoration(
                  labelText: AppStrings.location,
                ),
                validator: (choice) => choice!.isEmpty ? AppStrings.req : null,
              ),

              gapH10,
              TextFormField(
                controller: _locationAddressController,
                decoration: const InputDecoration(
                  labelText: AppStrings.address,
                ),
                validator: (choice) => choice!.isEmpty ? AppStrings.req : null,
              ),
              gapH10,
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: AppStrings.desc,
                  hintMaxLines: 7,
                ),
                maxLines: 7,
              ),
              gapH10,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.eventClass, style: AppTextStyles.geist18W),
                  gapW35,
                  Switch(
                    value: _isEvent,
                    onChanged: (choice) => setState(() => _isEvent = choice),
                    activeThumbColor: AppColors.neonGreen,
                    inactiveThumbColor: AppColors.lightGrey,
                    inactiveTrackColor: AppColors.greenish,
                  ),
                ],
              ),
              if (_isEvent)
                TextFormField(
                  controller: _eventPriceController,
                  decoration: const InputDecoration(
                    labelText: AppStrings.eventPriceLabel,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (choice) => int.tryParse(choice ?? '') == null
                      ? AppStrings.req
                      : null,
                ),
              gapH10,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(AppStrings.repeatClass, style: AppTextStyles.geist18W),
                  gapW35,

                  //Switch to repeat uploads weeks ahead with dropdown values
                  Switch(
                    value: _repeatUpload,
                    onChanged: (choice) =>
                        setState(() => _repeatUpload = choice),
                    activeThumbColor: AppColors.neonGreen,
                    inactiveThumbColor: AppColors.lightGrey,
                    inactiveTrackColor: AppColors.greenish,
                  ),
                ],
              ),
              if (_repeatUpload) ...[
                gapH10,
                SizedBox(
                  width: 220,
                  child: CustomDropdownfield<String>(
                    value: _repeatWeeks,
                    fontSize: 18,
                    items: _repeatWeekOptions
                        .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                        .toList(),
                    onChanged: (choice) =>
                        setState(() => _repeatWeeks = choice!),
                  ),
                ),
              ],
              gapH15,
              PrimaryButton(
                text: widget.classId == null
                    ? AppStrings.uploadClass
                    : AppStrings.saveChanges,
                color: AppColors.neonGreen,
                onPressed: _saveClass,
              ),
              gapBottom,
            ],
          ),
        ),
      ),
    );
  }
}
