// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contraction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ContractionAdapter extends TypeAdapter<Contraction> {
  @override
  final int typeId = 0;

  @override
  Contraction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Contraction(
      startTime: fields[0] as DateTime,
      stopTime: fields[1] as DateTime,
      note: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Contraction obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.startTime)
      ..writeByte(1)
      ..write(obj.stopTime)
      ..writeByte(2)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContractionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
