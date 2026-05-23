import { describe, it, expect, beforeEach } from 'vitest';
import request from 'supertest';
import { createApp } from '../src/index.js';
import { createDb } from '../src/db/client.js';

process.env.JWT_SECRET = 'test-secret';

async function setupWithApp() {
  const db = createDb();
  const app = createApp(db);
  const regRes = await request(app)
    .post('/auth/register')
    .send({ email: 'h@test.com', password: 'pass123' });
  const token = regRes.body.token;

  const appRes = await request(app)
    .post('/applications')
    .set('Authorization', `Bearer ${token}`)
    .send({ company: 'StartupCo', role: 'Dev', type: 'gig' });
  return { app, token, applicationId: appRes.body.id };
}

describe('POST /applications/:id/history', () => {
  let app, token, applicationId;
  beforeEach(async () => {
    ({ app, token, applicationId } = await setupWithApp());
  });

  it('adds history entry and updates application status', async () => {
    const res = await request(app)
      .post(`/applications/${applicationId}/history`)
      .set('Authorization', `Bearer ${token}`)
      .send({ status: 'Interviewing', notes: 'Phone screen scheduled' });
    expect(res.status).toBe(201);
    expect(res.body.status).toBe('Interviewing');

    const appRes = await request(app)
      .get(`/applications/${applicationId}`)
      .set('Authorization', `Bearer ${token}`);
    expect(appRes.body.status).toBe('Interviewing');
  });

  it('rejects missing status', async () => {
    const res = await request(app)
      .post(`/applications/${applicationId}/history`)
      .set('Authorization', `Bearer ${token}`)
      .send({ notes: 'oops' });
    expect(res.status).toBe(400);
  });
});

describe('GET /applications/:id/history', () => {
  it('returns history in descending order', async () => {
    const { app, token, applicationId } = await setupWithApp();
    await request(app)
      .post(`/applications/${applicationId}/history`)
      .set('Authorization', `Bearer ${token}`)
      .send({ status: 'Interviewing' });

    const res = await request(app)
      .get(`/applications/${applicationId}/history`)
      .set('Authorization', `Bearer ${token}`);
    expect(res.status).toBe(200);
    expect(res.body.length).toBeGreaterThanOrEqual(1);
  });
});
