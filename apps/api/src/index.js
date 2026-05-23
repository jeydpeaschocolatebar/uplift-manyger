import 'dotenv/config';
import express from 'express';
import cors from 'cors';
import { getDb } from './db/client.js';
import { authRouter } from './routes/auth.js';
import { applicationsRouter } from './routes/applications.js';
import { historyRouter } from './routes/history.js';
import { contactsRouter, deleteContactRouter } from './routes/contacts.js';

export function createApp(db) {
  const app = express();
  app.use(cors());
  app.use(express.json());

  app.use('/auth', authRouter(db));
  app.use('/applications', applicationsRouter(db));
  app.use('/applications/:appId/history', historyRouter(db));
  app.use('/applications/:appId/contacts', contactsRouter(db));
  app.use('/contacts', deleteContactRouter(db));

  app.get('/health', (_req, res) => res.json({ ok: true }));

  return app;
}

if (process.env.NODE_ENV !== 'test') {
  const db = getDb();
  const app = createApp(db);
  const port = process.env.PORT || 3000;
  app.listen(port, () => console.info(`UpLift Manyger API running on :${port}`));
}
