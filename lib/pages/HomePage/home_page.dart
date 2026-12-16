import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_ui/material_ui.dart';

import 'functions/get_late_participants.dart';
import 'widgets/file_name_preview.dart';
import 'widgets/late_participants_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _fileData;
  String? _fileName;
  var _isFileHovered = false;

  DateTime _filterDateTime = DateTime.now().copyWith(
    hour: 5,
    minute: 1,
    second: 0,
    microsecond: 0,
    millisecond: 0,
  );
  final _timeController = TextEditingController(text: '5:01 AM');
  final _dateController = TextEditingController(
    text: DateTime.now().toString().split(' ').first,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracker for Zoom'),
        centerTitle: true,
      ),
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const Row(),
            const SizedBox(height: 35),
            DropTarget(
              onDragDone: _onDragDone,
              onDragEntered: (_) => setState(() => _isFileHovered = true),
              onDragExited: (_) => setState(() => _isFileHovered = false),
              child: GestureDetector(
                onTap: _selectFile,
                child: Container(
                  foregroundDecoration: BoxDecoration(
                    color: _isFileHovered
                        ? Theme.of(context).colorScheme.primary
                              .withValues(alpha: 0.420)
                        : null,
                    borderRadius: const .all(.circular(12)),
                  ),
                  child: FileNamePreview(filePath: _fileName),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: .center,
              mainAxisSize: .min,
              children: [
                ElevatedButton(
                  onPressed: _selectFile,
                  child: const Text('Select File'),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _fileName == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const .only(left: 10.0),
                          child: FilledButton(
                            onPressed: _getLateParticipants,
                            child: const Text('Filter'),
                          ),
                        ),
                ),
              ],
            ),
            Padding(
              padding: const .symmetric(vertical: 60.0, horizontal: 30.0),
              child: Wrap(
                alignment: .center,
                crossAxisAlignment: .center,
                spacing: 50,
                runSpacing: 50,
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _dateController,
                      decoration: const InputDecoration(
                        icon: Icon(Icons.date_range),
                        labelText: 'Enter Date',
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                      onTap: _onEnterDatePressed,
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: TextField(
                      controller: _timeController,
                      decoration: const InputDecoration(
                        icon: Icon(Icons.timer),
                        labelText: 'Enter Time',
                        border: OutlineInputBorder(),
                      ),
                      readOnly: true,
                      onTap: _onEnterTimePressed,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onDragDone(DropDoneDetails data) async {
    try {
      context.loaderOverlay.show();
      await Future.pause(const Duration(milliseconds: 350));

      for (final file in data.files) {
        if (file.mimeType != null && file.mimeType != 'text/csv') continue;
        if (file.name.split('.').length == 1) continue;
        if (file.name.split('.').last.toLowerCase() != 'csv') continue;

        _fileData = await file.readAsBytes();
        _fileName = file.name;
        setState(() {});
        break;
      }
    } on Exception {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Invalid input. Please select a valid CSV file.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      await Future.pause(const Duration(milliseconds: 350));
      if (mounted) context.loaderOverlay.hide();
    }
  }

  void _onEnterDatePressed() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _filterDateTime,
      firstDate: DateTime(0000),
      lastDate: DateTime(9999),
    );

    if (pickedDate == null) return;

    _filterDateTime = _filterDateTime.copyWith(
      year: pickedDate.year,
      month: pickedDate.month,
      day: pickedDate.day,
    );
    _dateController.text = pickedDate.toString().split(' ').first;
  }

  void _onEnterTimePressed() async {
    TimeOfDay? pickedTime = await showTimePicker(
      initialTime: TimeOfDay(
        hour: _filterDateTime.hour,
        minute: _filterDateTime.minute,
      ),
      context: context,
    );

    if (pickedTime == null) return;
    if (!mounted) return;

    _filterDateTime = _filterDateTime.copyWith(
      hour: pickedTime.hour,
      minute: pickedTime.minute,
    );
    _timeController.text = pickedTime.format(context);
  }

  Future<void> _selectFile() async {
    try {
      context.loaderOverlay.show();
      await Future.pause(const Duration(milliseconds: 350));

      final result = await FilePicker.pickFile(
        type: .custom,
        allowedExtensions: const ['csv'],
        windowsOptions: const WindowsOptions(lockParentWindow: true),
        linuxOptions: const LinuxOptions(lockParentWindow: true),
      );

      if (result == null || result.extension != 'csv') return;

      _fileName = result.name;
      _fileData = await result.readAsBytes();
      setState(() {});
    } on PlatformException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? 'An error occurred. Please try again.',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      await Future.pause(const Duration(milliseconds: 350));
      if (mounted) context.loaderOverlay.hide();
    }
  }

  Future<void> _getLateParticipants() async {
    try {
      final lateParticipants = getLateParticipants(
        fileData: _fileData!,
        filterDateTime: _filterDateTime,
      );

      // Show a dialog with the late participants
      // Keep the dialog open until the user closes it
      // The dialog should have a button to copy the list of late participants
      await showAdaptiveDialog<void>(
        context: context,
        builder: (context) {
          return LateParticipantsDialog(lateParticipants: lateParticipants);
        },
        barrierDismissible: false,
      );
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().split('Exception: ')[1],
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timeController.dispose();
    _dateController.dispose();
    super.dispose();
  }
}
