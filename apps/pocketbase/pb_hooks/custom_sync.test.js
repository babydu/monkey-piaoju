const test = require('node:test')
const assert = require('node:assert/strict')

global.toString = (value) => String(value ?? '')

class UnauthorizedError extends Error {}
class ForbiddenError extends Error {}
class BadRequestError extends Error {}

global.UnauthorizedError = UnauthorizedError
global.ForbiddenError = ForbiddenError
global.BadRequestError = BadRequestError
global.Record = class {
  constructor(collection) {
    this.collection = collection
    this.values = {}
  }

  set(field, value) {
    this.values[field] = value
  }

  get(field) {
    return this.values[field]
  }
}

const sync = require('./custom_sync.js')

function makeAuthRecord({
  id = 'user-001',
  isMember = false,
  memberStatus = 'inactive',
  trialEndsAt = '',
  trialExpireAt = '',
  trialExpiresAt = '',
  isSuperAdmin = false,
  role = '',
} = {}) {
  return {
    id,
    get(field) {
      const values = {
        isMember,
        memberStatus,
        trialEndsAt,
        trialExpireAt,
        trialExpiresAt,
        isSuperAdmin,
        role,
      }
      return values[field]
    },
  }
}

function makeSnapshotRecord({ syncedAt, payload }) {
  return {
    get(field) {
      if (field === 'syncedAt') {
        return syncedAt
      }
      if (field === 'payload') {
        return payload
      }
      return undefined
    },
  }
}

function makeApp(records) {
  return {
    findCollectionByNameOrId(name) {
      assert.equal(name, 'sync_metadata_snapshots')
      return { name }
    },
    findRecordsByFilter(collection, filter, sort, limit, offset, params) {
      assert.deepEqual(collection, { name: 'sync_metadata_snapshots' })
      assert.equal(filter, 'user = {:user}')
      assert.equal(sort, '-syncedAt')
      assert.equal(limit, 200)
      assert.equal(offset, 0)
      assert.deepEqual(params, { user: 'user-001' })
      return records
    },
  }
}

test('pullLatestMetadataSnapshot returns empty payload when no cloud snapshot exists', () => {
  const result = sync.pullLatestMetadataSnapshot({
    app: makeApp([]),
    authRecord: makeAuthRecord({
      isMember: true,
    }),
  })

  assert.equal(result.success, true)
  assert.equal(result.syncedAt, '')
  assert.equal(result.ticketCount, 0)
  assert.equal(result.tagCount, 0)
  assert.equal(result.collectionCount, 0)
  assert.deepEqual(result.tickets, [])
  assert.deepEqual(result.tags, [])
  assert.deepEqual(result.collections, [])
  assert.equal(result.message, 'no cloud metadata snapshot found')
})

test('hasMemberSyncAccess accepts active trial aliases', () => {
  const futureIso = new Date(Date.now() + 60 * 60 * 1000).toISOString()

  assert.equal(
    sync.hasMemberSyncAccess(
      makeAuthRecord({
        trialExpireAt: futureIso,
      }),
    ),
    true,
  )

  assert.equal(
    sync.hasMemberSyncAccess(
      makeAuthRecord({
        trialExpiresAt: futureIso,
      }),
    ),
    true,
  )
})

test('pushMetadataSnapshot recalculates cloudSpaceUsed from latest ticket snapshots', () => {
  const snapshotCollection = { name: 'sync_metadata_snapshots' }
  const snapshotRecords = []
  const userRecord = {
    values: { cloudSpaceUsed: 0 },
    get(field) {
      return this.values[field]
    },
    set(field, value) {
      this.values[field] = value
    },
  }

  const app = {
    findCollectionByNameOrId(name) {
      assert.equal(name, 'sync_metadata_snapshots')
      return snapshotCollection
    },
    save(record) {
      if (record.collection === snapshotCollection) {
        snapshotRecords.push(record)
        return
      }
      assert.equal(record, userRecord)
    },
    findRecordById(collectionName, recordId) {
      assert.equal(collectionName, 'users')
      assert.equal(recordId, 'user-001')
      return userRecord
    },
    findRecordsByFilter(collection, filter, sort, limit, offset, params) {
      assert.equal(collection, snapshotCollection)
      assert.equal(filter, 'user = {:user}')
      assert.equal(sort, '-syncedAt')
      assert.equal(limit, 200)
      assert.equal(offset, 0)
      assert.deepEqual(params, { user: 'user-001' })
      return snapshotRecords
    },
  }

  const result = sync.pushMetadataSnapshot({
    app,
    authRecord: makeAuthRecord({ isMember: true }),
    syncMode: 'full',
    tickets: [
      { id: 'ticket-001', userId: 'user-001', imageOriginalByteSize: 1.5 * 1024 * 1024 },
      { id: 'ticket-002', userId: 'user-001', imageOriginalByteSize: 2 * 1024 * 1024 },
    ],
    tags: [],
    collections: [],
  })

  assert.equal(result.success, true)
  assert.equal(userRecord.get('cloudSpaceUsed'), 3.5)
})

