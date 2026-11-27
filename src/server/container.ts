import fs from "fs";
import path from "path";
import { startServer } from "./server";
import { Helper } from "./utils/helper";

async function main() {
  const dataPath = path.resolve(process.env.DATA_FILE || "/app/data.json");
  const port = Number(process.env.PORT || 3000);
  const host = process.env.HOST || "0.0.0.0";

  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error("PORT must be an integer between 1 and 65535");
  }

  const json = JSON.parse(fs.readFileSync(dataPath, "utf8"));
  if (!json || typeof json !== "object" || Array.isArray(json)) {
    throw new Error("The data file must contain a JSON object");
  }

  Helper.setJSONObject(json);
  await startServer(port, host);

  const shutdown = () => {
    const server = Helper.getServer;
    server.close(() => process.exit(0));
    setTimeout(() => process.exit(1), 10000).unref();
  };
  process.on("SIGTERM", shutdown);
  process.on("SIGINT", shutdown);
}

main().catch((error: unknown) => {
  console.error(error);
  process.exit(1);
});
