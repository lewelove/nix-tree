const button = document.getElementById("go");
const status = document.getElementById("status");

const say = (text) => {
  status.textContent = text;
};

/*
 * Runs in the page world. Chrome serialises this function, so it must not
 * reference anything outside its own body.
 *
 * Chunk layout of the response: [0] text, [8] role, [19] thinking flag.
 * Every other field is tokens, timestamps, parts, or a Drive file stub.
 */
async function collect() {
  const RPC =
    "https://alkalimakersuite-pa.clients6.google.com/$rpc/" +
    "google.internal.alkali.applications.makersuite.v1.MakerSuiteService/" +
    "ResolveDriveResource";

  const apiKey = window.__aistudioApiKey;
  if (!apiKey) {
    return { error: "no-key" };
  }

  const promptId = (location.pathname.match(/^\/prompts\/([^/]+)/) || [])[1];
  if (!promptId) {
    return { error: "no-prompt" };
  }

  const sapisid = (document.cookie.match(/(?:^|;\s*)SAPISID=([^;]+)/) || [])[1];
  if (!sapisid) {
    return { error: "no-sapisid" };
  }

  const stamp = Math.floor(Date.now() / 1000);
  const digest = await crypto.subtle.digest(
    "SHA-1",
    new TextEncoder().encode(`${stamp} ${sapisid} ${location.origin}`),
  );
  const hash = [...new Uint8Array(digest)]
    .map((byte) => byte.toString(16).padStart(2, "0"))
    .join("");

  const response = await fetch(RPC, {
    method: "POST",
    credentials: "include",
    headers: {
      "Content-Type": "application/json+protobuf",
      "X-User-Agent": "grpc-web-javascript/0.1",
      "X-Goog-Api-Key": apiKey,
      "X-Goog-AuthUser": "0",
      Authorization: `SAPISIDHASH ${stamp}_${hash}`,
    },
    body: JSON.stringify([promptId]),
  });

  if (!response.ok) {
    return { error: "http", status: response.status, detail: (await response.text()).slice(0, 200) };
  }

  const data = await response.json();
  const chunks = data[0][13][0];

  const escapeText = (text) =>
    text
      .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;");

  const turns = [];
  let current = null;
  for (const chunk of chunks) {
    const text = chunk[0];
    if (!text || !text.trim()) {
      continue; // a Drive attachment stub carries no text
    }
    if (chunk[19]) {
      continue; // thinking block
    }
    if (chunk[8] === "user") {
      current = { user: text };
      turns.push(current);
    } else if (chunk[8] === "model" && current) {
      current.model = current.model ? `${current.model}\n\n${text}` : text;
    }
  }

  const title =
    (document.title || "").replace(/\s*\|\s*Google AI Studio\s*$/, "").trim() || promptId;

  const lines = ['<?xml version="1.0" encoding="UTF-8"?>', "<conversation>"];
  for (const turn of turns) {
    lines.push("<user>", escapeText(turn.user), "</user>");
    if (turn.model) {
      lines.push("<model>", escapeText(turn.model), "</model>");
    }
  }
  lines.push("</conversation>");

  return { xml: lines.join("\n"), title, turns: turns.length };
}

button.addEventListener("click", async () => {
  button.disabled = true;
  say("Reading the chat…");
  try {
    const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
    if (!tab || !/^https:\/\/aistudio\.google\.com\/prompts\//.test(tab.url || "")) {
      say("Open an AI Studio chat first.");
      return;
    }

    const [result] = await chrome.scripting.executeScript({
      target: { tabId: tab.id },
      world: "MAIN",
      func: collect,
    });
    const out = result && result.result;

    if (!out || out.error) {
      if (out && out.error === "no-key") {
        say("Reload the page once, then export. The key is read from the session.");
      } else if (out && out.error === "http") {
        say(`Server said ${out.status}. ${out.detail || ""}`);
      } else {
        say(`Failed: ${JSON.stringify(out)}`);
      }
      return;
    }

    const name =
      out.title
        .replace(/[^\w.-]+/g, "-")
        .replace(/^-+|-+$/g, "")
        .toLowerCase() || "chat";

    const url = URL.createObjectURL(new Blob([out.xml], { type: "application/xml" }));
    const link = document.createElement("a");
    link.href = url;
    link.download = `${name}.xml`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(url), 10000);

    say(`Saved ${out.turns} turns.`);
  } catch (error) {
    say(`Failed: ${error.message}`);
  } finally {
    button.disabled = false;
  }
});
