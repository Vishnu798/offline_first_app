# Mock API — JSON Server

A lightweight REST API for the offline-first notes Flutter app.

## Requirements

- Node.js ≥ 16

## Start the server

```bash
cd mock_api
npm install
npm start        # or: node server.js
```

The API runs at **http://localhost:3000**.

## Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | /notes | List all notes |
| GET | /notes/:id | Get a single note |
| POST | /notes | Create a note |
| PUT | /notes/:id | Replace a note |
| DELETE | /notes/:id | Delete a note |

## Note schema

```json
{
  "id": "uuid-string",
  "title": "string",
  "body": "string",
  "createdAt": "2024-01-01T00:00:00.000Z",
  "updatedAt": "2024-01-01T00:00:00.000Z"
}
```

`createdAt` and `updatedAt` are injected/overwritten automatically by the
server middleware — you do not need to provide them in POST/PUT bodies
(though the Flutter app sends them for round-trip accuracy).

## Simulating a conflict

1. Run the app, create a note, and let it sync (badge turns green).
2. Turn off Wi-Fi on the device/simulator.
3. Edit the note in the app (badge turns amber).
4. From your terminal, edit the same note on the server:

```bash
curl -X PUT http://localhost:3000/notes/<NOTE_ID> \
  -H "Content-Type: application/json" \
  -d '{"title": "Server edit", "body": "Changed on server"}'
```

5. Turn Wi-Fi back on — the app syncs and detects the conflict (badge turns red).
6. Tap the note → tap **Resolve** → choose which version to keep.

## Resetting data

Delete `db.json` contents and replace with `{ "notes": [] }`, then restart the server.
