import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/config/app_config.dart';
import 'package:ticket_manager_app/core/pocketbase/pocketbase_batch_client.dart';

void main() {
  test('builds create update delete and upsert requests for piaoju', () {
    final client = PocketBaseBatchClient(collectionName: 'piaoju');

    final createRequest = client.create(<String, dynamic>{'title': '票据A'});
    final updateRequest =
        client.update('record-1', <String, dynamic>{'title': '票据B'});
    final deleteRequest = client.delete('record-2');
    final upsertRequest =
        client.upsert(<String, dynamic>{'id': 'record-3', 'title': '票据C'});

    expect(createRequest.toJson()['url'], '/api/collections/piaoju/records');
    expect(createRequest.toJson()['method'], 'POST');
    expect(updateRequest.toJson()['url'],
        '/api/collections/piaoju/records/record-1');
    expect(updateRequest.toJson()['method'], 'PATCH');
    expect(deleteRequest.toJson()['url'],
        '/api/collections/piaoju/records/record-2');
    expect(deleteRequest.toJson()['method'], 'DELETE');
    expect(upsertRequest.toJson()['url'], '/api/collections/piaoju/records');
    expect(upsertRequest.toJson()['method'], 'PUT');
    expect((upsertRequest.toJson()['body'] as Map<String, dynamic>)['id'],
        'record-3');
  });

  test('upsert requires id field', () {
    final client = PocketBaseBatchClient(collectionName: 'piaoju');

    expect(
      () => client.upsert(<String, dynamic>{'title': 'missing id'}),
      throwsA(isA<PocketBaseBatchException>()),
    );
  });

  test('batch result item parses status and body', () {
    final item = PocketBaseBatchResultItem.fromJson(<String, dynamic>{
      'status': 200,
      'body': <String, dynamic>{
        'collectionName': 'piaoju',
        'id': '1lsu59fxkx3nx6g',
      },
    });

    expect(item.status, 200);
    expect(item.body['collectionName'], 'piaoju');
    expect(item.body['id'], '1lsu59fxkx3nx6g');
  });

  test('send rejects placeholder pocketbase base url', () async {
    final client = PocketBaseBatchClient(collectionName: 'piaoju');

    await expectLater(
      () => client.send([
        client.create(<String, dynamic>{'title': '票据A'}),
      ]),
      throwsA(
        isA<PocketBaseBatchException>().having(
          (error) => error.message,
          'message',
          AppConfig.pocketBaseUnavailableMessage,
        ),
      ),
    );
  });
}
