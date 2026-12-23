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
// Messages start with the sender's session title, which is how a reply finds its session.
const { sessions } = await tools.opencode.session.search({ scope: "all", limit: 100 });
const sessionOf = (m) => m && m.sender !== user
  ? sessions.find((x) => (m.body || "").startsWith("🤖 [" + x.title + "]"))?.sessionID : null;
const routes = [];
for (const m of fresh) {
  // A reply goes where the quoted message came from; a plain message goes to the last local session that wrote.
  let target = null;
  if (m.reply_to) target = sessionOf(all.find((x) => x.message_id === m.reply_to));
  else for (const x of all.filter((x) => x.time < m.time).reverse()) if ((target = sessionOf(x))) break;
  routes.push({ m, target });
}
if (dryRun) return { result: routes.map((r) => [r.m.body, r.target || null]) };
for (const { m, target } of routes) {
  if (!target) {
    await tools["matrix-agent"].send_message({ room, reply_to: m.message_id, text: "🤖 Nie wiem, do której sesji to przekazać. Mogła zmienić nazwę albo działa poza tym Makiem." });
    continue;
  }
  const text = "Konrad wrote to you on Matrix (load the matrix-remote skill and answer there):\n\n" + (m.body || "(attachment)");
  try { await tools.opencode.session.prompt({ sessionID: target, text, queue: true }); }
  catch (e) { await tools["matrix-agent"].send_message({ room, reply_to: m.message_id, text: "🤖 Nie udało się przekazać tej wiadomości do sesji " + target + "." }); }
}
const t = fresh[fresh.length - 1].time;
return { state: { t, ids: fresh.filter((m) => m.time === t).map((m) => m.message_id).concat(t === s.t ? s.ids : []) } };
