const express = require('express');
const db = require('../config/db');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// GET /api/requests — list requests for logged-in user (sent or received)
router.get('/', authMiddleware, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT r.*,
              fu.name AS from_user_name,
              tu.name AS to_user_name
       FROM skill_requests r
       LEFT JOIN users fu ON r.from_user_id = fu.id
       LEFT JOIN users tu ON r.to_user_id = tu.id
       WHERE r.from_user_id = ? OR r.to_user_id = ?
       ORDER BY r.created_at DESC`,
      [req.user.id, req.user.id]
    );
    res.json(rows);
  } catch (err) {
    console.error('Get requests error:', err);
    res.status(500).json({ error: 'Failed to fetch requests' });
  }
});

// GET /api/requests/:id — single request
router.get('/:id', authMiddleware, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT r.*,
              fu.name AS from_user_name,
              tu.name AS to_user_name
       FROM skill_requests r
       LEFT JOIN users fu ON r.from_user_id = fu.id
       LEFT JOIN users tu ON r.to_user_id = tu.id
       WHERE r.id = ?`,
      [req.params.id]
    );
    if (rows.length === 0) return res.status(404).json({ error: 'Request not found' });

    const request = rows[0];
    if (request.from_user_id !== req.user.id && request.to_user_id !== req.user.id) {
      return res.status(403).json({ error: 'Access denied' });
    }
    res.json(request);
  } catch (err) {
    console.error('Get request error:', err);
    res.status(500).json({ error: 'Failed to fetch request' });
  }
});

// POST /api/requests — create exchange request (auth required)
router.post('/', authMiddleware, async (req, res) => {
  const { toUserId, offeredSkill, requestedSkill } = req.body;

  if (!offeredSkill || !requestedSkill) {
    return res.status(400).json({ error: 'offeredSkill and requestedSkill are required' });
  }

  try {
    const [result] = await db.query(
      'INSERT INTO skill_requests (from_user_id, to_user_id, offered_skill, requested_skill) VALUES (?, ?, ?, ?)',
      [req.user.id, toUserId || null, offeredSkill, requestedSkill]
    );

    const [rows] = await db.query(
      `SELECT r.*, fu.name AS from_user_name, tu.name AS to_user_name
       FROM skill_requests r
       LEFT JOIN users fu ON r.from_user_id = fu.id
       LEFT JOIN users tu ON r.to_user_id = tu.id
       WHERE r.id = ?`,
      [result.insertId]
    );
    res.status(201).json(rows[0]);
  } catch (err) {
    console.error('Create request error:', err);
    res.status(500).json({ error: 'Failed to create request' });
  }
});

// PUT /api/requests/:id — update status (auth)
router.put('/:id', authMiddleware, async (req, res) => {
  const { status } = req.body;
  const validStatuses = ['pending', 'accepted', 'rejected'];

  if (!status || !validStatuses.includes(status)) {
    return res.status(400).json({ error: 'Status must be pending, accepted, or rejected' });
  }

  try {
    const [rows] = await db.query('SELECT * FROM skill_requests WHERE id = ?', [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: 'Request not found' });

    const request = rows[0];
    if (request.from_user_id !== req.user.id && request.to_user_id !== req.user.id) {
      return res.status(403).json({ error: 'Access denied' });
    }

    await db.query('UPDATE skill_requests SET status = ? WHERE id = ?', [status, req.params.id]);

    const [updated] = await db.query(
      `SELECT r.*, fu.name AS from_user_name, tu.name AS to_user_name
       FROM skill_requests r
       LEFT JOIN users fu ON r.from_user_id = fu.id
       LEFT JOIN users tu ON r.to_user_id = tu.id
       WHERE r.id = ?`,
      [req.params.id]
    );
    res.json(updated[0]);
  } catch (err) {
    console.error('Update request error:', err);
    res.status(500).json({ error: 'Failed to update request' });
  }
});

// DELETE /api/requests/:id — cancel/delete request (auth)
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM skill_requests WHERE id = ?', [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: 'Request not found' });

    if (rows[0].from_user_id !== req.user.id) {
      return res.status(403).json({ error: 'Only the sender can delete a request' });
    }

    await db.query('DELETE FROM skill_requests WHERE id = ?', [req.params.id]);
    res.json({ message: 'Request deleted successfully' });
  } catch (err) {
    console.error('Delete request error:', err);
    res.status(500).json({ error: 'Failed to delete request' });
  }
});

module.exports = router;
