import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance_tracker/extensions/capitalize_string.dart';
import 'package:csv/csv.dart';

import 'convert_date_format.dart';

/// Used to get the list of participants who joined the meeting late.
/// Input CSV should be the one exported from Zoom with the following columns:
/// * Name (Original Name)
/// * Join Time
/// * In Waiting Room
///
/// [fileData] is the Uint8List containing the CSV data.
///
/// [filterDateTime] is the DateTime object used to filter the participants.
///
/// Returns a list of late participant's names.
List<String> getLateParticipants({
  required Uint8List fileData,
  required DateTime filterDateTime,
}) {
  // Decode the CSV data from the Uint8List
  final decodedCsv = utf8.decode(fileData);
  // Use the CsvToListConverter from the csv package to parse the CSV data
  const csvConverter = CsvToListConverter(shouldParseNumbers: false);
  final parsedCsv = csvConverter.convert(decodedCsv);

  final headerRow = List<String>.from(parsedCsv[0], growable: false);

  final nameColumnRegex = RegExp(
    r'Name \(Original Name\)',
    caseSensitive: false,
  );
  final nameColumnIndex = headerRow.indexWhere(nameColumnRegex.hasMatch);

  final joinTimeRegex = RegExp('Join Time', caseSensitive: false);
  final joinTimeColumnIndex = headerRow.indexWhere(joinTimeRegex.hasMatch);

  final waitRoomColumnRegex = RegExp('In Waiting Room', caseSensitive: false);
  final waitRoomColumnIndex = headerRow.indexWhere(
    waitRoomColumnRegex.hasMatch,
  );

  if (nameColumnIndex == -1 ||
      joinTimeColumnIndex == -1 ||
      waitRoomColumnIndex == -1) {
    throw Exception(
      'Invalid CSV file. Please make sure that the CSV file contains the following columns: '
      '"Name (Original Name)", "Join Time", "In Waiting Room"',
    );
  }

  parsedCsv.removeAt(0);

  final waitingRoomData = parsedCsv
      .where((row) => row[waitRoomColumnIndex] == 'Yes')
      .toList(growable: false);

  try {
    final onTimeParticipants = <String>{};
    final lateParticipants = <String>{};

    for (final row in waitingRoomData) {
      final name = row[nameColumnIndex].toString().toLowerCase().trim();

      // Already confirmed on time; skip date parsing for reconnect rows
      if (onTimeParticipants.contains(name)) continue;

      final formattedDateTime = convertDateFormat(row[joinTimeColumnIndex]);
      final joinTime = DateTime.parse(formattedDateTime);

      if (joinTime.isAfter(filterDateTime)) {
        lateParticipants.add(name);
      } else {
        onTimeParticipants.add(name);
        lateParticipants.remove(name);
      }
    }

    final result = lateParticipants.toList(growable: false)..sort();
    for (var i = 0; i < result.length; i++) {
      result[i] = result[i].capitalizeEveryWord();
    }

    return result;
  } on Exception {
    throw Exception(
      'Invalid Join Time format. Please make sure that the Join Time column contains '
      'the date and time in the following format: "MM/dd/yyyy, hh:mm:ss AM/PM"',
    );
  }
}
