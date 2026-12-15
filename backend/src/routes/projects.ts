import { Router, Response } from 'express';
import { Pool } from 'pg';
import { randomBytes } from 'crypto';
import { AuthRequest } from '../middleware/auth';

const router = Router();

interface CreateProjectBody {
  name: string;
}

// Generate a secure API key
const generateApiKey = (): string => {
  // Format: dp_live_<32-char-hex>
  const randomHex = randomBytes(16).toString('hex');
  return `dp_live_${randomHex}`;
};

export const createProjectsRouter = (pool: Pool) => {
  // POST /projects - Create a new project
  router.post('/', async (req: AuthRequest, res: Response) => {
    const { name } = req.body as CreateProjectBody;
    const userId = req.userId;

    // Validation
    if (!name || name.trim().length === 0) {
      return res.status(400).json({ error: 'Project name is required' });
    }

    if (name.length > 100) {
      return res.status(400).json({ error: 'Project name must be less than 100 characters' });
    }

    try {
      // Generate unique API key
      const apiKey = generateApiKey();

      // Insert project
      const result = await pool.query(
        `INSERT INTO projects (user_id, name, api_key) 
         VALUES ($1, $2, $3) 
         RETURNING id, name, api_key, created_at`,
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

  // GET /projects - List all user's projects
  router.get('/', async (req: AuthRequest, res: Response) => {
    const userId = req.userId;

    try {
      const result = await pool.query(
        `SELECT id, name, api_key, created_at 
         FROM projects 
         WHERE user_id = $1 
         ORDER BY created_at DESC`,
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

  // GET /projects/:id - Get single project
  router.get('/:id', async (req: AuthRequest, res: Response) => {
    const { id } = req.params;
    const userId = req.userId;

    try {
      const result = await pool.query(
        `SELECT id, name, api_key, created_at 
         FROM projects 
         WHERE id = $1 AND user_id = $2`,
        [id, userId]
      );

      if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Project not found' });
      }

      const project = result.rows[0];

      res.json({
        project: {
          id: project.id,
          name: project.name,
          apiKey: project.api_key,
          createdAt: project.created_at,
        },
      });
    } catch (error) {
      console.error('Get project error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  // PUT /projects/:id - Update project name
  router.put('/:id', async (req: AuthRequest, res: Response) => {
    const { id } = req.params;
    const { name } = req.body as CreateProjectBody;
    const userId = req.userId;

    // Validation
    if (!name || name.trim().length === 0) {
      return res.status(400).json({ error: 'Project name is required' });
    }

    if (name.length > 100) {
      return res.status(400).json({ error: 'Project name must be less than 100 characters' });
    }

    try {
      const result = await pool.query(
        `UPDATE projects 
         SET name = $1 
         WHERE id = $2 AND user_id = $3 
         RETURNING id, name, api_key, created_at`,
        [name.trim(), id, userId]
      );

      if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Project not found' });
      }

      const project = result.rows[0];

      res.json({
        message: 'Project updated successfully',
        project: {
          id: project.id,
          name: project.name,
          apiKey: project.api_key,
          createdAt: project.created_at,
        },
      });
    } catch (error) {
      console.error('Update project error:', error);
      res.status(500).json({ error: 'Internal server error' });
    }
  });

  // DELETE /projects/:id - Delete project
  router.delete('/:id', async (req: AuthRequest, res: Response) => {
    const { id } = req.params;
    const userId = req.userId;

    try {
      const result = await pool.query(
        `DELETE FROM projects 
         WHERE id = $1 AND user_id = $2 
         RETURNING id`,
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

  // POST /projects/:id/regenerate-key - Regenerate API key
  router.post('/:id/regenerate-key', async (req: AuthRequest, res: Response) => {
    const { id } = req.params;
    const userId = req.userId;

    try {
      // Generate new API key
      const newApiKey = generateApiKey();

      const result = await pool.query(
        `UPDATE projects 
         SET api_key = $1 
         WHERE id = $2 AND user_id = $3 
         RETURNING id, name, api_key, created_at`,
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
