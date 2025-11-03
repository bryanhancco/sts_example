import 'package:flutter/material.dart';
import 'viewmodel.dart';

class SttPage extends StatefulWidget {
	@override
	_SttPageState createState() => _SttPageState();
}

class _SttPageState extends State<SttPage> {
	final SttViewModel vm = SttViewModel();

	@override
	void initState() {
		super.initState();
		vm.addListener(_onVmChanged);
		vm.init();
	}

	void _onVmChanged() => setState(() {});

	@override
	void dispose() {
		vm.removeListener(_onVmChanged);
		vm.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(title: Text('Audio a texto')),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.all(16.0),
						child: Text('Recognized words:', style: TextStyle(fontSize: 20)),
					),
					Expanded(
						child: Padding(
							padding: const EdgeInsets.symmetric(horizontal: 16.0),
							child: SingleChildScrollView(child: Text(vm.isListening ? vm.lastWords : (vm.enabled ? 'Tap the microphone to start listening...' : 'Speech not available'))),
						),
					),
					Padding(
						padding: const EdgeInsets.all(8.0),
						child: Text(vm.status, style: TextStyle(color: Colors.grey[700])),
					),
				],
			),
			floatingActionButton: FloatingActionButton(
				onPressed: vm.isNotListening ? vm.start : vm.stop,
				tooltip: 'Listen',
				child: Icon(vm.isNotListening ? Icons.mic_off : Icons.mic),
			),
		);
	}
}
