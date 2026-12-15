const express = require('express');
const { randomBytes } = require('crypto');

const generateApiKey = () => {
  const randomHex = randomBytes(16).toString('hex');
  return `dp_live_${randomHex}`;
};

const createProjectsRouter = (pool) => {
  const router = express.Router();

  // POST /projects
  router.post('/', async (req, res) => {
    const { name } = req.body;
    const userId = req.userId;

    if (!name || name.trim().length === 0) {
      return res.status(400).json({ error: 'Project name is required' });
    }

    if (name.length > 100) {
      return res.status(400).json({ error: 'Project name must be less than 100 characters' });
    }

    try {
      const apiKey = generateApiKey();

      const result = await pool.query(
        'INSERT INTO projects (user_id, name, api_key) VALUES ($1, $2, $3) RETURNING id, name, api_key, created_at',
        [userId, name.trim(), apiKey]
      );

      const project = result.rows[0];

      res.status(201).json({
        message: 'Project created successfully',
        project: {
          id: project.id,
          name: project.name,
          apiKey: project.api_key,
          createdAt: project.created_at,
        },
      });
    } catch (error) {
      console.error('Create project error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  // GET /projects
  router.get('/', async (req, res) => {
    const userId = req.userId;

    try {
      const result = await pool.query(
        'SELECT id, name, api_key, created_at FROM projects WHERE user_id = $1 ORDER BY created_at DESC',
        [userId]
      );

      res.json({
        projects: result.rows.map(p => ({
          id: p.id,
          name: p.name,
          apiKey: p.api_key,
          createdAt: p.created_at,
        })),
        count: result.rows.length,
      });
    } catch (error) {
      console.error('List projects error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  // DELETE /projects/:id
  router.delete('/:id', async (req, res) => {
    const { id } = req.params;
    const userId = req.userId;

    try {
      const result = await pool.query(
        'DELETE FROM projects WHERE id = $1 AND user_id = $2 RETURNING id',
        [id, userId]
      );

      if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Project not found' });
      }

      res.json({
        message: 'Project deleted successfully',
        projectId: result.rows[0].id,
      });
    } catch (error) {
      console.error('Delete project error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  // POST /projects/:id/regenerate-key
  router.post('/:id/regenerate-key', async (req, res) => {
    const { id } = req.params;
    const userId = req.userId;

    try {
      const newApiKey = generateApiKey();

      const result = await pool.query(
        'UPDATE projects SET api_key = $1 WHERE id = $2 AND user_id = $3 RETURNING id, name, api_key, created_at',
        [newApiKey, id, userId]
      );

      if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Project not found' });
      }

      const project = result.rows[0];

      res.json({
        message: 'API key regenerated successfully',
        project: {
          id: project.id,
          name: project.name,
          apiKey: project.api_key,
          createdAt: project.created_at,
        },
      });
    } catch (error) {
      console.error('Regenerate key error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  return router;
};

module.exports = createProjectsRouter;
