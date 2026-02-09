// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WordAdapter extends TypeAdapter<Word> {
  @override
  final int typeId = 0;

  @override
  Word read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Word(
      id: fields[0] as String,
      word: fields[1] as String,
      language: fields[2] as String,
      definition: fields[3] as String,
      translation: fields[4] as String,
      exampleSentence: fields[5] as String?,
      difficulty: fields[6] as String,
      dateAdded: fields[7] as DateTime,
      reviewCount: fields[8] as int,
      sharedBy: fields[9] as String?,
      nextReviewDate: fields[10] as DateTime?,
      interval: fields[11] as int,
      easeFactor: fields[12] as double,
      repetitions: fields[13] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Word obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.word)
      ..writeByte(2)
      ..write(obj.language)
      ..writeByte(3)
      ..write(obj.definition)
      ..writeByte(4)
      ..write(obj.translation)
      ..writeByte(5)
      ..write(obj.exampleSentence)
      ..writeByte(6)
      ..write(obj.difficulty)
      ..writeByte(7)
      ..write(obj.dateAdded)
      ..writeByte(8)
      ..write(obj.reviewCount)
      ..writeByte(9)
      ..write(obj.sharedBy)
      ..writeByte(10)
      ..write(obj.nextReviewDate)
      ..writeByte(11)
      ..write(obj.interval)
      ..writeByte(12)
      ..write(obj.easeFactor)
      ..writeByte(13)
      ..write(obj.repetitions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
