import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'contraction.g.dart';

@HiveType(typeId: 0)
class Contraction extends HiveObject {
  @HiveField(0)
  DateTime startTime;

  @HiveField(1)
  DateTime stopTime;

  @HiveField(2)
  String note;

  bool isEditing = false;
  late final TextEditingController noteController;
  late final FocusNode focusNode;

  Contraction({
    required this.startTime,
    required this.stopTime,
    this.note = '',
  }) {
    noteController = TextEditingController(text: note);
    noteController.addListener(_autoSave);
    focusNode = FocusNode();
  }

  void _autoSave() {
    if (note != noteController.text) {
      note = noteController.text;
      save();
    }
  }

  Duration get duration => stopTime.difference(startTime);

  @override
  Future<void> delete() async {
    noteController.removeListener(_autoSave);
    noteController.dispose();
    focusNode.dispose();
    await super.delete();
  }
}
