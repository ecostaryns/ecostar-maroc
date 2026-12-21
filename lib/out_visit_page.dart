import 'package:flutter/material.dart';

const Color ecoGreen = Color(0xFF16733B);
const Color ecoYellow = Color(0xFFF2C230);

class OutVisitPage extends StatefulWidget {
  const OutVisitPage({super.key});

  @override
  State<OutVisitPage> createState() => _OutVisitPageState();
}

class _OutVisitPageState extends State<OutVisitPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الزيارات خارج التوزيع'),
        backgroundColor: ecoGreen,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'الزيارات خارج التوزيع',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
