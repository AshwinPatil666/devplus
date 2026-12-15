import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { getProjects, createProject, deleteProject, regenerateApiKey } from '../lib/api';
import { clearAuth, getUser } from '../lib/auth';

interface Project {
  id: string;
  name: string;
  apiKey: string;
  createdAt: string;
}

export default function Dashboard() {
  const [projects, setProjects] = useState<Project[]>([]);
  const [loading, setLoading] = useState(true);
  const [creating, setCreating] = useState(false);
  const [newProjectName, setNewProjectName] = useState('');
  const [error, setError] = useState('');
  const navigate = useNavigate();
  const user = getUser();

  useEffect(() => {
    loadProjects();
  }, []);

  const loadProjects = async () => {
    try {
      const data = await getProjects();
      setProjects(data.projects);
    } catch (err) {
      setError('Failed to load projects');
    } finally {
      setLoading(false);
    }
  };

  const handleCreateProject = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newProjectName.trim()) return;

    setCreating(true);
    setError('');

    try {
      await createProject(newProjectName);
      setNewProjectName('');
      await loadProjects();
    } catch (err: any) {
      setError(err.response?.data?.error || 'Failed to create project');
    } finally {
      setCreating(false);
    }
  };

  const handleDeleteProject = async (id: string) => {
    if (!confirm('Are you sure? This will delete all endpoints and metrics.')) return;

    try {
      await deleteProject(id);
      await loadProjects();
    } catch (err) {
      setError('Failed to delete project');
    }
  };

  const handleRegenerateKey = async (id: string) => {
    if (!confirm('Regenerate API key? The old key will stop working immediately.')) return;

    try {
      await regenerateApiKey(id);
      await loadProjects();
    } catch (err) {
      setError('Failed to regenerate key');
    }
  };

  const handleLogout = () => {
    clearAuth();
    navigate('/login');
  };

  const copyToClipboard = (text: string) => {
    navigator.clipboard.writeText(text);
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="text-gray-600">Loading...</div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Header */}
      <nav className="bg-white shadow-sm">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex justify-between h-16">
            <div className="flex items-center">
              <h1 className="text-xl font-bold text-gray-900">DevPulse</h1>
            </div>
            <div className="flex items-center space-x-4">
              <span className="text-sm text-gray-700">{user?.email}</span>
              <button
                onClick={handleLogout}
                className="text-sm text-gray-700 hover:text-gray-900"
              >
                Logout
              </button>
            </div>
          </div>
        </div>
      </nav>

      {/* Main Content */}
      <div className="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
        {/* Create Project Form */}
        <div className="bg-white shadow rounded-lg p-6 mb-6">
          <h2 className="text-lg font-medium text-gray-900 mb-4">
            Create New Project
          </h2>
          <form onSubmit={handleCreateProject} className="flex gap-4">
            <input
              type="text"
              placeholder="Project name (e.g., My API Monitor)"
              value={newProjectName}
              onChange={(e) => setNewProjectName(e.target.value)}
              className="flex-1 px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-indigo-500 focus:border-indigo-500"
            />
            <button
              type="submit"
              disabled={creating || !newProjectName.trim()}
              className="px-4 py-2 bg-indigo-600 text-white rounded-md hover:bg-indigo-700 disabled:opacity-50"
            >
              {creating ? 'Creating...' : 'Create Project'}
            </button>
          </form>
          {error && (
            <div className="mt-4 text-sm text-red-600">{error}</div>
          )}
        </div>

        {/* Projects List */}
        <div className="bg-white shadow rounded-lg p-6">
          <h2 className="text-lg font-medium text-gray-900 mb-4">
            Your Projects ({projects.length})
          </h2>

          {projects.length === 0 ? (
            <div className="text-center py-12">
              <p className="text-gray-500">
                No projects yet. Create your first project to get started!
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {projects.map((project) => (
                <div
                  key={project.id}
                  className="border border-gray-200 rounded-lg p-4"
                >
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <h3 className="text-lg font-medium text-gray-900">
                        {project.name}
                      </h3>
                      <p className="text-sm text-gray-500 mt-1">
                        Created {new Date(project.createdAt).toLocaleDateString()}
                      </p>
                      <div className="mt-3">
                        <label className="block text-sm font-medium text-gray-700 mb-1">
                          API Key
                        </label>
                        <div className="flex gap-2">
                          <code className="flex-1 px-3 py-2 bg-gray-100 rounded border border-gray-300 text-sm font-mono">
                            {project.apiKey}
                          </code>
                          <button
                            onClick={() => copyToClipboard(project.apiKey)}
                            className="px-3 py-2 bg-gray-200 text-gray-700 rounded hover:bg-gray-300 text-sm"
                          >
                            Copy
                          </button>
                        </div>
                      </div>
                    </div>
                    <div className="ml-4 flex flex-col gap-2">
                      <button
                        onClick={() => handleRegenerateKey(project.id)}
                        className="px-3 py-1 text-sm bg-yellow-100 text-yellow-800 rounded hover:bg-yellow-200"
                      >
                        Regenerate Key
                      </button>
                      <button
                        onClick={() => handleDeleteProject(project.id)}
                        className="px-3 py-1 text-sm bg-red-100 text-red-800 rounded hover:bg-red-200"
                      >
                        Delete
                      </button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* SDK Integration Guide */}
        {projects.length > 0 && (
          <div className="mt-6 bg-blue-50 border border-blue-200 rounded-lg p-6">
            <h3 className="text-lg font-medium text-blue-900 mb-2">
              🚀 Next Step: Integrate the SDK
            </h3>
            <p className="text-sm text-blue-800 mb-3">
              Use the API key to send metrics from your application:
            </p>
            <pre className="bg-white p-4 rounded border border-blue-300 text-sm overflow-x-auto">
              <code>{`// Node.js example
const DevPulse = require('devpulse-sdk');

const monitor = new DevPulse({
  apiKey: '${projects[0].apiKey}',
  endpoint: 'http://localhost:3000'
});

// Track API calls
monitor.track({
  endpoint: 'POST /api/users',
  latency: 250,
  statusCode: 200
});`}</code>
            </pre>
            <p className="text-xs text-blue-700 mt-2">
              Note: SDK implementation comes in Week 5-6
            </p>
          </div>
        )}
      </div>
    </div>
  );
}
