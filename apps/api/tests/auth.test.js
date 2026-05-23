import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { createApp } from '../src/index.js';
import { createDb } from '../src/db/client.js';

process.env.JWT_SECRET = 'test-secret';

describe('POST /auth/register', () => {
  let app;
  beforeEach(() => {
    app = createApp(createDb());
  });

  it('creates user and returns token', async () => {
    const res = await request(app)
      .post('/auth/register')
      .send({ email: 'a@test.com', password: 'pass123' });
    expect(res.status).toBe(201);
    expect(res.body.token).toBeDefined();
  });

  it('rejects duplicate email', async () => {
    const db = createDb();
    app = createApp(db);
    await request(app).post('/auth/register').send({ email: 'a@test.com', password: 'pass123' });
    const res = await request(app)
      .post('/auth/register')
      .send({ email: 'a@test.com', password: 'other' });
    expect(res.status).toBe(409);
  });

  it('rejects missing fields', async () => {
    const res = await request(app).post('/auth/register').send({ email: 'a@test.com' });
    expect(res.status).toBe(400);
  });
});

describe('POST /auth/login', () => {
  let app;
  beforeEach(async () => {
    app = createApp(createDb());
    await request(app).post('/auth/register').send({ email: 'b@test.com', password: 'pass123' });
  });

  it('returns token on valid credentials', async () => {
    const res = await request(app)
      .post('/auth/login')
      .send({ email: 'b@test.com', password: 'pass123' });
    expect(res.status).toBe(200);
    expect(res.body.token).toBeDefined();
  });

  it('rejects wrong password', async () => {
    const res = await request(app)
      .post('/auth/login')
      .send({ email: 'b@test.com', password: 'wrong' });
    expect(res.status).toBe(401);
  });
});
