# VS Code Copilot: Gemini fails with "missing a thought_signature"

Date: 2026-11-23. Copilot agent version in the log: 1.0.111-0.

## Symptom

In VS Code Copilot chat (agent mode), with the model `customendpoint/google-custom/gemini-4-carbon`, every request that uses a tool fails after 5 retries:

```text
Failed to get response from the AI model; retried 5 times ...
Last error: 502 Request Failed: 400 [{ "error": { "code": 400,
"message": "Function call is missing a thought_signature in functionCall parts. ...
function call default_api:view , position 3. ...", "status": "INVALID_ARGUMENT" } }]
```

The first request in a chat works. The model asks to run tools (`view`, `bash`), the tools run, and the next request fails. The tool name in the message changes (`view`, `bash`) but the error is the same.

## Root cause

When a Gemini model is thinking and calls a tool, Google attaches a `thought_signature` to that tool call. On the next request the client must send the signature back with the tool call, otherwise Google rejects the request with 400. See https://aistudio.google.com/docs/thought-signatures.

The model was set up as a generic custom endpoint (`vendor: "customendpoint"`) pointing at Google's OpenAI-compatible URL `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions`. Copilot's generic custom endpoint adapter does not keep the signature, so the second request has tool calls without signatures. Retrying sends the same history, so it can't succeed, and a chat that has hit this error can't recover.

The built-in Gemini provider (`vendor: "gemini"`) keeps the signatures.

## Evidence

Copilot keeps one log per chat at `~/.copilot/session-state/<session-id>/events.jsonl`. The model is in the `session.start` line (`selectedModel`). Comparing chats:

| Model id | Provider | Tool calls | Signature errors |
| --- | --- | --- | --- |
| `customendpoint/google-custom/gemini-4-carbon` (Nov 23) | custom endpoint | 6 | yes, every second request |
| `customendpoint/Google Argon/gemini-4-argon` (Nov 5) | custom endpoint | 7 | yes |
| `gemini/Google/models/gemini-4-neon` (Nov 23) | built-in Gemini | 29 | none |
| `gemini/Google/models/gemini-4-argon` (Oct 14) | built-in Gemini | 44 | none |

One older built-in chat (`gemini/Gemini/models/gemini-3.1-pro-preview`, Oct 13) also had this error, so an older Copilot version or that preview model had the same problem. Recent built-in chats don't.

Command used to compare chats:

```bash
cd ~/.copilot/session-state; for f in */events.jsonl; do m=$(grep -o '"selectedModel":"[^"]*"' "$f" | head -1); e=$(grep -c 'thought_signature' "$f"); t=$(grep -c '"type":"tool.execution_complete"' "$f"); echo "$(stat -f %Sm -t '%m-%d %H:%M' "$f") $m sigErr=$e tools=$t"; done | sort
```

## Fix

Use the built-in Gemini provider instead of the custom endpoint. Both files are in `~/Library/Application Support/Code/User/`.

1. Back up both files:

```bash
cd ~/Library/Application\ Support/Code/User && ts=$(date +%Y%m%dT%H%M%S) && cp chatLanguageModels.json chatLanguageModels.json.bak.$ts && cp settings.json settings.json.bak.$ts
```

2. In `chatLanguageModels.json`, add the models to the entry with `"vendor": "gemini"` (named "Google" here). That entry already has a Google AI Studio API key.

```json
{
	"name": "Google",
	"vendor": "gemini",
	"apiKey": "<your Google AI Studio key>",
	"models": [
		"gemini-4-argon",
		"gemini-4-carbon",
		"gemini-4-neon"
	]
}
```

3. In `settings.json`, point the default model at the built-in provider:

```json
"chat.defaultModel": "gemini/Google/models/gemini-4-carbon",
```

The thinking level for that id was already set in the "Copilot" entry of `chatLanguageModels.json` (`"gemini/Google/models/gemini-4-carbon": { "thinkingLevel": "high" }`). Add it there if it's missing.

4. Start a new chat in VS Code and pick **Google → Gemini 4 Carbon**. If the model is not in the picker, reload the window (Command Palette → "Developer: Reload Window").

The old `google-custom` entry (`vendor: "customendpoint"`) is still in `chatLanguageModels.json`. Don't use it for Gemini thinking models with tools. You can delete it.

## Check that it worked

In the new chat, ask for something that needs at least two rounds of tool calls (for example, "read docs/README.md and then the first file it links to"). It should finish without the 400 error. To check the log, find the newest chat and count the errors:

```bash
f=$(ls -t ~/.copilot/session-state/*/events.jsonl | head -1); grep -o '"selectedModel":"[^"]*"' "$f" | head -1; grep -c 'thought_signature' "$f"
```

The model should start with `gemini/` and the count should be 0.

## Undo

Restore the backups made on 2026-11-23:

```bash
cd ~/Library/Application\ Support/Code/User && cp chatLanguageModels.json.bak.20261123T121238 chatLanguageModels.json && cp settings.json.bak.20261123T121238 settings.json
```

## Status

The config change was made on 2026-11-23. It hasn't been tested in a new VS Code chat yet.
