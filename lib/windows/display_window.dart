import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const minDisplayLabelFontSize = 12.0;
const maxDisplayLabelFontSize = 72.0;
const displayLabelFontSizeStep = 2.0;
const minDisplayNumberFontSize = 60.0;
const maxDisplayNumberFontSize = 300.0;
const displayNumberFontSizeStep = 10.0;

class TicketDisplayApp extends StatelessWidget {
  const TicketDisplayApp({
    super.key,
    required this.ticketNumber,
    required this.labelFontSize,
    required this.numberFontSize,
  });

  final ValueListenable<int> ticketNumber;
  final ValueListenable<double> labelFontSize;
  final ValueListenable<double> numberFontSize;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ticket active',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B87)),
        useMaterial3: true,
      ),
      home: TicketDisplayWindow(
        ticketNumber: ticketNumber,
        labelFontSize: labelFontSize,
        numberFontSize: numberFontSize,
      ),
    );
  }
}

class TicketDisplayWindow extends StatelessWidget {
  const TicketDisplayWindow({
    super.key,
    required this.ticketNumber,
    required this.labelFontSize,
    required this.numberFontSize,
  });

  final ValueListenable<int> ticketNumber;
  final ValueListenable<double> labelFontSize;
  final ValueListenable<double> numberFontSize;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Center(
        child: ValueListenableBuilder<double>(
          valueListenable: labelFontSize,
          builder: (context, labelSize, child) =>
              ValueListenableBuilder<double>(
                valueListenable: numberFontSize,
                builder: (context, numberSize, child) =>
                    ValueListenableBuilder<int>(
                      valueListenable: ticketNumber,
                      builder: (context, number, child) => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Ticket active',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF0D608C),
                                  fontSize: labelSize,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 4,
                                ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '$number',
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(
                                  color: const Color(0xFF0D608C),
                                  fontSize: numberSize,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
              ),
        ),
      ),
    );
  }
}
