import webpush from "web-push";
import { createClient } from "@supabase/supabase-js";

const MIN = 60000;
const utcFrom = (tgl, jam, tz) => {
  const [y, m, d] = tgl.split("-").map(Number);
  const [h, mi] = (jam || "23:59").split(":").map(Number);
  return Date.UTC(y, m - 1, d, h, mi) + tz * MIN; // tz = Date.getTimezoneOffset() dari browser (WIB = -420)
};

function due(state, tz, now) {
  const out = [];
  const local = new Date(now - tz * MIN); // jam dinding lokal, dibaca lewat getUTC*
  const dow = local.getUTCDay();
  const mins = local.getUTCHours() * 60 + local.getUTCMinutes();
  const ds = local.toISOString().slice(0, 10);
  for (const c of state.kelas || []) {
    if (c.hari != dow) continue;
    const [h, m] = c.jam.split(":").map(Number);
    const d = h * 60 + m - mins;
    if (d > 0 && d <= 30) out.push({ key: "k" + c.id + ds, title: `Kelas ${c.nama} mulai ${c.jam}`, body: c.ruang || "" });
  }
  for (const d of state.dl || []) {
    if (d.done) continue;
    const hrs = (utcFrom(d.tgl, d.jam, tz) - now) / 36e5;
    if (hrs > 0 && hrs <= 24) out.push({ key: "d" + d.id, title: `Deadline: ${d.nama}`, body: `Tinggal ${Math.ceil(hrs)} jam` });
  }
  for (const o of state.op || []) {
    if (!o.tutup) continue;
    const hrs = (utcFrom(o.tutup, "23:59", tz) - now) / 36e5;
    const ok = (o.docs || []).filter((x) => x.ok).length;
    const body = `Berkas ${ok}/${(o.docs || []).length} siap`;
    if (hrs > 0 && hrs <= 24) out.push({ key: "o1" + o.id, title: `${o.nama} tutup hari ini atau besok`, body });
    else if (hrs > 24 && hrs <= 168) out.push({ key: "o7" + o.id, title: `${o.nama} tutup kurang dari 7 hari`, body });
  }
  return out;
}

export default async () => {
  const sb = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_SERVICE_KEY);
  webpush.setVapidDetails(process.env.VAPID_SUBJECT || "mailto:admin@example.com", process.env.VAPID_PUBLIC, process.env.VAPID_PRIVATE);
  const now = Date.now();
  const { data: subs, error } = await sb.from("push_subs").select("*");
  if (error) { console.error("push_subs", error.message); return new Response("err", { status: 500 }); }
  if (!subs?.length) return new Response("tidak ada langganan");
  const byUser = {};
  subs.forEach((s) => (byUser[s.user_id] ??= []).push(s));
  const { data: states, error: e2 } = await sb.from("app_state").select("user_id,state").in("user_id", Object.keys(byUser));
  if (e2) { console.error("app_state", e2.message); return new Response("err", { status: 500 }); }
  let sent = 0;
  for (const row of states || []) {
    const list = byUser[row.user_id];
    const items = due(row.state || {}, list[0].tz, now);
    if (!items.length) continue;
    const { data: done } = await sb.from("push_sent").select("key").eq("user_id", row.user_id).in("key", items.map((i) => i.key));
    const doneSet = new Set((done || []).map((x) => x.key));
    for (const it of items) {
      if (doneSet.has(it.key)) continue;
      const { error: e3 } = await sb.from("push_sent").insert({ user_id: row.user_id, key: it.key });
      if (e3) continue; // sudah diklaim proses lain
      for (const s of list) {
        try {
          await webpush.sendNotification(s.sub, JSON.stringify({ title: it.title, body: it.body, tag: it.key }));
          sent++;
        } catch (err) {
          if (err.statusCode === 404 || err.statusCode === 410) await sb.from("push_subs").delete().eq("endpoint", s.endpoint);
          else console.error("kirim gagal", err.statusCode, err.body);
        }
      }
    }
  }
  await sb.from("push_sent").delete().lt("sent_at", new Date(now - 30 * 864e5).toISOString());
  return new Response("terkirim: " + sent);
};

export const config = { schedule: "*/5 * * * *" };
