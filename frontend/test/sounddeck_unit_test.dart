import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/models/category_model.dart';
import 'package:frontend/models/audio_asset_model.dart';
import 'package:frontend/models/conversion_job_model.dart';
import 'package:frontend/models/upload_job_model.dart';
import 'package:frontend/models/activity_model.dart';

void main() {
  group('SoundDeck Models Unit Tests', () {
    test('UserModel and UserStats parse correctly', () {
      final json = {
        'id': 1,
        'name': 'Blox Master',
        'email': 'creator@sounddeck.com',
        'roblox_username': 'BloxMaster99',
        'avatar': 'https://example.com/avatar.png',
        'stats': {
          'total_audio': 15,
          'converted_count': 10,
          'uploaded_count': 5,
          'favorites_count': 3,
        },
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 1);
      expect(user.name, 'Blox Master');
      expect(user.email, 'creator@sounddeck.com');
      expect(user.robloxUsername, 'BloxMaster99');
      expect(user.stats?.totalAudio, 15);
      expect(user.stats?.convertedCount, 10);
      expect(user.stats?.uploadedCount, 5);
      expect(user.stats?.favoritesCount, 3);

      final userMap = user.toJson();
      expect(userMap['id'], 1);
      expect(userMap['name'], 'Blox Master');
    });

    test('CategoryModel parses correctly', () {
      final json = {
        'id': 2,
        'name': 'Sound FX',
        'description': 'Short game audio effects',
        'tracks_count': 12,
      };

      final cat = CategoryModel.fromJson(json);
      expect(cat.id, 2);
      expect(cat.name, 'Sound FX');
      expect(cat.tracksCount, 12);
    });

    test('AudioFileModel formats duration and sizes correctly', () {
      final file = AudioFileModel(
        id: 1,
        originalName: 'laser_shot.wav',
        storagePath: 'audios/laser_shot.ogg',
        mimeType: 'audio/ogg',
        fileSize: 2097152, // 2 MB
        duration: 125.5, // 02:05
      );

      expect(file.formattedDuration, '02:05');
      expect(file.formattedSize, '2.0 MB');
    });

    test('AudioAssetModel copies and parses correctly', () {
      final json = {
        'id': 10,
        'user_id': 1,
        'category_id': 2,
        'title': 'Laser Blast SFX',
        'description': 'Futuristic raygun shot',
        'roblox_asset_id': 'rbxassetid://1234567890',
        'permission_status': 'self_owned',
        'is_favorite': true,
        'created_at': '2026-11-28T12:00:00Z',
      };

      final asset = AudioAssetModel.fromJson(json);
      expect(asset.id, 10);
      expect(asset.title, 'Laser Blast SFX');
      expect(asset.robloxAssetId, 'rbxassetid://1234567890');
      expect(asset.isFavorite, true);

      final updated = asset.copyWith(isFavorite: false);
      expect(updated.isFavorite, false);
      expect(updated.title, 'Laser Blast SFX');
    });

    test('ConversionJobModel handles status and formats', () {
      final json = {
        'id': 5,
        'user_id': 1,
        'audio_file_id': 10,
        'input_format': 'mp3',
        'output_format': 'ogg',
        'output_path': 'converted/output.ogg',
        'status': 'completed',
        'error_message': null,
      };

      final job = ConversionJobModel.fromJson(json);
      expect(job.id, 5);
      expect(job.inputFormat, 'mp3');
      expect(job.outputFormat, 'ogg');
      expect(job.status, 'completed');
    });

    test('UploadJobModel tracks Roblox asset ID and ingestion state', () {
      final json = {
        'id': 7,
        'user_id': 1,
        'audio_file_id': 10,
        'audio_asset_id': 10,
        'provider_request_id': 'req_roblox_123',
        'status': 'completed',
        'error_message': null,
      };

      final job = UploadJobModel.fromJson(json);
      expect(job.id, 7);
      expect(job.providerRequestId, 'req_roblox_123');
      expect(job.status, 'completed');
    });

    test('ActivityModel serializes correctly', () {
      final json = {
        'id': 15,
        'user_id': 1,
        'action': 'convert',
        'description': 'Converted laser_shot.wav to OGG Vorbis',
        'metadata': {'format': 'ogg'},
        'created_at': '2026-11-28T15:00:00Z',
      };

      final activity = ActivityModel.fromJson(json);
      expect(activity.id, 15);
      expect(activity.action, 'convert');
      expect(activity.description, contains('OGG Vorbis'));
    });
  });
}
