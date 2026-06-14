const jsonServer = require('json-server');

const server = jsonServer.create();
const router = jsonServer.router('db.json');
const middlewares = jsonServer.defaults();

server.use(middlewares);
server.use(jsonServer.bodyParser);

// Inject timestamps on write operations.
server.use((req, res, next) => {
  const now = new Date().toISOString();
  if (req.method === 'POST') {
    req.body.createdAt = req.body.createdAt || now;
    req.body.updatedAt = now;
  }
  if (req.method === 'PUT' || req.method === 'PATCH') {
    req.body.updatedAt = now;
  }
  next();
});

server.use(router);

const PORT = 3000;
server.listen(PORT, () => {
  console.log(`Mock API running at http://localhost:${PORT}`);
  console.log('Endpoints:');
  console.log(`  GET    http://localhost:${PORT}/notes`);
  console.log(`  GET    http://localhost:${PORT}/notes/:id`);
  console.log(`  POST   http://localhost:${PORT}/notes`);
  console.log(`  PUT    http://localhost:${PORT}/notes/:id`);
  console.log(`  DELETE http://localhost:${PORT}/notes/:id`);
});
