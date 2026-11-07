import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {

  final int selectedTheme;
  final List<String> themeNames;
  final List<List<Color>> themes;
  final Function(int) onThemeChanged;

  const SettingsPage({
    super.key,
    required this.selectedTheme,
    required this.themeNames,
    required this.themes,
    required this.onThemeChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  late int selectedTheme;

  @override
  void initState() {
    super.initState();
    selectedTheme = widget.selectedTheme;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF6A11CB),
        foregroundColor: Colors.white,
      ),

      body: Container(
        width: double.infinity,
        height: double.infinity,

        color: const Color(0xFF222222),

        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Choose your background',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // Theme choices
            for (int i = 0; i < widget.themes.length; i++)

              ListTile(
                leading: Container(
                  width: 45,
                  height: 45,

                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.themes[i],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                title: Text(
                  widget.themeNames[i],
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),

                trailing: Radio<int>(
                  value: i,
                  groupValue: selectedTheme,
                  activeColor: Colors.purpleAccent,

                  onChanged: (value) {
                    if (value != null) {

                      setState(() {
                        selectedTheme = value;
                      });

                      widget.onThemeChanged(value);
                    }
                  },
                ),

                onTap: () {
                  setState(() {
                    selectedTheme = i;
                  });

                  widget.onThemeChanged(i);
                },
              ),

          ],
        ),
      ),
    );
  }
}
