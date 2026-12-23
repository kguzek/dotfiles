---
name: matrix-remote
description: Message Konrad on Matrix from a local OpenCode session and let them steer that session from their phone. Use when they ask to control or continue a session over Matrix ('steruj przez matrixa', 'pisz mi na matrixie', 'idę, będę na telefonie'), when a message from them arrives from Matrix, or when the notification rule in AGENTS.md says to notify them.
---

# Matrix remote

Konrad reads and writes a private encrypted chat with the bot `@agent:guzek.uk`.
Use the `matrix-agent` MCP (`send_message`, `read_messages`,
`wait_for_messages`), never the personal `matrix` MCP for this.

- Room: `!bIdOwB3JuBcFCDB0lqJtahgcOwz8msh2w1t9t_zZwJk`
- Every agent with the token shares the chat. Start each message with
  `🤖 [<session title>]`, the exact title of this OpenCode session:
  `(await tools.opencode.session.read({ sessionID, limit: 1 })).session.title`.
  Replies are matched by it. Never show a session ID.
- Before the first message, check that the title says what the session actually
  does. If not, rename it to something short and specific
  (`tools.opencode.session.rename`). Later, rename only when the topic clearly
  changes: replies to messages sent under the old title no longer arrive.

- Keep it short, in Polish, readable on a phone: what happened, then what you
  need. Never send secrets, and no customer or company data beyond what the
  summary needs.

## Remote control

1. Check `tools.automation.list({})` for an active automation named
   `matrix-router`. There is one for the whole Mac, not one per session. If it is
   missing, create it:

   ```js
   const code = await Bun.file("/Users/konrad/.config/opencode/skills/matrix-remote/router.js").text();
   await tools.automation.create({
     name: "matrix-router",
     trigger: { type: "every", every: "1 minute" },
     action: { type: "code", code, args: {
       room: "!bIdOwB3JuBcFCDB0lqJtahgcOwz8msh2w1t9t_zZwJk",
       user: "@konrad:guzek.uk",
     } },
     timeout: "3 minutes",
     // Without this the first run starts the clock a minute late and drops early replies.
     state: { t: new Date().toISOString(), ids: [] },
   });
   ```

2. Send a message as above and end your turn. Their reply arrives here as a prompt.
   Do not wait for it yourself.
3. While remote, send your results and questions to the chat; they don't see the
   terminal. Stop when they are back.

A reply to your message reaches this session. A message without a reply goes to
the local session that wrote last. Delivery takes a minute or two and needs
OpenCode running on the Mac.
