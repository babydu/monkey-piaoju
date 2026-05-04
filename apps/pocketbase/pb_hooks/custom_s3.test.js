const test = require('node:test')
const assert = require('node:assert/strict')

global.toString = (value) => String(value ?? '')

class UnauthorizedError extends Error {}
class ForbiddenError extends Error {}
class BadRequestError extends Error {}

global.UnauthorizedError = UnauthorizedError
global.ForbiddenError = ForbiddenError
global.BadRequestError = BadRequestError

global.$os = {
  getenv(name) {
    const values = {
      S3_BUCKET: 'bucket-demo',
      S3_REGION: 'us-east-1',
      S3_ENDPOINT: 'https://example-s3.invalid',
      S3_ACCESS_KEY_ID: 'access-key',
      S3_SECRET_ACCESS_KEY: 'secret-key',
      S3_FORCE_PATH_STYLE: 'false',
      S3_PRESIGN_TOKEN_SECRET: 'secret-signing-key',
      S3_PRESIGN_EXPIRES_SECONDS: '300',
    }
    return values[name] || ''
  },
}

global.$security = {
  hs256(input, secret) {
    return `sig:${secret}:${input}`
  },
}

global.$filesystem = {
  newS3() {
    throw new Error('not used in this test')
  },
}

const storage = require('./custom_s3.js')

function makeAuthRecord({
  id = 'user-001',
  isMember = false,
  memberStatus = 'inactive',
  trialEndsAt = '',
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
        isSuperAdmin,
        role,
      }
      return values[field]
    },
  }
}

test('presignTicketImageUpload returns upload and download urls for member-capable user', () => {
  const result = storage.presignTicketImageUpload({
    authRecord: makeAuthRecord({ isMember: true }),
    ticketId: 'ticket-001',
    fileName: 'receipt.png',
    e: null,
  })

  assert.equal(result.success, true)
  assert.equal(result.objectKey, 'ticket-files/user-001/ticket-001/original/receipt.png')
  assert.match(result.uploadUrl, /\/api\/custom\/storage\/ticket-images\/upload\?token=/)
  assert.match(result.downloadUrl, /\/api\/custom\/storage\/ticket-images\/download\?token=/)
})

test('presignTicketImageUpload rejects guest-like user', () => {
  assert.throws(
    () =>
      storage.presignTicketImageUpload({
        authRecord: makeAuthRecord(),
        ticketId: 'ticket-001',
        fileName: 'receipt.png',
        e: null,
      }),
    (error) => {
      assert.equal(error instanceof ForbiddenError, true)
      assert.equal(
        error.message,
        'cloud sync is only available for member-capable accounts',
      )
      return true
    },
  )
})
