function ensureAuthenticatedUser(authRecord) {
  if (!authRecord || !authRecord.id) {
    throw new UnauthorizedError('auth user is required')
  }

  return authRecord
}

function toIsoNow() {
  return new Date().toISOString()
}

function parseDate(value) {
  const text = toString(value || '').trim()
  if (!text) {
    return null
  }

  const parsed = new Date(text)
  if (Number.isNaN(parsed.getTime())) {
    return null
  }

  return parsed
}

function asBool(value) {
  if (typeof value === 'boolean') {
    return value
  }

  const normalized = toString(value || '').trim().toLowerCase()
  return normalized === 'true' || normalized === '1'
}

function isSuperAdminRecord(record) {
  if (!record || typeof record.get !== 'function') {
    return false
  }

  if (asBool(record.get('isSuperAdmin'))) {
    return true
  }

  const role = toString(record.get('role') || '').trim().toLowerCase()
  return role === 'super_admin' || role === 'developer' || role === 'admin'
}

function readTrialEndsAt(record) {
  if (!record || typeof record.get !== 'function') {
    return null
  }

  const fieldNames = ['trialEndsAt', 'trialExpireAt', 'trialExpiresAt']
  for (const fieldName of fieldNames) {
    const parsed = parseDate(record.get(fieldName))
    if (parsed) {
      return parsed
    }
  }

  return null
}

function hasMemberSyncAccess(record) {
  if (!record || typeof record.get !== 'function') {
    return false
  }

  if (isSuperAdminRecord(record)) {
    return true
  }

  if (asBool(record.get('isMember'))) {
    return true
  }

  const status = toString(record.get('memberStatus') || '').trim().toLowerCase()
  if (status === 'active' || status === 'paid') {
    return true
  }

  const trialEndsAt = readTrialEndsAt(record)
  return !!trialEndsAt && trialEndsAt.getTime() > Date.now()
}

function normalizeItems(items) {
  if (!Array.isArray(items)) {
    return []
  }

  return items.filter((item) => item && typeof item === 'object')
}

function collectIds(items) {
  const result = []
  for (const item of items) {
    const id = toString(item.id || '').trim()
    if (id) {
      result.push(id)
    }
  }
  return result
}

function requireSyncCollection(app) {
  try {
    return app.findCollectionByNameOrId('sync_metadata_snapshots')
  } catch (error) {
    throw new BadRequestError('sync_metadata_snapshots collection is required before enabling cloud sync')
  }
}

function normalizeScopedItems(items, userId, resourceLabel, warnings) {
  const accepted = []
  for (const item of normalizeItems(items)) {
    const id = toString(item.id || '').trim()
    if (!id) {
      warnings.push(`some ${resourceLabel} were skipped because id is missing`)
      continue
    }

    const itemUserId = toString(item.userId || '').trim()
    if (itemUserId && itemUserId !== userId) {
      warnings.push(`some ${resourceLabel} were skipped because user scope is invalid`)
      continue
    }

    accepted.push({
      ...item,
      id,
      userId,
    })
  }
  return accepted
}

function parseSnapshotPayload(payload) {
  const text = toString(payload || '').trim()
  if (!text) {
    return {
      syncMode: 'full',
      baseSyncedAt: '',
      tickets: [],
      tags: [],
      collections: [],
    }
  }

  try {
    const parsed = JSON.parse(text)
    if (!parsed || typeof parsed !== 'object') {
      throw new Error('payload must be object')
    }
    return {
      syncMode: toString(parsed.syncMode || 'full').trim().toLowerCase() === 'incremental'
        ? 'incremental'
        : 'full',
      baseSyncedAt: toString(parsed.baseSyncedAt || '').trim(),
      tickets: normalizeItems(parsed.tickets),
      tags: normalizeItems(parsed.tags),
      collections: normalizeItems(parsed.collections),
    }
  } catch (error) {
    throw new BadRequestError('stored sync snapshot payload is invalid')
  }
}

function upsertById(targetMap, items) {
  for (const item of normalizeItems(items)) {
    const id = toString(item.id || '').trim()
    if (!id) {
      continue
    }
    targetMap[id] = {
      ...item,
      id,
    }
  }
}

function readNumber(value, fallback) {
  const parsed = Number(value)
  return Number.isFinite(parsed) ? parsed : fallback
}

function roundMegabytes(value) {
  return Math.round(value * 10) / 10
}

function findReplayStartIndex(chronological) {
  let replayStartIndex = 0
  for (let index = chronological.length - 1; index >= 0; index -= 1) {
    const payload = parseSnapshotPayload(chronological[index].get('payload'))
    if (payload.syncMode === 'full') {
      replayStartIndex = index
      break
    }
  }
  return replayStartIndex
}

function replayLatestTicketMap(records) {
  const chronological = (Array.isArray(records) ? records : []).slice().reverse()
  const replayStartIndex = findReplayStartIndex(chronological)

  const ticketMap = {}
  for (let index = replayStartIndex; index < chronological.length; index += 1) {
    const payload = parseSnapshotPayload(chronological[index].get('payload'))
    upsertById(ticketMap, payload.tickets)
  }

  return ticketMap
}

function calculateCloudSpaceUsedFromTickets(ticketMap) {
  const totalBytes = Object.values(ticketMap).reduce((total, ticket) => {
    const size = readNumber(ticket && ticket.imageOriginalByteSize, 0)
    return size > 0 ? total + size : total
  }, 0)

  return roundMegabytes(totalBytes / (1024 * 1024))
}

