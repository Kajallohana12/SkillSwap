const express = require('express');
const db = require('../config/db');
const authMiddleware = require('../middleware/auth');

const router = express.Router();

// GET /api/skills — list all skills (public)
router.get('/', async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT s.*, u.name AS user_name, u.title AS user_title
       FROM skills s
       JOIN users u ON s.user_id = u.id
       ORDER BY s.created_at DESC`
    );
    res.json(rows);
  } catch (err) {
    console.error('Get skills error:', err);
    res.status(500).json({ error: 'Failed to fetch skills' });
  }
});

// GET /api/skills/mine — list skills belonging to logged-in user
router.get('/mine', authMiddleware, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT s.*, u.name AS user_name, u.title AS user_title
       FROM skills s
       JOIN users u ON s.user_id = u.id
       WHERE s.user_id = ?
       ORDER BY s.created_at DESC`,
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    console.error('Get my skills error:', err);
    res.status(500).json({ error: 'Failed to fetch your skills' });
  }
});

// GET /api/skills/:id — single skill
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT s.*, u.name AS user_name, u.title AS user_title
       FROM skills s
       JOIN users u ON s.user_id = u.id
       WHERE s.id = ?`,
      [req.params.id]
    );
    if (rows.length === 0) return res.status(404).json({ error: 'Skill not found' });
    res.json(rows[0]);
  } catch (err) {
    console.error('Get skill error:', err);
    res.status(500).json({ error: 'Failed to fetch skill' });
  }
});

// POST /api/skills — create skill (auth required)
router.post('/', authMiddleware, async (req, res) => {
  const { name, description, experience, exchange } = req.body;
  if (!name) return res.status(400).json({ error: 'Skill name is required' });

  try {
    const [result] = await db.query(
      'INSERT INTO skills (user_id, name, description, experience, exchange) VALUES (?, ?, ?, ?, ?)',
      [req.user.id, name, description || '', experience || '', exchange || '']
    );

    const [rows] = await db.query(
      `SELECT s.*, u.name AS user_name FROM skills s JOIN users u ON s.user_id = u.id WHERE s.id = ?`,
      [result.insertId]
    );
    res.status(201).json(rows[0]);
  } catch (err) {
    console.error('Create skill error:', err);
    res.status(500).json({ error: 'Failed to create skill' });
  }
});

// PUT /api/skills/:id — update skill (auth, owner only)
router.put('/:id', authMiddleware, async (req, res) => {
  const { name, description, experience, exchange } = req.body;

  try {
    const [rows] = await db.query('SELECT * FROM skills WHERE id = ?', [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: 'Skill not found' });
    if (rows[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'You can only edit your own skills' });
    }

    await db.query(
      'UPDATE skills SET name = ?, description = ?, experience = ?, exchange = ? WHERE id = ?',
      [
        name || rows[0].name,
        description !== undefined ? description : rows[0].description,
        experience !== undefined ? experience : rows[0].experience,
        exchange !== undefined ? exchange : rows[0].exchange,
        req.params.id,
      ]
    );

    const [updated] = await db.query(
      `SELECT s.*, u.name AS user_name FROM skills s JOIN users u ON s.user_id = u.id WHERE s.id = ?`,
      [req.params.id]
    );
    res.json(updated[0]);
  } catch (err) {
    console.error('Update skill error:', err);
    res.status(500).json({ error: 'Failed to update skill' });
  }
});

// DELETE /api/skills/:id — delete skill (auth, owner only)
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM skills WHERE id = ?', [req.params.id]);
    if (rows.length === 0) return res.status(404).json({ error: 'Skill not found' });
    if (rows[0].user_id !== req.user.id) {
      return res.status(403).json({ error: 'You can only delete your own skills' });
    }

    await db.query('DELETE FROM skills WHERE id = ?', [req.params.id]);
    res.json({ message: 'Skill deleted successfully' });
  } catch (err) {
    console.error('Delete skill error:', err);
    res.status(500).json({ error: 'Failed to delete skill' });
  }
});

module.exports = router;
