import 'package:flutter_test/flutter_test.dart';
import 'package:ticket_manager_app/core/database/app_database_web.dart';

void main() {
  test('web database can search tickets by OCR text and remark', () async {
    final database = AppDatabaseWeb();
    final ticketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-search',
      sourceLabel: '相册',
      imageOriginalPath: '/tmp/example.png',
    );

    await database.updateTicketOcrRawText(
      ticketId: ticketId,
      ocrRawText: '出差报销出租车发票',
    );
    await database.updateTicketDraft(
      ticketId: ticketId,
      title: '出租车票据',
      ocrEditedText: '出差报销出租车发票',
      remark: '用于四月差旅报销',
    );

    final ocrResults = await database.searchTickets(query: '出租车');
    final remarkResults = await database.searchTickets(query: '差旅报销');

    expect(ocrResults.any((ticket) => ticket.id == ticketId), isTrue);
    expect(remarkResults.any((ticket) => ticket.id == ticketId), isTrue);
  });

  test('web database can soft delete and restore ticket', () async {
    final database = AppDatabaseWeb();
    final ticketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-delete',
      sourceLabel: '相册',
      imageOriginalPath: '/tmp/example.png',
    );

    final didDelete = await database.softDeleteTicket(ticketId: ticketId);
    final deletedTickets = await database.getDeletedTickets();
    final homeTicketsAfterDelete = await database.getHomeTickets();
    final didRestore = await database.restoreTicket(ticketId: ticketId);
    final homeTicketsAfterRestore = await database.getHomeTickets();

    expect(didDelete, isTrue);
    expect(deletedTickets.any((ticket) => ticket.id == ticketId), isTrue);
    expect(
        homeTicketsAfterDelete.any((ticket) => ticket.id == ticketId), isFalse);
    expect(didRestore, isTrue);
    expect(
        homeTicketsAfterRestore.any((ticket) => ticket.id == ticketId), isTrue);
  });

  test('web database isolates home, search and detail by user scope', () async {
    final database = AppDatabaseWeb();
    const userA = 'user-a';
    const userB = 'user-b';

    final guestTicketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-guest',
      sourceLabel: '游客',
      imageOriginalPath: '/tmp/guest.png',
    );
    final userATicketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-user-a',
      sourceLabel: '账号A',
      imageOriginalPath: '/tmp/user-a.png',
      userId: userA,
    );
    final userBTicketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-user-b',
      sourceLabel: '账号B',
      imageOriginalPath: '/tmp/user-b.png',
      userId: userB,
    );

    await database.updateTicketDraft(
      ticketId: guestTicketId,
      title: 'guest only ticket',
      ocrEditedText: 'guest only text',
      remark: 'guest only remark',
    );
    await database.updateTicketDraft(
      ticketId: userATicketId,
      userId: userA,
      title: 'alpha only ticket',
      ocrEditedText: 'alpha only text',
      remark: 'alpha only remark',
    );
    await database.updateTicketDraft(
      ticketId: userBTicketId,
      userId: userB,
      title: 'bravo only ticket',
      ocrEditedText: 'bravo only text',
      remark: 'bravo only remark',
    );

    final guestHome = await database.getHomeTickets();
    final userAHome = await database.getHomeTickets(userId: userA);
    final userBHome = await database.getHomeTickets(userId: userB);

    expect(guestHome.map((ticket) => ticket.id), contains(guestTicketId));
    expect(
        guestHome.map((ticket) => ticket.id), isNot(contains(userATicketId)));
    expect(
        guestHome.map((ticket) => ticket.id), isNot(contains(userBTicketId)));

    expect(userAHome.map((ticket) => ticket.id), contains(userATicketId));
    expect(
        userAHome.map((ticket) => ticket.id), isNot(contains(guestTicketId)));
    expect(
        userAHome.map((ticket) => ticket.id), isNot(contains(userBTicketId)));

    expect(userBHome.map((ticket) => ticket.id), contains(userBTicketId));
    expect(
        userBHome.map((ticket) => ticket.id), isNot(contains(guestTicketId)));
    expect(
        userBHome.map((ticket) => ticket.id), isNot(contains(userATicketId)));

    final guestSearch = await database.searchTickets(query: 'guest only');
    final userASearch =
        await database.searchTickets(query: 'alpha only', userId: userA);
    final userBSearch =
        await database.searchTickets(query: 'bravo only', userId: userB);

    expect(guestSearch.map((ticket) => ticket.id), contains(guestTicketId));
    expect(userASearch.map((ticket) => ticket.id), contains(userATicketId));
    expect(userBSearch.map((ticket) => ticket.id), contains(userBTicketId));

    expect(await database.getTicketDetail(guestTicketId), isNotNull);
    expect(
        await database.getTicketDetail(guestTicketId, userId: userA), isNull);
    expect(await database.getTicketDetail(userATicketId, userId: userA),
        isNotNull);
    expect(
        await database.getTicketDetail(userATicketId, userId: userB), isNull);
    expect(await database.getTicketDetail(userBTicketId, userId: userB),
        isNotNull);
    expect(await database.getTicketDetail(userBTicketId), isNull);
  });

  test('web database rejects cross-user update and delete operations',
      () async {
    final database = AppDatabaseWeb();
    const userA = 'user-a';
    const userB = 'user-b';

    final userBTicketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-owned-by-b',
      sourceLabel: '账号B',
      imageOriginalPath: '/tmp/user-b.png',
      userId: userB,
    );

    final updatedByWrongUser = await database.updateTicketDraft(
      ticketId: userBTicketId,
      userId: userA,
      title: 'hijacked title',
      ocrEditedText: 'hijacked ocr',
      remark: 'hijacked remark',
    );
    final deletedByWrongUser = await database.softDeleteTicket(
      ticketId: userBTicketId,
      userId: userA,
    );
    final ownerDetail =
        await database.getTicketDetail(userBTicketId, userId: userB);

    expect(updatedByWrongUser, isFalse);
    expect(deletedByWrongUser, isFalse);
    expect(ownerDetail, isNotNull);
    expect(ownerDetail!.title, isNot('hijacked title'));
  });

  test('web database rejects cross-user restore from recycle bin', () async {
    final database = AppDatabaseWeb();
    const userA = 'user-a';
    const userB = 'user-b';

    final userBTicketId = await database.createDraftTicketWithImage(
      ticketId: 'ticket-restore-owned-by-b',
      sourceLabel: '账号B',
      imageOriginalPath: '/tmp/user-b.png',
      userId: userB,
    );

    final deletedByOwner = await database.softDeleteTicket(
      ticketId: userBTicketId,
      userId: userB,
    );
    final restoreByWrongUser = await database.restoreTicket(
      ticketId: userBTicketId,
      userId: userA,
    );
    final deletedForOwner = await database.getDeletedTickets(userId: userB);
    final deletedForWrongUser = await database.getDeletedTickets(userId: userA);

    expect(deletedByOwner, isTrue);
    expect(restoreByWrongUser, isFalse);
    expect(deletedForOwner.map((ticket) => ticket.id), contains(userBTicketId));
    expect(
      deletedForWrongUser.map((ticket) => ticket.id),
      isNot(contains(userBTicketId)),
    );
  });

  test('web database pending cloud sync state is isolated by task userId',
      () async {
    final database = AppDatabaseWeb();
    const userA = 'user-a';
    const userB = 'user-b';

    await database.createDraftTicket(
      sourceLabel: '账号B初始票据',
      userId: userB,
    );
    await database.enqueueSyncTask(
      type: 'metadata_push',
      payload: '{"userId":"user-b"}',
    );

    expect(
      await database.hasPendingCloudSyncChanges(userId: userA),
      isFalse,
    );
    expect(
      await database.hasPendingCloudSyncChanges(userId: userB),
      isTrue,
    );
  });

  test(
      'web database latest successful metadata state is isolated by task userId',
      () async {
    final database = AppDatabaseWeb();
    const userA = 'user-a';
    const userB = 'user-b';

    await database.enqueueSyncTask(
      type: 'metadata_push',
      payload: '{"userId":"user-b"}',
    );
    final runnable = await database.getRunnableSyncTasks(
      beforeOrAt: DateTime.now(),
      type: 'metadata_push',
    );
    expect(runnable, hasLength(1));
    await database.markSyncTaskRunning(taskId: runnable.single.id);
    await database.markSyncTaskSucceeded(
      taskId: runnable.single.id,
      payload: '{"userId":"user-b"}',
    );

    await database.createDraftTicket(
      sourceLabel: '账号A新增票据',
      userId: userA,
    );

    expect(
      await database.hasPendingCloudSyncChanges(userId: userA),
      isTrue,
    );
    expect(
      await database.hasPendingCloudSyncChanges(userId: userB),
      isFalse,
    );
  });
}
