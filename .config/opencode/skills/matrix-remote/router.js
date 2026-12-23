// Body of the "matrix-router" automation. Routes Konrad's Matrix replies to local OpenCode sessions.
const { room, user, dryRun } = args;
const s = state || { t: new Date(now).toISOString(), ids: [] };
const read = async () => (await tools["matrix-agent"].read_messages({ room, limit: 100 })).messages;
const unseen = (all) => all.filter((m) => m.sender === user && !["membership", "reaction", "deleted"].includes(m.kind)
  && (m.time > s.t || (m.time === s.t && !s.ids.includes(m.message_id))));
let all = await read();
if (!unseen(all).length && !dryRun) {
  await tools["matrix-agent"].wait_for_messages({ room, timeout_seconds: 50 });
  all = await read();
}
const fresh = unseen(all);
if (!fresh.length) return state ? undefined : { state: s };
const tag = (m) => m && m.sender !== user && (m.body || "").match(/^🤖 \[local [^\]]*?(ses_[A-Za-z0-9]+)\]/)?.[1];
const routes = fresh.map((m) => {
  const quoted = m.reply_to && all.find((x) => x.message_id === m.reply_to);
  // A reply goes where the quoted message points; a plain message goes to the last local session that wrote.
  const target = m.reply_to ? tag(quoted) : tag([...all].reverse().find((x) => x.time < m.time && tag(x)));
  return { m, target };
});
if (dryRun) return { result: routes.map((r) => [r.m.body, r.target || null]) };
for (const { m, target } of routes) {
  if (!target) continue;
  const text = "Konrad wrote to you on Matrix (load the matrix-remote skill and answer there):\n\n" + (m.body || "(attachment)");
  try { await tools.opencode.session.prompt({ sessionID: target, text, queue: true }); }
  catch (e) { await tools["matrix-agent"].send_message({ room, reply_to: m.message_id, text: "🤖 Nie udało się przekazać tej wiadomości do sesji " + target + "." }); }
}
const t = fresh[fresh.length - 1].time;
return { state: { t, ids: fresh.filter((m) => m.time === t).map((m) => m.message_id).concat(t === s.t ? s.ids : []) } };
