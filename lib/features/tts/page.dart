import 'package:flutter/material.dart';
import 'viewmodel.dart';

class TtsPage extends StatefulWidget {
  @override
  _TtsPageState createState() => _TtsPageState();
}

class _TtsPageState extends State<TtsPage> {
  final TtsViewModel vm = TtsViewModel();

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
      appBar: AppBar(title: Text('Texto a audio')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _inputSection(),
            _btnSection(),
            _engineSection(),
            _futureBuilder(),
            _buildSliders(),
            if (vm.isAndroid) _getMaxSpeechInputLengthSection(),
          ],
        ),
      ),
    );
  }

  Widget _inputSection() => Container(
        alignment: Alignment.topCenter,
        padding: EdgeInsets.only(top: 25.0, left: 25.0, right: 25.0),
        child: TextField(
          maxLines: 11,
          minLines: 6,
          onChanged: (String value) {
            vm.updateText(value);
          },
        ),
      );

  Widget _btnSection() {
    return Container(
      padding: EdgeInsets.only(top: 50.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButtonColumn(Colors.green, Colors.greenAccent, Icons.play_arrow, 'PLAY', vm.speak),
          _buildButtonColumn(Colors.red, Colors.redAccent, Icons.stop, 'STOP', vm.stop),
          _buildButtonColumn(Colors.blue, Colors.blueAccent, Icons.pause, 'PAUSE', vm.pause),
        ],
      ),
    );
  }

  Widget _engineSection() {
    if (vm.isAndroid) {
      return FutureBuilder<dynamic>(
          future: vm.getEngines(),
          builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
            if (snapshot.hasData) {
              return _enginesDropDownSection(snapshot.data as List<dynamic>);
            } else if (snapshot.hasError) {
              return Text('Error loading engines...');
            } else {
              return Text('Loading engines...');
            }
          });
    } else {
      return Container(width: 0, height: 0);
    }
  }

  Widget _futureBuilder() => FutureBuilder<dynamic>(
      future: vm.getLanguages(),
      builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
        if (snapshot.hasData) {
          return _languageDropDownSection(snapshot.data as List<dynamic>);
        } else if (snapshot.hasError) {
          return Text('Error loading languages...');
        } else
          return Text('Loading Languages...');
      });

  Widget _enginesDropDownSection(List<dynamic> engines) => Container(
        padding: EdgeInsets.only(top: 50.0),
        child: DropdownButton(
          value: vm.engine,
          items: getEnginesDropDownMenuItems(engines),
          onChanged: (v) => vm.setEngine(v as String),
        ),
      );

  Widget _languageDropDownSection(List<dynamic> languages) => Container(
        padding: EdgeInsets.only(top: 10.0),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          DropdownButton(
            value: vm.language,
            items: getLanguageDropDownMenuItems(languages),
            onChanged: (v) => vm.setLanguage(v as String),
          ),
          Visibility(
            visible: vm.isAndroid,
            child: Text("Is installed: ${vm.isCurrentLanguageInstalled}"),
          ),
        ]),
      );

  List<DropdownMenuItem<String>> getEnginesDropDownMenuItems(List<dynamic> engines) {
    var items = <DropdownMenuItem<String>>[];
    for (dynamic type in engines) {
      items.add(DropdownMenuItem(value: type as String?, child: Text((type as String))));
    }
    return items;
  }

  List<DropdownMenuItem<String>> getLanguageDropDownMenuItems(List<dynamic> languages) {
    var items = <DropdownMenuItem<String>>[];
    for (dynamic type in languages) {
      items.add(DropdownMenuItem(value: type as String?, child: Text((type as String))));
    }
    return items;
  }

  Column _buildButtonColumn(Color color, Color splashColor, IconData icon, String label, Function func) {
    return Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
      IconButton(icon: Icon(icon), color: color, splashColor: splashColor, onPressed: () => func()),
      Container(margin: const EdgeInsets.only(top: 8.0), child: Text(label, style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w400, color: color)))
    ]);
  }

  Widget _getMaxSpeechInputLengthSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ElevatedButton(
          child: Text('Get max speech input length'),
          onPressed: () async {
            await vm.getMaxSpeechInputLength();
          },
        ),
        Text("${vm.inputLength ?? ''} characters"),
      ],
    );
  }

  Widget _buildSliders() {
    return Column(children: [_volume(), _pitch(), _rate()]);
  }

  Widget _volume() {
    return Slider(value: vm.volume, onChanged: (newVolume) => vm.setVolume(newVolume), min: 0.0, max: 1.0, divisions: 10, label: "Volume: ${vm.volume.toStringAsFixed(1)}");
  }

  Widget _pitch() {
    return Slider(value: vm.pitch, onChanged: (newPitch) => vm.setPitch(newPitch), min: 0.5, max: 2.0, divisions: 15, label: "Pitch: ${vm.pitch.toStringAsFixed(1)}", activeColor: Colors.red);
  }

  Widget _rate() {
    return Slider(value: vm.rate, onChanged: (newRate) => vm.setRate(newRate), min: 0.0, max: 1.0, divisions: 10, label: "Rate: ${vm.rate.toStringAsFixed(1)}", activeColor: Colors.green);
  }

}
