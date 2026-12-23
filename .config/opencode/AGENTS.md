## Secrets

Never print secret values: tool output is stored in the session transcript and
sent to the model provider. Config and env files often hold them inline
(`~/.zshenv.local`, `~/.config/opencode/service.json`, `.env`, decrypted SOPS).

- Search them with `grep -l` or `grep -c`, or list only the keys or variable
  names (`jq 'keys'`, `sed -nE 's/^(export )?([A-Z_]+)=.*/\2/p'`). Don't print
  matching lines and mask them afterwards: the pattern will miss a format.
- Pass a secret between commands on stdin, not in arguments or through a
  temporary file, and compare secrets by hash.
- If one is printed anyway, say so and offer to rotate it.

## Notifying me on Matrix

When the `matrix-agent` MCP is available, I want to hear from you there if I am
not watching the chat. Subagents don't do this; they report to their parent.

- You need something from me, or you finished a piece of work: schedule a prompt
  in 10 minutes (`schedule_create`). When it arrives and I have not written in
  the session since, send me the question or a summary of the work, following the
  `matrix-remote` skill. If I have written, do nothing. Keep one such prompt
  pending at most.
- I asked you to report there, or said I am leaving: write there right away.
- Short exchanges with nothing to decide need no message.

<!-- context7 -->
Use Context7 MCP to fetch current documentation whenever the user asks about a library, framework, SDK, API, CLI tool, or cloud service — even well-known ones like React, Next.js, Prisma, Express, Tailwind, Django, or Spring Boot. This includes API syntax, configuration, version migration, library-specific debugging, setup instructions, and CLI tool usage. Use even when you think you know the answer — your training data may not reflect recent changes. Prefer this over web search for library docs.

Do not use for: refactoring, writing scripts from scratch, debugging business logic, code review, or general programming concepts.

## Steps

1. Always start with `resolve-library-id` using the library name and what to look up in the library's documentation, unless the user provides an exact library ID in `/org/project` format
2. Pick the best match (ID format: `/org/project`) by: exact name match, description relevance, code snippet count, source reputation (High/Medium preferred), and benchmark score (higher is better). If results don't look right, try alternate names or queries (e.g., "next.js" not "nextjs", or rephrase the question). Use version-specific IDs when the user mentions a version
3. `query-docs` with the selected library ID and what to look up in the library's documentation (not single words), scoped to a single concept. If the question spans multiple distinct concepts (e.g. routing and auth and caching), make a separate `query-docs` call per concept with the same library ID, unless the question is about how the concepts interact — combined queries dilute ranking and return shallow results for each topic
4. Answer using the fetched docs
<!-- context7 -->
