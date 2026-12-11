// Tests for the sign-in helper. Needs Node 20 or later and nothing else:
//   node hub-helper/test.mjs
// GitHub is never called: its token endpoint is replaced by a stand-in.
import assert from "node:assert/strict";
import worker from "./worker.js";

const env = { GITHUB_CLIENT_ID: "Iv1.test", GITHUB_CLIENT_SECRET: "s3cret", HUB_RETURNS: "https://kutiman.github.io/project-moses/", HUB_REPO: "kutiman/project-moses" };
const H = "https://helper.example";
const HUB = "https://kutiman.github.io/project-moses/proposals/";
const NONCE = "abcdefghijklmnop1234";
let sent = null;
// GitHub's API, for reading threads: issue 12 is a piece of work, 13 a proposal,
// 14 an issue of another kind, 15 a pull request; anything else is not there.
const ISSUES = {
  12: { state: "open", comments: 2, labels: [{ name: "work" }] },
  13: { state: "open", comments: 0, labels: ["proposal"] },
  14: { state: "open", comments: 0, labels: [{ name: "change" }] },
  15: { state: "open", comments: 0, labels: [{ name: "work" }], pull_request: {} },
};
let asked = [], down = false, auth = null;
async function api(url, init) {
  asked.push(url);
  auth = (init.headers || {}).Authorization || null;
  if (down) return new Response("{}", { status: 503 });
  const m = url.match(/^https:\/\/api\.github\.com\/repos\/kutiman\/project-moses\/issues\/(\d+)(\/reactions|\/comments)?/);
  const issue = m && ISSUES[m[1]];
  if (!issue) return new Response("{}", { status: 404 });
  if (m[2] === "/reactions") return new Response(JSON.stringify([
    { content: "+1", user: { login: "ana", email: "never@sent" } }, { content: "-1", user: { login: "bo" } }, { content: "heart", user: { login: "cy" } }]));
  if (m[2] === "/comments") return new Response(JSON.stringify([
    { body: "Looks right", created_at: "2026-12-11T12:31:00Z", user: { login: "ana" }, author_association: "OWNER" }]));
  return new Response(JSON.stringify(issue));
}
globalThis.fetch = async (url, init = {}) => {
  if (String(url).startsWith("https://api.github.com/")) return api(String(url), init);
  sent = { url, body: JSON.parse(init.body) };
  if (sent.body.code === "bad") return new Response(JSON.stringify({ error: "bad_verification_code" }), { status: 200 });
  return new Response(JSON.stringify({ access_token: "ghu_token", expires_in: 28800 }), { status: 200 });
};
const get = (path, cookie) => worker.fetch(new Request(H + path, { headers: cookie ? { Cookie: cookie } : {} }), env);
const q = encodeURIComponent;

// Starting: a page of the Hub goes to GitHub with a state, and the state is kept in a cookie.
let r = await get(`/login?return=${q(HUB)}&nonce=${NONCE}`);
assert.equal(r.status, 302);
const to = new URL(r.headers.get("Location"));
assert.equal(to.origin + to.pathname, "https://github.com/login/oauth/authorize");
assert.equal(to.searchParams.get("client_id"), "Iv1.test");
assert.equal(to.searchParams.get("redirect_uri"), H + "/callback");
const state = to.searchParams.get("state");
const cookie = r.headers.get("Set-Cookie").split(";")[0];
assert.match(r.headers.get("Set-Cookie"), /HttpOnly; Secure; SameSite=Lax/);

// Refused: any page that is not the Hub, a look-alike address, or no nonce.
for (const bad of ["https://evil.example/", "https://kutiman.github.io/project-moses.evil/", "https://kutiman.github.io/other/", "https://user:pw@kutiman.github.io/project-moses/", "javascript:alert(1)"]) {
  assert.equal((await get(`/login?return=${q(bad)}&nonce=${NONCE}`)).status, 400, bad);
}
assert.equal((await get(`/login?return=${q(HUB)}`)).status, 400);