test('pullLatestMetadataSnapshot replays from latest full snapshot and applies later incrementals', () => {
  const records = [
    makeSnapshotRecord({
      syncedAt: '2026-04-23T10:00:00Z',
      payload: JSON.stringify({
        syncMode: 'incremental',
        tickets: [
          {
            id: 'ticket-003',
            userId: 'user-001',
            title: '新增票据',
            type: '门票',
            createdAt: '2026-04-23T10:00:00Z',
            updatedAt: '2026-04-23T10:00:00Z',
          },
        ],
        collections: [
          {
            id: 'collection-002',
            userId: 'user-001',
            name: '演出',
            createdAt: '2026-04-23T10:00:00Z',
          },
        ],
      }),
    }),
    makeSnapshotRecord({
      syncedAt: '2026-04-22T10:00:00Z',
      payload: JSON.stringify({
        syncMode: 'incremental',
        tickets: [
          {
            id: 'ticket-001',
            userId: 'user-001',
            title: '更新后的票据标题',
            type: '机票',
            createdAt: '2026-04-21T10:00:00Z',
            updatedAt: '2026-04-22T10:00:00Z',
          },
        ],
        tags: [
          {
            id: 'tag-002',
            userId: 'user-001',
            name: '差旅',
            color: '#0D9488',
            createdAt: '2026-04-22T10:00:00Z',
          },
        ],
      }),
    }),
    makeSnapshotRecord({
      syncedAt: '2026-04-21T10:00:00Z',
      payload: JSON.stringify({
        syncMode: 'full',
        tickets: [
          {
            id: 'ticket-001',
            userId: 'user-001',
            title: '初始票据标题',
            type: '机票',
            createdAt: '2026-04-21T10:00:00Z',
            updatedAt: '2026-04-21T10:00:00Z',
          },
          {
            id: 'ticket-002',
            userId: 'user-001',
            title: '保留的旧票据',
            type: '火车票',
            createdAt: '2026-04-21T10:05:00Z',
            updatedAt: '2026-04-21T10:05:00Z',
          },
        ],
        tags: [
          {
            id: 'tag-001',
            userId: 'user-001',
            name: '默认标签',
            color: '#111111',
            createdAt: '2026-04-21T10:00:00Z',
          },
        ],
        collections: [
          {
            id: 'collection-001',
            userId: 'user-001',
            name: '默认合集',
            createdAt: '2026-04-21T10:00:00Z',
          },
        ],
      }),
    }),
  ]

  const result = sync.pullLatestMetadataSnapshot({
    app: makeApp(records),
    authRecord: makeAuthRecord({ isMember: true }),
  })

  assert.equal(result.syncedAt, '2026-04-23T10:00:00Z')
  assert.equal(result.ticketCount, 3)
  assert.equal(result.tagCount, 2)
  assert.equal(result.collectionCount, 2)
  assert.equal(result.message, 'latest cloud metadata snapshot prepared')

  const tickets = Object.fromEntries(result.tickets.map((item) => [item.id, item]))
  assert.equal(tickets['ticket-001'].title, '更新后的票据标题')
  assert.equal(tickets['ticket-002'].title, '保留的旧票据')
  assert.equal(tickets['ticket-003'].title, '新增票据')

  const tags = Object.fromEntries(result.tags.map((item) => [item.id, item]))
  assert.equal(tags['tag-001'].name, '默认标签')
  assert.equal(tags['tag-002'].name, '差旅')

  const collections = Object.fromEntries(
    result.collections.map((item) => [item.id, item]),
  )
  assert.equal(collections['collection-001'].name, '默认合集')
  assert.equal(collections['collection-002'].name, '演出')
})

test('pullLatestMetadataSnapshot replays all incrementals when no full baseline exists', () => {
  const records = [
    makeSnapshotRecord({
      syncedAt: '2026-04-23T10:00:00Z',
      payload: JSON.stringify({
        syncMode: 'incremental',
        tickets: [
          {
            id: 'ticket-002',
            userId: 'user-001',
            title: '后续增量',
            type: '门票',
            createdAt: '2026-04-23T10:00:00Z',
            updatedAt: '2026-04-23T10:00:00Z',
          },
        ],
      }),
    }),
    makeSnapshotRecord({
      syncedAt: '2026-04-22T10:00:00Z',
      payload: JSON.stringify({
        syncMode: 'incremental',
        tickets: [
          {
            id: 'ticket-001',
            userId: 'user-001',
            title: '首次增量',
            type: '机票',
            createdAt: '2026-04-22T10:00:00Z',
            updatedAt: '2026-04-22T10:00:00Z',
          },
        ],
      }),
    }),
  ]

  const result = sync.pullLatestMetadataSnapshot({
    app: makeApp(records),
    authRecord: makeAuthRecord({ isMember: true }),
  })

  assert.equal(result.syncedAt, '2026-04-23T10:00:00Z')
  assert.equal(result.ticketCount, 2)
  assert.deepEqual(
    result.tickets.map((item) => item.id).sort(),
    ['ticket-001', 'ticket-002'],
  )
})

test('pullLatestMetadataSnapshot throws bad request when stored payload is invalid', () => {
  const records = [
    makeSnapshotRecord({
      syncedAt: '2026-04-23T10:00:00Z',
      payload: '{invalid json}',
    }),
  ]

  assert.throws(
    () =>
      sync.pullLatestMetadataSnapshot({
        app: makeApp(records),
        authRecord: makeAuthRecord({ isMember: true }),
      }),
    (error) => {
      assert.equal(error instanceof BadRequestError, true)
      assert.equal(error.message, 'stored sync snapshot payload is invalid')
      return true
    },
  )
})
