import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'display_window.dart';

class TicketSettingsApp extends StatelessWidget {
  const TicketSettingsApp({
    super.key,
    required this.onTicketNumberChanged,
    required this.onDisplaySizesChanged,
  });

  final Future<void> Function(int ticketNumber) onTicketNumberChanged;
  final Future<void> Function(double labelSize, double numberSize)
  onDisplaySizesChanged;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Queue Settings',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B87)),
        useMaterial3: true,
      ),
      home: TicketSettingsWindow(
        onTicketNumberChanged: onTicketNumberChanged,
        onDisplaySizesChanged: onDisplaySizesChanged,
      ),
    );
  }
}

class TicketSettingsWindow extends StatefulWidget {
  const TicketSettingsWindow({
    super.key,
    required this.onTicketNumberChanged,
    required this.onDisplaySizesChanged,
  });

  final Future<void> Function(int ticketNumber) onTicketNumberChanged;
  final Future<void> Function(double labelSize, double numberSize)
  onDisplaySizesChanged;

  @override
  State<TicketSettingsWindow> createState() => _TicketSettingsWindowState();
}

class _TicketSettingsWindowState extends State<TicketSettingsWindow> {
  final _ticketNumberController = TextEditingController(text: '1');
  int _ticketNumber = 1;
  double _labelFontSize = 28;
  double _numberFontSize = 180;
  bool _isSending = false;

  @override
  void dispose() {
    _ticketNumberController.dispose();
    super.dispose();
  }

  Future<void> _setTicketNumber(int value) async {
    setState(() {
      _ticketNumber = value;
      _ticketNumberController.text = value.toString();
    });
    await _sendTicketNumber(value);
  }

  Future<void> _sendTicketNumber(int value) async {
    setState(() => _isSending = true);
    try {
      await widget.onTicketNumberChanged(value);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update the display: ${error.message}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _onManualEntry(String value) {
    final ticketNumber = int.tryParse(value);
    if (ticketNumber == null || ticketNumber == _ticketNumber) return;
    setState(() => _ticketNumber = ticketNumber);
    _sendTicketNumber(ticketNumber);
  }

  Future<void> _changeDisplaySizes({
    double? labelSize,
    double? numberSize,
  }) async {
    setState(() {
      _labelFontSize = labelSize ?? _labelFontSize;
      _numberFontSize = numberSize ?? _numberFontSize;
    });
    try {
      await widget.onDisplaySizesChanged(_labelFontSize, _numberFontSize);
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update the display: ${error.message}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parametres tickets')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Editeur affichage',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'taper un nombre ou utiliser le + , - ',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Decrease ticket number',
                      onPressed: _ticketNumber > 0 && !_isSending
                          ? () => _setTicketNumber(_ticketNumber - 1)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 20),
                    SizedBox(
                      width: 180,
                      child: TextField(
                        controller: _ticketNumberController,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Nombre a aficher',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: _onManualEntry,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton.filled(
                      tooltip: 'Increase ticket number',
                      onPressed: _isSending
                          ? null
                          : () => _setTicketNumber(_ticketNumber + 1),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _isSending
                      ? 'Updating display…'
                      : 'Nombre affichée: $_ticketNumber',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 28),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  'Taille du texte affiché',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                _DisplaySizeControl(
                  label: 'Texte',
                  size: _labelFontSize,
                  onDecrease: _labelFontSize > minDisplayLabelFontSize
                      ? () => _changeDisplaySizes(
                          labelSize: (_labelFontSize - displayLabelFontSizeStep)
                              .clamp(
                                minDisplayLabelFontSize,
                                maxDisplayLabelFontSize,
                              ),
                        )
                      : null,
                  onIncrease: _labelFontSize < maxDisplayLabelFontSize
                      ? () => _changeDisplaySizes(
                          labelSize: (_labelFontSize + displayLabelFontSizeStep)
                              .clamp(
                                minDisplayLabelFontSize,
                                maxDisplayLabelFontSize,
                              ),
                        )
                      : null,
                ),
                _DisplaySizeControl(
                  label: 'Nombre',
                  size: _numberFontSize,
                  onDecrease: _numberFontSize > minDisplayNumberFontSize
                      ? () => _changeDisplaySizes(
                          numberSize:
                              (_numberFontSize - displayNumberFontSizeStep)
                                  .clamp(
                                    minDisplayNumberFontSize,
                                    maxDisplayNumberFontSize,
                                  ),
                        )
                      : null,
                  onIncrease: _numberFontSize < maxDisplayNumberFontSize
                      ? () => _changeDisplaySizes(
                          numberSize:
                              (_numberFontSize + displayNumberFontSizeStep)
                                  .clamp(
                                    minDisplayNumberFontSize,
                                    maxDisplayNumberFontSize,
                                  ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DisplaySizeControl extends StatelessWidget {
  const _DisplaySizeControl({
    required this.label,
    required this.size,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final double size;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton.filledTonal(
          tooltip: 'Decrease $label size',
          onPressed: onDecrease,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 72,
          child: Text('${size.round()} px', textAlign: TextAlign.center),
        ),
        IconButton.filledTonal(
          tooltip: 'Increase $label size',
          onPressed: onIncrease,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
