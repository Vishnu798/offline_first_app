import 'dart:io';

// 10.0.2.2 is the special alias for the host machine inside the Android emulator.
// For a physical Android device, replace with your computer's LAN IP (e.g. http://192.168.1.x:3000).
String get kApiBaseUrl =>
    Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000';

const String kNotesBox = 'notes_box';