function updateUserCloudSpaceUsed(args) {
  const snapshotCollection = requireSyncCollection(args.app)
  const records = args.app.findRecordsByFilter(
    snapshotCollection,
    'user = {:user}',
    '-syncedAt',
    200,
    0,
    { user: args.userId },
  ) || []
  const ticketMap = replayLatestTicketMap(records)
  const cloudSpaceUsed = calculateCloudSpaceUsedFromTickets(ticketMap)
  const userRecord = args.app.findRecordById('users', args.userId)
  if (!userRecord || typeof userRecord.set !== 'function') {
    return cloudSpaceUsed
  }

  const currentUsed = readNumber(userRecord.get('cloudSpaceUsed'), 0)
  if (currentUsed !== cloudSpaceUsed) {
    userRecord.set('cloudSpaceUsed', cloudSpaceUsed)
    args.app.save(userRecord)
  }

  return cloudSpaceUsed
}

function pushMetadataSnapshot(args) {
  const authRecord = ensureAuthenticatedUser(args.authRecord)
  if (!hasMemberSyncAccess(authRecord)) {
    throw new ForbiddenError('cloud sync is only available for member-capable accounts')
  }

  const warnings = []
  const userId = authRecord.id
  const syncMode = toString(args.syncMode || '').trim().toLowerCase() === 'incremental'
    ? 'incremental'
    : 'full'
  const baseSyncedAt = toString(args.baseSyncedAt || '').trim()
  const tickets = normalizeScopedItems(args.tickets, userId, 'tickets', warnings)
  const tags = normalizeScopedItems(args.tags, userId, 'tags', warnings)
  const collections = normalizeScopedItems(args.collections, userId, 'collections', warnings)
  const syncedAt = toIsoNow()

  const snapshotCollection = requireSyncCollection(args.app)
  const snapshotRecord = new Record(snapshotCollection)
  snapshotRecord.set('user', userId)
  snapshotRecord.set('payload', JSON.stringify({
    syncMode,
    baseSyncedAt,
    tickets,
    tags,
    collections,
  }))
  snapshotRecord.set('ticketCount', tickets.length)
  snapshotRecord.set('tagCount', tags.length)
  snapshotRecord.set('collectionCount', collections.length)
  snapshotRecord.set('syncedAt', syncedAt)
  args.app.save(snapshotRecord)
  updateUserCloudSpaceUsed({
    app: args.app,
    userId,
  })

  return {
    success: true,
    stage: syncMode === 'incremental' ? 'metadata_delta_persisted' : 'metadata_snapshot_persisted',
    syncedAt,
    acceptedTickets: tickets.length,
    acceptedTags: tags.length,
    acceptedCollections: collections.length,
    totalTickets: normalizeItems(args.tickets).length,
    totalTags: normalizeItems(args.tags).length,
    totalCollections: normalizeItems(args.collections).length,
    warnings,
    message: tickets.length > 0 || tags.length > 0 || collections.length > 0
      ? syncMode === 'incremental'
        ? 'metadata delta persisted to PocketBase'
        : 'metadata snapshot persisted to PocketBase'
      : 'no local metadata to sync yet',
  }
}

function pullLatestMetadataSnapshot(args) {
  const authRecord = ensureAuthenticatedUser(args.authRecord)
  if (!hasMemberSyncAccess(authRecord)) {
    throw new ForbiddenError('cloud sync is only available for member-capable accounts')
  }

  const userId = authRecord.id
  const snapshotCollection = requireSyncCollection(args.app)
  const records = args.app.findRecordsByFilter(
    snapshotCollection,
    'user = {:user}',
    '-syncedAt',
    200,
    0,
    { user: userId },
  ) || []

  if (!Array.isArray(records) || records.length === 0) {
    return {
      success: true,
      syncedAt: '',
      ticketCount: 0,
      tagCount: 0,
      collectionCount: 0,
      tickets: [],
      tags: [],
      collections: [],
      message: 'no cloud metadata snapshot found',
    }
  }

  const chronological = records.slice().reverse()
  const replayStartIndex = findReplayStartIndex(chronological)
  const ticketMap = replayLatestTicketMap(records)
  const tagMap = {}
  const collectionMap = {}
  let latestSyncedAt = ''

  for (let index = replayStartIndex; index < chronological.length; index += 1) {
    const record = chronological[index]
    const payload = parseSnapshotPayload(record.get('payload'))
    upsertById(tagMap, payload.tags)
    upsertById(collectionMap, payload.collections)
    latestSyncedAt = toString(record.get('syncedAt') || '').trim()
  }

  const tickets = Object.values(ticketMap)
  const tags = Object.values(tagMap)
  const collections = Object.values(collectionMap)

  return {
    success: true,
    syncedAt: latestSyncedAt,
    ticketCount: tickets.length,
    tagCount: tags.length,
    collectionCount: collections.length,
    tickets,
    tags,
    collections,
    message: 'latest cloud metadata snapshot prepared',
  }
}

module.exports = {
  calculateCloudSpaceUsedFromTickets,
  ensureAuthenticatedUser,
  findReplayStartIndex,
  hasMemberSyncAccess,
  readTrialEndsAt,
  replayLatestTicketMap,
  pushMetadataSnapshot,
  pullLatestMetadataSnapshot,
  updateUserCloudSpaceUsed,
}
