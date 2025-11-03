import 'package:flutter/material.dart';
import 'package:flutter_sts_3/features/stt/page.dart';
import 'package:flutter_sts_3/features/tts/page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Demo')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SttPage()),
                  );
                },
                child: SizedBox(
                  width: double.infinity,
                  child: Center(child: Text('Audio a texto')),
                ),
              ),
              SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  // Placeholder for future TTS implementation
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TtsPage()),
                  );
                },
                child: SizedBox(
                  width: double.infinity,
                  child: Center(child: Text('Texto a audio')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


