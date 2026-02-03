import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ClipboardSync(),
    );
  }
}

class ClipboardSync extends StatefulWidget {
  const ClipboardSync({super.key});

  @override
  State<ClipboardSync> createState() => _ClipboardSyncState();
}

class _ClipboardSyncState extends State<ClipboardSync> {
  final TextEditingController sendController = TextEditingController();
  String receivedText = '';

  final doc = FirebaseFirestore.instance
      .collection('clipboard')
      .doc('latest');

  @override
  void initState() {
    super.initState();

    // 🔥 SAME LISTENER (UNCHANGED LOGIC)
    doc.snapshots().listen((snapshot) async {
      if (snapshot.exists) {
        final newText = snapshot['text'];

        if (newText != receivedText) {
          setState(() {
            receivedText = newText;
          });

          await Clipboard.setData(ClipboardData(text: newText));
        }
      }
    });
  }

  Future<void> sendText() async {
    await doc.set({
      'text': sendController.text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clipboard Sync')),
      body: Column(
        children: [
          // 🔹 RECEIVING AREA
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade200,
              child: SingleChildScrollView(
                child: Text(
                  receivedText.isEmpty
                      ? 'Waiting for data...'
                      : receivedText,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),

          // 🔹 SENDING AREA
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: sendController,
                    decoration: const InputDecoration(
                      hintText: 'Type here to send',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
