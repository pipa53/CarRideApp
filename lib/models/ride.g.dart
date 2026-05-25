// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RideAdapter extends TypeAdapter<Ride> {
  @override
  final int typeId = 3;

  @override
  Ride read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Ride(
      id: fields[0] as String?,
      fromCity: fields[1] as String,
      toCity: fields[2] as String,
      dateTime: fields[3] as DateTime,
      availableSeats: fields[4] as int,
      price: fields[5] as double,
      driverName: fields[6] as String,
      description: fields[7] as String,
      fromLat: fields[8] as double?,
      fromLng: fields[9] as double?,
      toLat: fields[10] as double?,
      toLng: fields[11] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Ride obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fromCity)
      ..writeByte(2)
      ..write(obj.toCity)
      ..writeByte(3)
      ..write(obj.dateTime)
      ..writeByte(4)
      ..write(obj.availableSeats)
      ..writeByte(5)
      ..write(obj.price)
      ..writeByte(6)
      ..write(obj.driverName)
      ..writeByte(7)
      ..write(obj.description)
      ..writeByte(8)
      ..write(obj.fromLat)
      ..writeByte(9)
      ..write(obj.fromLng)
      ..writeByte(10)
      ..write(obj.toLat)
      ..writeByte(11)
      ..write(obj.toLng);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RideAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Ride _$RideFromJson(Map<String, dynamic> json) => Ride(
      id: json['id'] as String?,
      fromCity: json['fromCity'] as String,
      toCity: json['toCity'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      availableSeats: (json['availableSeats'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
      driverName: json['driverName'] as String,
      description: json['description'] as String? ?? '',
      fromLat: (json['fromLat'] as num?)?.toDouble(),
      fromLng: (json['fromLng'] as num?)?.toDouble(),
      toLat: (json['toLat'] as num?)?.toDouble(),
      toLng: (json['toLng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$RideToJson(Ride instance) => <String, dynamic>{
      'id': instance.id,
      'fromCity': instance.fromCity,
      'toCity': instance.toCity,
      'dateTime': instance.dateTime.toIso8601String(),
      'availableSeats': instance.availableSeats,
      'price': instance.price,
      'driverName': instance.driverName,
      'description': instance.description,
      'fromLat': instance.fromLat,
      'fromLng': instance.fromLng,
      'toLat': instance.toLat,
      'toLng': instance.toLng,
    };
