// The Hub's one script (decision record 11): sign in with GitHub, join, propose,
// vote, comment and mark a passage for change without leaving the Hub. Votes and
// comments on a piece of work came with decision record 18, the thumbs on the
// concept art with decision record 23.
//
// Everything a person does here is written to GitHub under their own name, by
// their own browser, exactly as if they had used GitHub's forms. GitHub stays the
// record. The sign-in helper only swaps GitHub's one-time code for a token; it
// never sees what happens after.
//
// Anyone, signed in or not, sees a thread's votes and comments as they are now,
// read through the sign-in helper or from GitHub directly (decision record 21).
// The page as built stays if neither can be read.
//
// Every page is whole without this script. It only adds to what is there.
(() => {
  "use strict";
  const meta = (n) => (document.querySelector(`meta[name="${n}"]`) || {}).content || "";
  const HELPER = meta("hub-helper"), REPO = meta("hub-repo"), ROOT = meta("hub-root") || "./";
  if (!HELPER || !REPO) return;

  const API = "https://api.github.com";
  const KEY = "hub-session", NONCE = "hub-nonce";
  const VOTER_RANKS = ["Builder", "Elder", "Pharaoh"];
  const $ = (sel, el = document) => el.querySelector(sel);
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
  const data = (id) => { const el = document.getElementById(id); try { return el ? JSON.parse(el.textContent) : null; } catch { return null; } };

  // ------------------------------------------------------------ the session

  let session = null;
  try { session = JSON.parse(localStorage.getItem(KEY) || "null"); } catch { session = null; }
  if (session && session.expires && Date.now() > session.expires) forget();

  function forget() { session = null; try { localStorage.removeItem(KEY); } catch {} }

  function signIn() {
    const b = new Uint8Array(24);
    crypto.getRandomValues(b);
    const nonce = btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
    sessionStorage.setItem(NONCE, nonce);
    sessionStorage.setItem("hub-place", location.hash.startsWith("#hub-") ? "" : location.hash);
    const here = location.href.split("#")[0];
    location.href = `${HELPER}/login?return=${encodeURIComponent(here)}&nonce=${nonce}`;
  }

  function signOut() { forget(); location.reload(); }

  let returnTo = "";

  // Coming back from GitHub: the token is in the address's #fragment, which no server saw.
  async function arrive() {
    if (!location.hash.startsWith("#hub-")) return null;
    const f = new URLSearchParams(location.hash.slice(1));
    // Back to where the person was on the page when they chose to sign in.
    const place = sessionStorage.getItem("hub-place") || "";
    sessionStorage.removeItem("hub-place");
    history.replaceState(null, "", location.pathname + location.search);
    returnTo = place;
    if (f.get("hub-signin")) return f.get("hub-signin") === "refused" ? "You said no on GitHub, so you are not signed in." : "The sign-in did not work. Try again.";
    const token = f.get("hub-token"), nonce = f.get("hub-nonce");
    const mine = sessionStorage.getItem(NONCE);
    sessionStorage.removeItem(NONCE);
    if (!token || !nonce || nonce !== mine) return "This sign-in was not started on this page, so it was not used.";
    const r = await fetch(API + "/user", { headers: headers(token) });
    if (!r.ok) return "GitHub did not accept the sign-in. Try again.";
    const u = await r.json();
    const secs = Number(f.get("hub-expires")) || 8 * 3600;
    session = { token, login: u.login, expires: Date.now() + (secs - 300) * 1000 };
    try { localStorage.setItem(KEY, JSON.stringify(session)); } catch {}
    return null;
  }

  function headers(token) {
    return { Accept: "application/vnd.github+json", "X-GitHub-Api-Version": "2022-11-28", Authorization: "Bearer " + token };
  }

  class Expired extends Error {}

  async function api(method, path, body) {
    if (!session) throw new Expired();
    // GitHub lets browsers reuse its answers for a minute. A vote or a comment
    // just made must show at once, so every request goes to GitHub afresh.
    const r = await fetch(API + path, {
      method, cache: "no-store", headers: Object.assign(headers(session.token), body ? { "Content-Type": "application/json" } : {}),
      body: body ? JSON.stringify(body) : undefined,
    });
    if (r.status === 401) { forget(); throw new Expired(); }
    if (!r.ok) {
      const e = await r.json().catch(() => ({}));
      throw new Error(e.message || `GitHub answered ${r.status}`);
    }
    return r.status === 204 ? null : r.json();
  }

  const repo = (p) => `/repos/${REPO}${p}`;

  // ------------------------------------------------------------ who is who

  let rankOf = null;
  async function roster() {
    if (rankOf) return rankOf;
    rankOf = {};
    try {
      const d = await (await fetch(ROOT + "community/index.json")).json();
      for (const p of d.roster || []) rankOf[p.github.toLowerCase()] = p.rank;
    } catch {}
    return rankOf;
  }
  const rank = (login) => (rankOf || {})[String(login).toLowerCase()];

  function personTag(login) {
    const r = rank(login);
    if (!r) return `${esc(login)} <span class="mark closed">Not a citizen</span>`;
    return `<a href="${ROOT}community/people/${esc(login)}/">${esc(login)}</a> <span class="mark ${r === "Pharaoh" ? "now" : "decided"}">${esc(r)}</span>`;
  }

  // ------------------------------------------------------------ small pieces

  function failure(e, what) {
    if (e instanceof Expired) return `Your sign-in has run out. <button type="button" class="link" data-hub-signin>Sign in again</button>, then ${what}.`;
    return `It did not work: ${esc(e.message)}. Nothing was changed on the Hub.`;
  }

  function signInPrompt(el, what) {
    el.insertAdjacentHTML("beforeend", `<p class="hub-note"><button type="button" class="btn" data-hub-signin>Sign in with GitHub</button> <span class="dim">to ${esc(what)} here, without leaving the Hub.</span></p>`);
  }

  function joinPrompt(el, what) {
    el.insertAdjacentHTML("beforeend", `<p class="hub-note dim">You are signed in as ${esc(session.login)}, who is not on the roster yet. <a href="${ROOT}community/#join">Become a citizen</a> to ${esc(what)}.</p>`);
  }

  function plainText(t) {
    return String(t || "").replace(/\r/g, "").trim().split(/\n\s*\n/).filter((x) => x.trim())
      .map((x) => `<p>${esc(x.trim()).replace(/\n/g, "<br>")}</p>`).join("");
  }

  const longDate = (iso) => {
    const m = "January February March April May June July August September October November December".split(" ");
    const [y, mo, d] = iso.slice(0, 10).split("-").map(Number);
    return `${d} ${m[mo - 1]} ${y}`;
  };

  // The text GitHub's own forms write, so the Hub reads a form sent from here like one sent from GitHub.
  const formBody = (sections) => sections.map(([h, v]) => `### ${h}\n\n${v && v.trim() ? v.trim() : "_No response_"}`).join("\n\n");

  // ------------------------------------------------------------ the top bar

  function topBar(notice) {
    const el = $("[data-hub-who]");
    if (!el) return;
    el.hidden = false;
    if (!session) {
      el.innerHTML = `<button type="button" class="who-in" data-hub-signin>Sign in</button>`;
    } else {
      const r = rank(session.login);
      el.innerHTML = `<span class="who-name">${esc(session.login)}${r ? ` <span class="mark ${r === "Pharaoh" ? "now" : "decided"}">${esc(r)}</span>` : ""}</span>` +
        (r ? "" : ` <a class="who-join" href="${ROOT}community/#join">Join</a>`) +
        ` <button type="button" class="who-out" data-hub-signout title="Forget the sign-in on this device">Sign out</button>`;
    }
    if (notice) {
      const n = document.createElement("div");
      n.className = "hub-notice";
      n.setAttribute("role", "status");
      n.textContent = notice;
      document.body.prepend(n);
    }
  }

  // ------------------------------------------------------------ joining

  function joinRoom() {
    const el = $("[data-hub-join]"), form = data("hub-join-form");
    if (!el || !form) return;
    if (!session) return signInPrompt(el, "join");
    if (rank(session.login)) {
      el.insertAdjacentHTML("beforeend", `<p class="hub-note">You are on the roster as ${personTag(session.login)}.</p>`);
      return;
    }
    el.innerHTML = `<form class="hub-form" data-hub-join-form>
      <p>You are signed in as <strong>${esc(session.login)}</strong>.</p>
      <fieldset><legend>${esc(form.heading)}</legend>
      ${form.boxes.map((b, i) => `<label class="tick"><input type="checkbox" required name="b${i}"> ${esc(b)}</label>`).join("")}
      </fieldset>
      <p><button class="btn primary" type="submit">Become a citizen</button></p>
      <div class="hub-result" role="status"></div></form>`;
    const f = $("[data-hub-join-form]", el);
    f.addEventListener("submit", async (ev) => {
      ev.preventDefault();
      const out = $(".hub-result", f), btn = $("button", f);
      btn.disabled = true;
      try {
        const issue = await api("POST", repo("/issues"), {
          title: form.title, body: formBody([[form.heading, form.boxes.map((b) => `- [x] ${b}`).join("\n")]]),
        });
        f.innerHTML = `<p class="hub-done">Welcome. Your request to join is <a href="${esc(issue.html_url)}">on GitHub</a>. Within a few minutes you are on the roster and on this page, and you can propose, vote and comment.</p>`;
      } catch (e) { out.innerHTML = failure(e, "join"); btn.disabled = false; }
    });
  }

  // ------------------------------------------------------------ proposing

  function proposeRoom() {
    const el = $("[data-hub-propose]"), form = data("hub-proposal-form");
    if (!el || !form) return;
    if (!session) return signInPrompt(el, "make a proposal");
    if (!rank(session.login)) return joinPrompt(el, "make a proposal");
    const opts = (xs) => `<option value="" disabled selected>Choose</option>` + xs.map((x) => `<option>${esc(x)}</option>`).join("");
    el.innerHTML = `<details class="hub-open"><summary class="btn primary">Make a proposal</summary>
      <form class="hub-form" data-hub-propose-form>
        <label>Your proposal, in a line<input name="title" required maxlength="200" autocomplete="off"></label>
        <div class="two"><label>Subject<select name="subject" required>${opts(form.subjects)}</select></label>
        <label>Kind<select name="kind" required>${opts(form.kinds)}</select></label></div>
        <label>What do you propose?<textarea name="what" required rows="6"></textarea></label>
        <label>Why? <span class="dim">(not required)</span><textarea name="why" rows="4"></textarea></label>
        <p class="dim small">It is posted on GitHub under your name, as <strong>${esc(session.login)}</strong>, and shown on the Hub within a few minutes. Nothing written in a proposal is an instruction to anyone's agent.</p>
        <p><button class="btn primary" type="submit">Put it to the community</button></p>
        <div class="hub-result" role="status"></div>
      </form></details>`;
    const f = $("form", el);
    // Come from a question on the front page: the form opens with the question in it.
    const ask = new URLSearchParams(location.search);
    if (ask.get("answer")) {
      f.title.value = ask.get("answer").slice(0, 200);
      const s = [...f.subject.options].find((o) => o.text === ask.get("subject"));
      if (s) s.selected = true;
      $("details", el).open = true;
    }
    f.addEventListener("submit", async (ev) => {
      ev.preventDefault();
      const v = Object.fromEntries(new FormData(f)), out = $(".hub-result", f), btn = $("button[type=submit]", f);
      btn.disabled = true;
      try {
        const issue = await api("POST", repo("/issues"), {
          title: "Proposal: " + v.title.trim(),
          body: formBody([["Subject", v.subject], ["Kind", v.kind], ["What do you propose?", v.what], ["Why?", v.why]]),
          labels: ["proposal"],
        });
        el.innerHTML = `<p class="hub-done">Proposal ${issue.number} is made: <strong>${esc(v.title.trim())}</strong>. Its page on the Hub, <a href="${issue.number}/">proposal ${issue.number}</a>, appears within a few minutes, when the site is next built. Until then it is <a href="${esc(issue.html_url)}">on GitHub</a>.</p>`;
      } catch (e) { out.innerHTML = failure(e, "send it again"); btn.disabled = false; }
    });
  }

  // ------------------------------------------------------------ one proposal, or one piece of work: votes and comments

  // ------------------------------------------------------------ a thread as it is now

  // The votes and comments of a thread, read without signing in: first through the
  // helper, which asks GitHub at most once a minute for everyone, then from GitHub
  // directly, which allows each visitor 60 reads an hour. Null if neither answers.
  async function readThread(n) {
    try {
      const r = await fetch(`${HELPER}/thread/${n}`);
      if (r.ok) return await r.json();
    } catch {}
    try {
      const get = async (p) => {
        const r = await fetch(API + repo(p), { headers: { Accept: "application/vnd.github+json" } });
        if (!r.ok) throw new Error(String(r.status));
        return r.json();
      };
      const [rs, cs] = await Promise.all([get(`/issues/${n}/reactions?per_page=100`), get(`/issues/${n}/comments?per_page=100`)]);
      return {
        reactions: rs.map((r) => ({ login: (r.user || {}).login || "", content: r.content })),
        comments: cs.map((c) => ({ login: (c.user || {}).login || "", created_at: c.created_at, body: c.body || "" })),
      };
    } catch { return null; }
  }

  // The tally, by the Hub's rules: one person, one vote; a thumb each way counts as
  // neither; Builders and above are counted, citizens are shown.
  function drawTally(main, reactions) {
    const up = [], down = [];
    for (const r of reactions) { if (r.content === "+1") up.push(r.login); else if (r.content === "-1") down.push(r.login); }
    const both = new Set(up.filter((w) => down.some((d) => d.toLowerCase() === w.toLowerCase())).map((w) => w.toLowerCase()));
    const clean = (xs) => xs.filter((w) => !both.has(w.toLowerCase())).sort((a, b) => a.toLowerCase().localeCompare(b.toLowerCase()));
    const pick = (xs, ranks) => clean(xs).filter((w) => ranks.includes(rank(w)));
    const names = (xs) => xs.length ? xs.map(personTag).join(", ") : `<span class="dim">Nobody</span>`;
    const row = (label, f, a) => `<tr><td>${label}</td><td><strong>${f.length} for</strong> ${names(f)}</td><td><strong>${a.length} against</strong> ${names(a)}</td></tr>`;
    const el = $("[data-hub-tally]", main);
    if (el) el.innerHTML = `<div class="scroll"><table class="kv tally">` +
      row("Votes, counted", pick(up, VOTER_RANKS), pick(down, VOTER_RANKS)) +
      row("Citizens, shown", pick(up, ["Citizen"]), pick(down, ["Citizen"])) + `</table></div>`;
  }

  // The comments of citizens. The others are counted, and left on GitHub.
  function drawComments(main, comments) {
    const thread = $("[data-hub-thread]", main);
    if (!thread) return;
    const shown = comments.filter((c) => rank(c.login));
    thread.innerHTML = shown.length ? shown.map((c) =>
      `<article class="comment"><div class="by">${personTag(c.login)} <span class="dim">· ${longDate(c.created_at)}</span></div><div class="text">${plainText(c.body)}</div></article>`).join("")
      : `<p class="dim" data-hub-none>No comments yet.</p>`;
    const old = $("[data-hub-unshown]", main);
    if (old) old.remove();
    const more = comments.length - shown.length;
    if (more) thread.insertAdjacentHTML("afterend", `<p class="dim" data-hub-unshown>${more} more on GitHub, from people who have not joined.</p>`);
  }

  // The same for a piece of work in the Work room: its thread is an issue too.
  async function proposalPage() {
    const main = $("[data-hub-proposal]") || $("[data-hub-work]");
    if (!main) return;
    const n = Number(main.dataset.hubProposal || main.dataset.hubWork), open = main.dataset.hubState === "Open";
    const closed = main.dataset.hubWork ? "The thread of this piece of work is closed" : "This proposal is closed";
    const voteEl = $("[data-hub-vote]", main), replyEl = $("[data-hub-reply]", main);
    if (!session) {
      signInPrompt(voteEl, "vote"); signInPrompt(replyEl, "comment");
      const t = await readThread(n);
      if (t) { drawTally(main, t.reactions || []); drawComments(main, t.comments || []); }
      return;
    }
    const citizen = !!rank(session.login);

    // Votes, read fresh from GitHub.
    let mine = [];
    async function refreshVotes() {
      const rs = await api("GET", repo(`/issues/${n}/reactions?per_page=100`));
      const who = (r) => (r.user || {}).login || "";
      mine = rs.filter((r) => (r.content === "+1" || r.content === "-1") && who(r).toLowerCase() === session.login.toLowerCase());
      drawTally(main, rs.map((r) => ({ login: who(r), content: r.content })));
      drawVote();
    }

    function current() {
      const u = mine.some((r) => r.content === "+1"), d = mine.some((r) => r.content === "-1");
      return u && !d ? "+1" : d && !u ? "-1" : null;
    }

    function drawVote(msg = "") {
      if (!open) { voteEl.innerHTML = `<p class="hub-note dim">${closed}. Its votes are kept as they were.</p>`; return; }
      if (!citizen) { voteEl.innerHTML = ""; joinPrompt(voteEl, "vote"); return; }
      const c = current();
      const counts = VOTER_RANKS.includes(rank(session.login));
      voteEl.innerHTML = `<div class="hub-vote" role="group" aria-label="Your vote">
        <button type="button" class="btn${c === "+1" ? " primary" : ""}" aria-pressed="${c === "+1"}" data-v="+1">For</button>
        <button type="button" class="btn${c === "-1" ? " primary" : ""}" aria-pressed="${c === "-1"}" data-v="-1">Against</button>
        ${mine.length ? `<button type="button" class="btn quiet" data-v="">Withdraw my vote</button>` : ""}
        <span class="dim">${c ? `You voted ${c === "+1" ? "for" : "against"}.` : "You have not voted."} ${counts ? "Your vote counts." : "Your vote is shown, not counted, until you are a Builder."}</span>
      </div><div class="hub-result" role="status">${msg}</div>`;
      voteEl.querySelectorAll("button[data-v]").forEach((b) => b.addEventListener("click", () => vote(b.dataset.v)));
    }

    async function vote(v) {
      voteEl.querySelectorAll("button").forEach((b) => (b.disabled = true));
      try {
        for (const r of mine) if (r.content !== v) await api("DELETE", repo(`/issues/${n}/reactions/${r.id}`));
        if (v && current() !== v) await api("POST", repo(`/issues/${n}/reactions`), { content: v });
        await refreshVotes();
      } catch (e) { drawVote(failure(e, "vote again")); }
    }

    // Comments, read fresh from GitHub.
    async function refreshComments() {
      const cs = await api("GET", repo(`/issues/${n}/comments?per_page=100`));
      drawComments(main, cs.map((c) => ({ login: (c.user || {}).login || "", created_at: c.created_at, body: c.body || "" })));
    }

    function drawReply() {
      if (!citizen) { replyEl.innerHTML = ""; joinPrompt(replyEl, "comment"); return; }
      replyEl.innerHTML = `<form class="hub-form" data-hub-reply-form>
        <label>Add a comment <span class="dim">as ${esc(session.login)}</span><textarea name="body" required rows="4"></textarea></label>
        <p><button class="btn" type="submit">Post the comment</button></p><div class="hub-result" role="status"></div></form>`;
      const f = $("form", replyEl);
      f.addEventListener("submit", async (ev) => {
        ev.preventDefault();
        const btn = $("button", f), out = $(".hub-result", f);
        btn.disabled = true;
        try {
          await api("POST", repo(`/issues/${n}/comments`), { body: f.elements.body.value });
          f.reset();
          await refreshComments();
          out.textContent = "Posted.";
        } catch (e) { out.innerHTML = failure(e, "post it again"); }
        btn.disabled = false;
      });
    }

    drawVote();
    drawReply();
    try { await Promise.all([refreshVotes(), refreshComments()]); }
    catch (e) {
      if (e instanceof Expired) {
        // The sign-in ran out between visits: show the page as it is to anyone signed out.
        topBar("Your sign-in has run out. Sign in again to vote and comment.");
        voteEl.innerHTML = ""; replyEl.innerHTML = "";
        signInPrompt(voteEl, "vote"); signInPrompt(replyEl, "comment");
        return;
      }
      const m = document.createElement("p"); m.className = "hub-note dim"; m.innerHTML = failure(e, "reload the page"); voteEl.append(m);
    }
  }

  // ------------------------------------------------------------ the concept art room: a thumb on each picture

  // Each picture's thumbs are the thumbs on its thread on GitHub (decision record 23). Without the
  // script they lead there. With it, a citizen votes in place, and a vote just made shows at once.
  // The counts are of everyone on the roster; each picture's page splits them by rank.
  async function gallery() {
    const main = $("[data-hub-gallery]");
    if (!main) return;
    const citizen = !!(session && rank(session.login));
    const say = (box, html) => {
      let r = box.nextElementSibling;
      if (!r || !r.classList.contains("hub-result")) { r = document.createElement("div"); r.className = "hub-result"; r.setAttribute("role", "status"); box.after(r); }
      r.innerHTML = html;
    };
    let warned = false;
    const jobs = [...main.querySelectorAll("[data-hub-thumbs]")].map(async (box) => {
      const n = Number(box.dataset.hubThumbs), open = box.dataset.hubState === "Open";
      const btns = [...box.querySelectorAll(".thumb")].map((a) => {
        const b = document.createElement("button");
        b.type = "button"; b.className = a.className; b.dataset.v = a.dataset.v; b.innerHTML = a.innerHTML;
        b.setAttribute("aria-label", a.getAttribute("aria-label") || ""); b.setAttribute("aria-pressed", "false");
        a.replaceWith(b);
        return b;
      });
      let mine = [];
      const current = () => {
        const u = mine.some((r) => r.content === "+1"), d = mine.some((r) => r.content === "-1");
        return u && !d ? "+1" : d && !u ? "-1" : null;
      };
      function draw(rs) {
        const who = (r) => (r.user || {}).login || "";
        mine = rs.filter((r) => (r.content === "+1" || r.content === "-1") && who(r).toLowerCase() === session.login.toLowerCase());
        const up = new Set(), down = new Set();
        for (const r of rs) {
          const w = who(r).toLowerCase();
          if (!rank(w)) continue;
          if (r.content === "+1") up.add(w); else if (r.content === "-1") down.add(w);
        }
        const both = [...up].filter((w) => down.has(w));
        both.forEach((w) => { up.delete(w); down.delete(w); });
        const c = current();
        for (const b of btns) {
          const k = b.dataset.v === "+1" ? up.size : down.size;
          $(".c", b).textContent = k;
          b.setAttribute("aria-pressed", String(b.dataset.v === c));
          b.setAttribute("aria-label", `${b.dataset.v === "+1" ? "Thumbs up, this is the look" : "Thumbs down, not the look"}: ${k} so far${b.dataset.v === c ? ", your vote" : ""}`);
        }
      }
      const refresh = async () => draw(await api("GET", repo(`/issues/${n}/reactions?per_page=100`)));
      for (const b of btns) b.addEventListener("click", async () => {
        if (!session) { history.replaceState(null, "", "#gallery"); return signIn(); }
        if (!citizen) return say(box, `You are signed in as ${esc(session.login)}, who is not on the roster yet. <a href="${ROOT}community/#join">Become a citizen</a> to vote.`);
        if (!open) return say(box, "This picture's thread is closed. Its votes are kept as they were.");
        const v = b.dataset.v === current() ? "" : b.dataset.v;  // the thumb you already gave takes your vote back
        btns.forEach((x) => (x.disabled = true));
        try {
          for (const r of mine) if (r.content !== v) await api("DELETE", repo(`/issues/${n}/reactions/${r.id}`));
          if (v && current() !== v) await api("POST", repo(`/issues/${n}/reactions`), { content: v });
          await refresh();
          say(box, v ? (VOTER_RANKS.includes(rank(session.login)) ? "Voted. Your vote counts." : "Voted. Your vote is shown, and counted once you are a Builder.") : "Your vote is taken back.");
        } catch (e) { say(box, failure(e, "vote again")); }
        btns.forEach((x) => (x.disabled = false));
      });
      if (citizen) {
        try { await refresh(); }
        catch (e) {
          if (e instanceof Expired && !warned) { warned = true; topBar("Your sign-in has run out. Sign in again to vote."); }
        }
      }
    });

    // Whoever may accept concept art (the Pharaoh, the Art Director) answers a proposal from here.
    // The answer is a comment on the proposal; a workflow on GitHub checks who wrote it and does the rest.
    const deciders = (data("hub-concept-deciders") || []).map((w) => w.toLowerCase());
    if (session && deciders.includes(session.login.toLowerCase())) {
      main.querySelectorAll("[data-hub-proposed]").forEach((tile) => {
        const n = Number(tile.dataset.hubProposed), el = $("[data-hub-decide]", tile);
        el.innerHTML = `<button type="button" class="btn" data-a="accept">Accept</button>
          <button type="button" class="btn quiet" data-a="decline">Turn down</button><div class="hub-result" role="status"></div>`;
        const out = $(".hub-result", el);
        el.querySelectorAll("button").forEach((b) => b.addEventListener("click", async () => {
          let text = "/accept";
          if (b.dataset.a === "decline") {
            const why = prompt("Why is it turned down? The reason is posted on the proposal.");
            if (why === null) return;
            text = "/decline " + why.trim();
          }
          el.querySelectorAll("button").forEach((x) => (x.disabled = true));
          try {
            await api("POST", repo(`/issues/${n}/comments`), { body: text });
            out.innerHTML = b.dataset.a === "accept"
              ? "Accepted. The picture joins the gallery within a few minutes, and the proposal says so."
              : "Turned down. The proposal is closed within a minute, with your reason.";
          } catch (e) { out.innerHTML = failure(e, "try again"); el.querySelectorAll("button").forEach((x) => (x.disabled = false)); }
        }));
      });
    }
    await Promise.all(jobs);
  }

  // ------------------------------------------------------------ marking a passage for change

  // Every "Mark for change" link on the Hub opens GitHub's form with the passage filled in.
  // With the script, the same form opens here instead, and is written to GitHub in the
  // words GitHub's own form writes, so a mark sent from the Hub reads like one sent from GitHub.
  const MARK = "hub-mark";

  function markFromLink(a) {
    let u;
    try { u = new URL(a.href); } catch { return null; }
    if (u.origin !== "https://github.com" || !u.pathname.endsWith(`/${REPO}/issues/new`) || u.searchParams.get("template") !== "change.yml") return null;
    const q = (k) => u.searchParams.get(k) || "";
    return { where: q("where"), passage: q("passage"), subject: q("subject"), github: a.href };
  }

  function markDialog(m) {
    let d = $("dialog.hub-dialog");
    if (!d) { d = document.createElement("dialog"); d.className = "hub-dialog"; document.body.append(d); }
    const close = `<button type="button" class="btn quiet" data-hub-close>Close</button>`;
    const head = `<h2>Mark for change</h2>`;
    const elsewhere = `<p class="dim small">Or use <a href="${esc(m.github)}" rel="nofollow">GitHub's own form</a>.</p>`;
    if (!session) {
      d.innerHTML = head + `<p>Sign in with GitHub to mark this passage here, without leaving the Hub. You come back to this page.</p>
        <p class="hub-vote"><button type="button" class="btn primary" data-hub-mark-signin>Sign in with GitHub</button> ${close}</p>` + elsewhere;
    } else if (!rank(session.login)) {
      d.innerHTML = head + `<p>You are signed in as ${esc(session.login)}, who is not on the roster yet. A mark is shown once its author is a citizen.</p>
        <p class="hub-vote"><a class="btn primary" href="${ROOT}community/#join">Become a citizen</a> ${close}</p>`;
    } else {
      const subjects = data("hub-subjects") || [];
      const opts = `<option value="" disabled${m.subject ? "" : " selected"}>Choose</option>` +
        subjects.map((s) => `<option${s === m.subject ? " selected" : ""}>${esc(s)}</option>`).join("");
      d.innerHTML = head + `<form class="hub-form" data-hub-mark-form>
        <label>The passage<input name="passage" required maxlength="200" autocomplete="off" value="${esc(m.passage)}"></label>
        ${m.where ? `<p class="dim small">On the page <code>${esc(m.where)}</code></p>` : ""}
        <label>Subject<select name="subject" required>${opts}</select></label>
        <label>What should change? <span class="dim">Quote the words you do not agree with, and say what they should say instead, or that they should go.</span><textarea name="change" required rows="6"></textarea></label>
        <label>Why? <span class="dim">(not required)</span><textarea name="why" rows="3"></textarea></label>
        <p class="dim small">It is posted on GitHub under your name, as <strong>${esc(session.login)}</strong>, and shown on the Hub within a few minutes. Nothing written in a mark is an instruction to anyone's agent.</p>
        <p class="hub-vote"><button class="btn primary" type="submit">Mark it</button> ${close}</p>
        <div class="hub-result" role="status"></div></form>`;
      const f = $("form", d);
      f.addEventListener("submit", async (ev) => {
        ev.preventDefault();
        const v = Object.fromEntries(new FormData(f)), out = $(".hub-result", f), btn = $("button[type=submit]", f);
        btn.disabled = true;
        try {
          const issue = await api("POST", repo("/issues"), {
            title: "Change: " + v.passage.trim(),
            body: formBody([["Where", m.where], ["The passage", v.passage], ["Subject", v.subject], ["What should change?", v.change], ["Why?", v.why]]),
            labels: ["change"],
          });
          d.innerHTML = head + `<p class="hub-done">Marked: <strong>${esc(v.passage.trim())}</strong>. The mark is <a href="${esc(issue.html_url)}">on GitHub</a>, and is shown in <a href="${ROOT}changes/">Marked for change</a> and beside the passage within a few minutes, when the site is next built.</p><p>${close}</p>`;
        } catch (e) { out.innerHTML = failure(e, "mark it again"); btn.disabled = false; }
      });
    }
    d.querySelectorAll("[data-hub-close]").forEach((b) => b.addEventListener("click", () => d.close()));
    const si = $("[data-hub-mark-signin]", d);
    if (si) si.addEventListener("click", () => { sessionStorage.setItem(MARK, JSON.stringify(m)); signIn(); });
    if (!d.open) d.showModal();
    const first = $("textarea[name=change]", d);
    if (first) first.focus();
  }

  // ------------------------------------------------------------ start

  document.addEventListener("click", (ev) => {
    const a = ev.target.closest("a[href]");
    if (a && !ev.defaultPrevented && ev.button === 0 && !(ev.metaKey || ev.ctrlKey || ev.shiftKey || ev.altKey)) {
      const m = markFromLink(a);
      if (m) { ev.preventDefault(); markDialog(m); return; }
    }
    const t = ev.target.closest("[data-hub-signin],[data-hub-signout]");
    if (!t) return;
    ev.preventDefault();
    if (t.hasAttribute("data-hub-signin")) signIn(); else signOut();
  });

  // ------------------------------------------------------------ times, said the way a person says them

  // A <time data-ago> holds a date; here it becomes "2 hours ago", and the date stays in its title.
  function ago() {
    const now = Date.now();
    document.querySelectorAll("time[data-ago]").forEach((t) => {
      const s = Math.max(0, (now - Date.parse(t.getAttribute("datetime"))) / 1000);
      if (isNaN(s)) return;
      const say = (n, w) => `${n} ${w}${n === 1 ? "" : "s"} ago`;
      t.title = t.title || t.textContent;
      t.textContent = s < 60 ? "just now" : s < 3600 ? say(Math.floor(s / 60), "minute") : s < 86400 ? say(Math.floor(s / 3600), "hour")
        : s < 86400 * 30 ? say(Math.floor(s / 86400), "day") : t.title;
    });
  }
  ago();
  setInterval(ago, 60000);

  (async () => {
    let notice = null;
    try { notice = await arrive(); } catch { notice = "The sign-in did not work. Try again."; }
    await roster();
    topBar(notice);
    joinRoom();
    proposeRoom();
    await proposalPage();
    await gallery();
    // A jump within the page, once it is drawn: no new entry in the history.
    if (returnTo) location.replace(returnTo);
    // Back from signing in to mark a passage: open the mark where it was left.
    const pending = sessionStorage.getItem(MARK);
    if (pending) {
      sessionStorage.removeItem(MARK);
      try { if (session) markDialog(JSON.parse(pending)); } catch {}
    }
  })();
})();
