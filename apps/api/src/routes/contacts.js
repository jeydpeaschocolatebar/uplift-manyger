import { Router } from 'express';
import { requireAuth } from '../middleware/auth.js';

export function contactsRouter(db) {
  const router = Router({ mergeParams: true });
  router.use(requireAuth);

  router.get('/', (req, res) => {
    const app = db
      .prepare('SELECT id FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.appId, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    res.json(
      db
        .prepare('SELECT * FROM contacts WHERE application_id = ? ORDER BY created_at ASC')
        .all(req.params.appId)
    );
  });

  router.post('/', (req, res) => {
    const { name, email, role } = req.body;
    if (!name) return res.status(400).json({ error: 'name required' });

    const app = db
      .prepare('SELECT id FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.appId, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    const result = db
      .prepare(
        'INSERT INTO contacts (application_id, name, email, role) VALUES (?, ?, ?, ?)'
      )
      .run(req.params.appId, name, email ?? null, role ?? null);

    res.status(201).json(
      db.prepare('SELECT * FROM contacts WHERE id = ?').get(result.lastInsertRowid)
    );
  });

  return router;
}

export function deleteContactRouter(db) {
  const router = Router();
  router.use(requireAuth);

  router.delete('/:id', (req, res) => {
    const contact = db
      .prepare(
        `SELECT c.id FROM contacts c
         JOIN applications a ON a.id = c.application_id
         WHERE c.id = ? AND a.user_id = ?`
      )
      .get(req.params.id, req.user.sub);
    if (!contact) return res.status(404).json({ error: 'not found' });

    db.prepare('DELETE FROM contacts WHERE id = ?').run(req.params.id);
    res.status(204).end();
  });

  return router;
}
