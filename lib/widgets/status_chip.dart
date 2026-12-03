import 'package:flutter/material.dart';
import '../models/livro.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final StatusLeitura status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      StatusLeitura.queroLer => Colors.blue,
      StatusLeitura.lendo => Colors.orange,
      StatusLeitura.concluido => Colors.green,
    };
    return Chip(
      label: Text(status.label),
      avatar: Icon(Icons.bookmark, size: 16, color: color),
      side: BorderSide(color: color.withOpacity(.25)),
      backgroundColor: color.withOpacity(.10),
    );
  }
}
