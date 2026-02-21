#!/usr/bin/env node
import { createServer } from "node:http";
const MOCK_SHA = process.env.MOCK_GIT_SHA || "0000000000000000000000000000000000000000";
const PORT = Number(process.env.MOCK_IDENTITY_PORT || "3848");
const BODY = JSON.stringify({
  git_sha: MOCK_SHA,
  build_time_utc: new Date().toISOString(),
  instance_id: "mock",
  config_fingerprint: "mock",
});
const server = createServer((req, res) => {
  if ((req.url || "/").startsWith("/identity")) {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(BODY);
  } else {
    res.writeHead(404);
    res.end("Not Found");
  }
});
server.listen(PORT, "127.0.0.1", () => {
  console.log(`mock-identity: http://127.0.0.1:${PORT}/identity git_sha=${MOCK_SHA}`);
});
