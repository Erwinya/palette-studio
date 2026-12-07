import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:palette_studio/contrast.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  final _random = math.Random();
  final List<Color> _palette = [
    const Color(0xFF1F4E79),
    const Color(0xFF245B4A),
    const Color(0xFFB08968),
    const Color(0xFFF4F1EA),
    const Color(0xFF1B1B1B),
  ];
  int _selected = 0;

  Color get _fg => _palette[_selected];
  Color get _bg => _palette[(_selected + 1) % _palette.length];

  Future<void> _export() async {
    final text = _palette.map(hexOf).join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Palette copied as HEX list.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ratio = contrastRatio(_fg, _bg);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Palette Studio'),
        actions: [
          TextButton(
            onPressed: _export,
            child: const Text('Export HEX'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _palette.length; i++)
                Semantics(
                  button: true,
                  selected: i == _selected,
                  label: 'Palette color ${i + 1} ${hexOf(_palette[i])}',
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = i),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _palette[i],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: i == _selected
                              ? Theme.of(context).colorScheme.primary
                              : Colors.black12,
                          width: i == _selected ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Selected: ${hexOf(_fg)}'),
          Semantics(
            label: 'Hue slider',
            child: Slider(
              value: HSVColor.fromColor(_fg).hue.clamp(0, 360),
              max: 360,
              label: 'Hue',
              onChanged: (v) {
                setState(() {
                  final hue = v % 360;
                  _palette[_selected] =
                      HSVColor.fromColor(_fg).withHue(hue).toColor();
                });
              },
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: _bg,
                    child: Text(
                      'Contrast sample',
                      style: TextStyle(
                        color: _fg,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contrast ratio: ${formatContrastRatio(ratio)}'),
                        Text(
                          meetsAaBody(_fg, _bg)
                              ? 'AA body text: PASS'
                              : 'AA body text: FAIL',
                        ),
                        Text(
                          meetsAaLarge(_fg, _bg)
                              ? 'AA large text: PASS'
                              : 'AA large text: FAIL',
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
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add random color',
        onPressed: () {
          setState(() {
            final rgb = _random.nextInt(0x1000000);
            _palette.add(Color(0xFF000000 | rgb));
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