// Coming back: the code is swapped with the secret, and the token goes to the Hub page in the fragment.
r = await get(`/callback?code=good&state=${q(state)}`, cookie);
assert.equal(r.status, 302);
assert.equal(sent.body.client_secret, "s3cret");
const back = new URL(r.headers.get("Location"));
assert.equal(back.origin + back.pathname, HUB);
const f = new URLSearchParams(back.hash.slice(1));
assert.equal(f.get("hub-token"), "ghu_token");
assert.equal(f.get("hub-nonce"), NONCE);
assert.equal(f.get("hub-expires"), "28800");
assert.match(r.headers.get("Set-Cookie"), /Max-Age=0/);

// A state that does not match the cookie, or no cookie at all, is refused and GitHub is not asked.
sent = null;
assert.equal((await get(`/callback?code=good&state=other`, cookie)).status, 400);
assert.equal((await get(`/callback?code=good&state=${q(state)}`)).status, 400);
assert.equal(sent, null);

// The person said no on GitHub, or the code was bad: back to the Hub, with no token.
r = await get(`/callback?error=access_denied&state=${q(state)}`, cookie);
assert.equal(new URL(r.headers.get("Location")).hash, "#hub-signin=refused");
r = await get(`/callback?code=bad&state=${q(state)}`, cookie);
assert.equal(new URL(r.headers.get("Location")).hash, "#hub-signin=failed");

assert.equal((await get("/")).status, 200);
assert.equal((await get("/other")).status, 404);

// Reading a thread (decision record 21). Node has no Cloudflare cache, so only the memory is used.
const read = (path, origin) => worker.fetch(new Request(H + path, { headers: origin ? { Origin: origin } : {} }), env, { waitUntil() {} });
asked = [];
r = await read("/thread/12", "https://kutiman.github.io");
assert.equal(r.status, 200);
assert.equal(r.headers.get("Access-Control-Allow-Origin"), "https://kutiman.github.io");
assert.match(r.headers.get("Cache-Control"), /max-age=60/);
let body = await r.json();
assert.deepEqual(body.reactions, [{ login: "ana", content: "+1" }, { login: "bo", content: "-1" }]);
assert.deepEqual(body.comments, [{ login: "ana", created_at: "2026-12-11T12:31:00Z", body: "Looks right" }]);
assert.ok(!JSON.stringify(body).includes("never@sent"), "only what a page shows is passed on");
assert.equal(asked.length, 3);
assert.equal(auth, null, "no token set: GitHub is read anonymously");

// Asked again within the minute: the answer kept is given, and GitHub is not asked.
asked = [];
assert.equal((await read("/thread/12", "https://kutiman.github.io")).status, 200);
assert.equal(asked.length, 0);

// A proposal with no comments: its comments are not asked for. With a read token, it is used.
asked = [];
r = await worker.fetch(new Request(H + "/thread/13"), { ...env, GITHUB_READ_TOKEN: "ro" }, {});
assert.equal(r.status, 200);
assert.deepEqual((await r.json()).comments, []);
assert.equal(asked.length, 2);
assert.equal(auth, "Bearer ro");

// Another page may not read it from a browser: no permission header for it.
r = await read("/thread/12", "https://evil.example");
assert.equal(r.status, 200);
assert.equal(r.headers.get("Access-Control-Allow-Origin"), null);

// Only threads of the Hub: not another kind of issue, a pull request, a missing issue, or a bad number.
for (const n of ["14", "15", "99"]) assert.equal((await read("/thread/" + n)).status, 404, n);
asked = [];
for (const bad of ["/thread/", "/thread/0", "/thread/12/comments", "/thread/abc", "/thread/12345678"]) assert.equal((await read(bad)).status, 404, bad);
assert.equal(asked.length, 0, "a bad address never reaches GitHub");

// GitHub down: an error that is not kept, so the page keeps what it was built with.
down = true;
ISSUES[16] = { state: "open", comments: 0, labels: ["work"] };
r = await read("/thread/16", "https://kutiman.github.io");
assert.equal(r.status, 502);
assert.equal(r.headers.get("Cache-Control"), "no-store");
down = false;

// Without a repository set, nothing is read.
asked = [];
assert.equal((await worker.fetch(new Request(H + "/thread/17"), { ...env, HUB_REPO: "" }, {})).status, 404);
assert.equal(asked.length, 0);
console.log("hub-helper: all tests pass");
