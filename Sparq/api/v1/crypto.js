const crypto = require('crypto');

// The key comes from the environment, never from the source. Production refuses to start without it.
// Local development gets a random key per run, so nothing can be decrypted with a key from the repo.
const DEMO_KEY = process.env.SPARQ_DEMO_KEY || (() => {
  if (process.env.NODE_ENV === 'production') {
    throw new Error('SPARQ_DEMO_KEY must be set in production.');
  }
  return crypto.randomBytes(32).toString('hex');
})();

function encryptPayload(obj, context = '') {
  const iv = crypto.randomBytes(12);
  const key = crypto.createHash('sha256').update(DEMO_KEY + context).digest();
  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
  const plaintext = JSON.stringify(obj);
  const encrypted = Buffer.concat([cipher.update(plaintext, 'utf8'), cipher.final()]);
  const tag = cipher.getAuthTag();
  return {
    algorithm: 'AES-256-GCM',
    iv: iv.toString('base64'),
    tag: tag.toString('base64'),
    ciphertext: encrypted.toString('base64'),
    decryptedOnDevice: false,
  };
}

function decryptPayload(bundle, context = '') {
  const key = crypto.createHash('sha256').update(DEMO_KEY + context).digest();
  const decipher = crypto.createDecipheriv(
    'aes-256-gcm',
    key,
    Buffer.from(bundle.iv, 'base64')
  );
  decipher.setAuthTag(Buffer.from(bundle.tag, 'base64'));
  const decrypted = Buffer.concat([
    decipher.update(Buffer.from(bundle.ciphertext, 'base64')),
    decipher.final(),
  ]);
  return JSON.parse(decrypted.toString('utf8'));
}

module.exports = { encryptPayload, decryptPayload };
