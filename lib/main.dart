import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _first;
  String? _op;
  bool _newEntry = true;

  static const _rows = [
    ['C', '⌫', '±', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  String _fmt(double v) {
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    return double.parse(v.toStringAsPrecision(10)).toString();
  }

  double? _calc(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? null : a / b;
    }
    return b;
  }

  void _showResult(double? result) {
    if (result == null) {
      _display = 'Error';
      _expression = '';
    } else {
      _display = _fmt(result);
    }
    _first = null;
    _op = null;
    _newEntry = true;
  }

  void _onPressed(String label) {
    setState(() {
      if ('0123456789'.contains(label)) {
        if (_newEntry) {
          _display = label;
          _newEntry = false;
        } else {
          _display = _display == '0' ? label : _display + label;
        }
      } else if (label == '.') {
        if (_newEntry) {
          _display = '0.';
          _newEntry = false;
        } else if (!_display.contains('.')) {
          _display += '.';
        }
      } else if (label == 'C') {
        _display = '0';
        _expression = '';
        _first = null;
        _op = null;
        _newEntry = true;
      } else if (label == '⌫') {
        if (!_newEntry && _display.length > 1) {
          _display = _display.substring(0, _display.length - 1);
        } else if (!_newEntry) {
          _display = '0';
          _newEntry = true;
        }
      } else if (label == '±') {
        if (_display != '0' && _display != 'Error') {
          _display = _display.startsWith('-')
              ? _display.substring(1)
              : '-$_display';
        }
      } else if (label == '=') {
        if (_first == null || _op == null) return;
        final second = double.parse(_display);
        _expression = '${_fmt(_first!)} $_op ${_fmt(second)} =';
        _showResult(_calc(_first!, second, _op!));
      } else {
        // + − × ÷
        if (_display == 'Error') return;
        if (_first != null && _op != null && !_newEntry) {
          final result = _calc(_first!, double.parse(_display), _op!);
          if (result == null) {
            _showResult(null);
            return;
          }
          _first = result;
          _display = _fmt(result);
        } else {
          _first = double.parse(_display);
        }
        _op = label;
        _expression = '${_fmt(_first!)} $label';
        _newEntry = true;
      }
    });
  }

  bool _isOperator(String l) => '+−×÷='.contains(l);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 24,
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    for (final row in _rows)
                      Expanded(
                        child: Row(
                          children: [
                            for (final label in row)
                              Expanded(
                                flex: (label == '0') ? 2 : 1,
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: _isOperator(label)
                                          ? scheme.primary
                                          : scheme.surfaceContainerHighest,
                                      foregroundColor: _isOperator(label)
                                          ? scheme.onPrimary
                                          : scheme.onSurface,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () => _onPressed(label),
                                    child: Text(
                                      label,
                                      style: const TextStyle(fontSize: 28),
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
}