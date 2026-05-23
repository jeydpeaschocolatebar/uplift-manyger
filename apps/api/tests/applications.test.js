import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { createApp } from '../src/index.js';
import { createDb } from '../src/db/client.js';

process.env.JWT_SECRET = 'test-secret';

async function setup() {
  const db = createDb();
  const app = createApp(db);
  const res = await request(app)
    .post('/auth/register')
    .send({ email: 'user@test.com', password: 'pass123' });
  return { app, token: res.body.token };
}

describe('GET /applications', () => {
  it('returns empty list for new user', async () => {
    const { app, token } = await setup();
    const res = await request(app).get('/applications').set('Authorization', `Bearer ${token}`);
    expect(res.status).toBe(200);
    expect(res.body).toEqual([]);
  });

  it('requires auth', async () => {
    const { app } = await setup();
    expect((await request(app).get('/applications')).status).toBe(401);
  });
});

describe('POST /applications', () => {
  let app, token;
  beforeEach(async () => {
    ({ app, token } = await setup());
  });

  it('creates application', async () => {
    const res = await request(app)
      .post('/applications')
      .set('Authorization', `Bearer ${token}`)
      .send({ company: 'Acme', role: 'Engineer', type: 'job' });
    expect(res.status).toBe(201);
    expect(res.body.company).toBe('Acme');
    expect(res.body.status).toBe('Applied');
  });

  it('rejects missing company', async () => {
    const res = await request(app)
      .post('/applications')
      .set('Authorization', `Bearer ${token}`)
      .send({ role: 'Engineer' });
    expect(res.status).toBe(400);
  });

  it('rejects invalid status', async () => {
    const res = await request(app)
      .post('/applications')
      .set('Authorization', `Bearer ${token}`)
      .send({ company: 'X', role: 'Y', status: 'Nope' });
    expect(res.status).toBe(400);
  });
});

describe('PATCH /applications/:id', () => {
  it('updates fields', async () => {
    const { app, token } = await setup();
    const created = await request(app)
      .post('/applications')
      .set('Authorization', `Bearer ${token}`)
      .send({ company: 'Acme', role: 'Engineer' });

    const res = await request(app)
      .patch(`/applications/${created.body.id}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ status: 'Interviewing' });
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('Interviewing');
  });
});
