// Runs the API on http://localhost:8888 for local testing.
// Uses an in-memory store and a fake AI (MOCK_LLM) so no key is needed.
import http from "node:http";
import handler from "../netlify/functions/api.mjs";

const port = Number(process.env.PORT || 8888);
http
  .createServer(async (req, res) => {
    const chunks = [];
    for await (const c of req) chunks.push(c);
    const body = chunks.length ? Buffer.concat(chunks) : undefined;
    const request = new Request(`http://localhost:${port}${req.url}`, {
      method: req.method,
      headers: req.headers,
      body: ["GET", "HEAD"].includes(req.method) ? undefined : body,
    });
    const response = await handler(request, { ip: req.socket.remoteAddress });
    res.writeHead(response.status, Object.fromEntries(response.headers));
    res.end(Buffer.from(await response.arrayBuffer()));
  })
  .listen(port, () => console.log(`API on http://localhost:${port}/api`));
