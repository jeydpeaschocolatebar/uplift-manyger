import { Router } from 'express';
import { requireAuth } from '../middleware/auth.js';

const VALID_STATUSES = ['Applied', 'Interviewing', 'Offer Received', 'Rejected', 'Ghosted', 'Withdrawn'];
const VALID_TYPES = ['job', 'gig'];

export function applicationsRouter(db) {
  const router = Router();
  router.use(requireAuth);

  router.get('/', (req, res) => {
    const rows = db
      .prepare(
        `SELECT a.*,
          (SELECT ah.status FROM application_history ah
           WHERE ah.application_id = a.id
           ORDER BY ah.created_at DESC LIMIT 1) AS latest_status
         FROM applications a
         WHERE a.user_id = ?
         ORDER BY a.updated_at DESC`
      )
      .all(req.user.sub);
    res.json(rows);
  });

  router.post('/', (req, res) => {
    const { company, role, status = 'Applied', type = 'job', resume_version, notes } = req.body;
    if (!company || !role) {
      return res.status(400).json({ error: 'company and role required' });
    }
    if (!VALID_STATUSES.includes(status)) {
      return res.status(400).json({ error: `status must be one of: ${VALID_STATUSES.join(', ')}` });
    }
    if (!VALID_TYPES.includes(type)) {
      return res.status(400).json({ error: `type must be one of: ${VALID_TYPES.join(', ')}` });
    }
    const result = db
      .prepare(
        `INSERT INTO applications (user_id, company, role, status, type, resume_version, notes)
         VALUES (?, ?, ?, ?, ?, ?, ?)`
      )
      .run(req.user.sub, company, role, status, type, resume_version ?? null, notes ?? null);

    db.prepare(
      `INSERT INTO application_history (application_id, status, notes) VALUES (?, ?, ?)`
    ).run(result.lastInsertRowid, status, 'Application created');

    const app = db
      .prepare('SELECT * FROM applications WHERE id = ?')
      .get(result.lastInsertRowid);
    res.status(201).json(app);
  });

  router.get('/:id', (req, res) => {
    const app = db
      .prepare('SELECT * FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.id, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    const contacts = db
      .prepare('SELECT * FROM contacts WHERE application_id = ? ORDER BY created_at ASC')
      .all(req.params.id);
    res.json({ ...app, contacts });
  });

  router.patch('/:id', (req, res) => {
    const app = db
      .prepare('SELECT * FROM applications WHERE id = ? AND user_id = ?')
      .get(req.params.id, req.user.sub);
    if (!app) return res.status(404).json({ error: 'not found' });

    const { company, role, status, type, resume_version, notes } = req.body;
    if (status && !VALID_STATUSES.includes(status)) {
      return res.status(400).json({ error: `status must be one of: ${VALID_STATUSES.join(', ')}` });
    }
    if (type && !VALID_TYPES.includes(type)) {
      return res.status(400).json({ error: `type must be one of: ${VALID_TYPES.join(', ')}` });
    }

    const updated = {
      company: company ?? app.company,
      role: role ?? app.role,
      status: status ?? app.status,
      type: type ?? app.type,
      resume_version: resume_version !== undefined ? resume_version : app.resume_version,
      notes: notes !== undefined ? notes : app.notes,
      updated_at: new Date().toISOString(),
    };

    db.prepare(
      `UPDATE applications SET company=?, role=?, status=?, type=?, resume_version=?, notes=?, updated_at=?
       WHERE id=?`
    ).run(
      updated.company, updated.role, updated.status, updated.type,
      updated.resume_version, updated.notes, updated.updated_at, req.params.id
    );

    res.json(db.prepare('SELECT * FROM applications WHERE id = ?').get(req.params.id));
  });

  return router;
}
