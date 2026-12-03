import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'windows/display_window.dart';
import 'windows/settings_window.dart';

const _defaultTicketNumber = 1;
const _displayWindowType = 'ticket-display';
const _defaultLabelFontSize = 28.0;
const _defaultNumberFontSize = 180.0;
const debugShowCheckedModeBanner = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final window = await WindowController.fromCurrentEngine();

  if (window.arguments.isNotEmpty) {
    final arguments = jsonDecode(window.arguments);
    if (arguments is! Map<String, dynamic> ||
        arguments['type'] != _displayWindowType ||
        arguments['ticketNumber'] is! int) {
      throw const FormatException('Invalid display window arguments.');
    }

    final ticketNumber = ValueNotifier<int>(arguments['ticketNumber'] as int);
    final labelFontSize = ValueNotifier<double>(_defaultLabelFontSize);
    final numberFontSize = ValueNotifier<double>(_defaultNumberFontSize);
    await window.setWindowMethodHandler((call) async {
      switch (call.method) {
        case 'setTicketNumber':
          final value = call.arguments;
          if (value is! int || value < 0) {
            throw ArgumentError.value(
              value,
              'ticketNumber',
              'Must be a non-negative integer.',
            );
          }
          ticketNumber.value = value;
        case 'setDisplaySizes':
          final values = call.arguments;
          if (values is! Map ||
              values['labelSize'] is! num ||
              values['numberSize'] is! num) {
            throw ArgumentError.value(
              values,
              'displaySizes',
              'Must include numeric labelSize and numberSize values.',
            );
          }
          final labelSize = (values['labelSize'] as num).toDouble();
          final numberSize = (values['numberSize'] as num).toDouble();
          if (!labelSize.isFinite ||
              labelSize < minDisplayLabelFontSize ||
              labelSize > maxDisplayLabelFontSize ||
              !numberSize.isFinite ||
              numberSize < minDisplayNumberFontSize ||
              numberSize > maxDisplayNumberFontSize) {
            throw ArgumentError.value(
              values,
              'displaySizes',
              'Font sizes are outside the allowed range.',
            );
          }
          labelFontSize.value = labelSize;
          numberFontSize.value = numberSize;
        default:
          throw MissingPluginException(
            'Unknown display window method: ${call.method}',
          );
      }
    });

    runApp(
      TicketDisplayApp(
        ticketNumber: ticketNumber,
        labelFontSize: labelFontSize,
        numberFontSize: numberFontSize,
      ),
    );
    return;
  }

  final displayWindow = await WindowController.create(
    WindowConfiguration(
      hiddenAtLaunch: false,
      arguments: jsonEncode({
        'type': _displayWindowType,
        'ticketNumber': _defaultTicketNumber,
      }),
    ),
  );
  await displayWindow.show();

  runApp(
    TicketSettingsApp(
      onTicketNumberChanged: (ticketNumber) =>
          displayWindow.invokeMethod<void>('setTicketNumber', ticketNumber),
      onDisplaySizesChanged: (labelSize, numberSize) =>
          displayWindow.invokeMethod<void>('setDisplaySizes', {
            'labelSize': labelSize,
            'numberSize': numberSize,
          }),
    ),
  );
}
