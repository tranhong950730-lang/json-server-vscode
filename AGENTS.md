# AGENTS.md

## Project overview

This is a VS Code extension that starts an Express server for the active JSON file. Keep the VS Code integration (`src/extension.ts`, `src/extension/`) separate from the HTTP server and route logic (`src/server/`).

- The extension is activated with `onStartupFinished` and bundles `src/extension.ts` to `dist/extension.js`.
- `package.json` is the source of extension metadata and npm scripts.
- `README.md` describes the user-facing setup and status-bar workflow.
- Static EJS views and public assets are copied to `dist/views` and `dist/public` by webpack.

## Build and validation

Run commands from the repository root:

- `npm run compile` - build the extension with webpack.
- `npm run watch` - rebuild the extension continuously.
- `npm run lint` - lint `src/**/*.ts`.
- `npm run compile-tests` - compile tests to `out/`.
- `npm test` - run the VS Code extension test suite (prefer after compiling and linting).
- `npm start` - run the standalone server entry with Nodemon.

For a narrow change, run the smallest relevant check first: lint or compile, then `npm test` for route or extension behavior.

## Architecture and state

- `src/extension.ts` owns activation and registers `json-server.runServer` and `json-server.stopServer`.
- `src/extension/Commands.ts` coordinates active documents, JSON parsing, server start/stop, status bar updates, and user dialogs.
- `src/extension/FileWatcher.ts` watches JSON files for live updates.
- `src/server/server.ts` owns Express app creation, the ephemeral listening port, and HTTP server shutdown.
- `src/server/createRoutes.ts` composes the landing page, `/api/*` GET routes, and top-level POST routes.
- `src/server/utils/helper.ts` stores the current JSON object and derived URL keys as module-level static state.
- Route helpers generate paths from top-level JSON keys; trim leading and trailing `/` before registering and rendering routes.

## Implementation conventions

- Preserve strict TypeScript settings (`Node16` modules, `ES2022`, strict checking) in `tsconfig.json`.
- Keep `vscode` APIs in `src/extension/`; HTTP/router modules should remain usable outside VS Code.
- Use Express `Router` composition and `res.json(...)` for JSON endpoints.
- Preserve slash-separated top-level keys in routes, for example `auth/validate-token` as `/api/auth/validate-token` and `/auth/validate-token`.
- Use the existing `Helper.setJSONObject(...)` flow before generating routes after JSON state changes.
- Register static assets and view paths in `server.ts` as paths relative to the bundled `__dirname` layout.

## Change cautions

- Server, `PORT`, and JSON state are currently process/module globals; do not assume multiple simultaneous servers or independent JSON documents.
- Routes are built from `Helper` state when Express routes are initialized. Replacing JSON state does not automatically recreate an already-running router.
- Server startup is on port `0`; preserve the behavior of resolving the actual bound port rather than changing it to a fixed port.
- Check initialization and close/error paths before changing `startServer`, `stopServerConnections`, or `Helper` state.
- PUT, PATCH, and DELETE helper modules exist but are incomplete and are not mounted by `createRoutes.ts`. Do not document or expose those methods as implemented.
- `src/server/swagger.ts` is not currently mounted by the Express app.
- File watching and server commands hold separate `Commands` instances, and the watcher currently compares URI strings. Preserve or repair URI matching carefully rather than assuming shared instance state.

## Tests

- `src/test/extension.test.ts` contains the VS Code/Mocha suite and an HTTP integration test.
- Add focused route tests for slash-separated keys and JSON response behavior.
- Use an ephemeral loopback server in tests and close it in `finally` blocks.
