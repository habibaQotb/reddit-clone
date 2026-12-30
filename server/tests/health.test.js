const test = require('node:test');
const assert = require('node:assert/strict');
const request = require('supertest');
const { createApp } = require('../src/app');

test('GET /api/health returns ok', async () => {
  const res = await request(createApp()).get('/api/health');
  assert.equal(res.statusCode, 200);
  assert.equal(res.body.status, 'ok');
});
