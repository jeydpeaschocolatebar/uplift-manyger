import { Router } from 'express';
import { requireAuth } from '../middleware/auth.js';

export function historyRouter(db) {
  const router = Router({ mergeParams: true });
  router.use(requireAuth);

  router.get('/', (req, res) => {
    const app = db
      .prepare('SELECT id FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.appId, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    const history = db
      .prepare(
        'SELECT * FROM application_history WHERE application_id = ? ORDER BY created_at DESC'
      )
      .all(req.params.appId);
    res.json(history);
  });

  router.post('/', (req, res) => {
    const { status, notes, follow_up_date } = req.body;
    if (!status) return res.status(400).json({ error: 'status required' });

    const app = db
      .prepare('SELECT id FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.appId, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    const updateAppAndInsertHistory = db.transaction(() => {
      db.prepare(
        `UPDATE applications SET status = ?, updated_at = ? WHERE id = ?`
      ).run(status, new Date().toISOString(), req.params.appId);

      const result = db
        .prepare(
          `INSERT INTO application_history (application_id, status, notes, follow_up_date)
           VALUES (?, ?, ?, ?)`
        )
        .run(req.params.appId, status, notes ?? null, follow_up_date ?? null);

      return db
        .prepare('SELECT * FROM application_history WHERE id = ?')
        .get(result.lastInsertRowid);
    });

    res.status(201).json(updateAppAndInsertHistory());
  });

  return router;
}
