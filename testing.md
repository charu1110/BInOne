# Testing

## With real users
- **Owner 1 (insurance agent):** release build installed on his phone through Firebase App Distribution (14 Nov 2026); every version before it tried with him on a Samsung Galaxy A34. His feedback and the changes it led to are in [feedback.md](feedback.md).
- Access is **invite-only**: each new agent is approved by us before they can see anything.

## Automated tests
| What | Count | Run |
|---|---|---|
| App tests (rules, screens, flows) | 315 | `flutter test` |
| Database security rules (agent A can't see agent B's data, signed-out denied, bad data refused, invite-only) | 18 | `cd firestore-tests; npm test` |
| AI scan server (sign-in, limits, approval, reading) | 19 | `cd scan-server; npm test` |

`flutter analyze` reports no issues.

## Privacy and safety
- Each agent's data is locked to them by Firestore security rules, not only in the app.
- PAN and Aadhaar are optional and always masked.
- App lock (fingerprint / screen lock), data export, and delete-my-account.
- AI scanning: approved agents only, daily caps, the uploaded file is deleted right after reading, and the API key lives only on the server.
