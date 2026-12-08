#!/bin/sh
set -eu

REPO_ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
OUT_DIR="${1:-$REPO_ROOT/dist-demo}"
WWW_DIR="$REPO_ROOT/root/usr/local/www/pkg-cache"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"

cp "$WWW_DIR/favicon.png" "$OUT_DIR/favicon.png"
printf 'pkg-cache ok\n' > "$OUT_DIR/healthz"

cat > "$OUT_DIR/repos.json" <<'EOF'
{
  "freebsd": true,
  "apt": true,
  "dnf": true,
  "apk": true,
  "pacman": false
}
EOF

cat > "$OUT_DIR/stats.json" <<'EOF'
{
  "generated": 1790000000,
  "started": 1788790400,
  "since": 1788790400,
  "upstream": "pkg.FreeBSD.org",
  "cache": {
    "bytes": 7301444403,
    "max_bytes": 53687091200,
    "objects": 1412
  },
  "requests": {
    "hit": 8412,
    "miss": 489,
    "expired": 42,
    "stale": 18,
    "updating": 4,
    "revalidated": 211,
    "bypass": 9,
    "other": 0,
    "error": 0,
    "total": 9185
  },
  "bytes": {
    "hit": 19684321840,
    "miss": 1482910420,
    "expired": 18421100,
    "stale": 9120400,
    "updating": 2104000,
    "revalidated": 64210800,
    "bypass": 412000,
    "other": 0,
    "error": 0,
    "total": 21261499560
  },
  "repos": {
    "freebsd": {
      "requests": 6340,
      "cached": 5998,
      "bytes": 15840120400,
      "cached_bytes": 14790210800
    },
    "apt": {
      "requests": 1790,
      "cached": 1682,
      "bytes": 3612048160,
      "cached_bytes": 3340120440
    },
    "dnf": {
      "requests": 745,
      "cached": 689,
      "bytes": 1498120000,
      "cached_bytes": 1359890200
    },
    "apk": {
      "requests": 310,
      "cached": 276,
      "bytes": 311211000,
      "cached_bytes": 274519200
    },
    "pacman": {
      "requests": 0,
      "cached": 0,
      "bytes": 0,
      "cached_bytes": 0
    }
  },
  "clients": [
    { "ip": "192.168.1.10", "requests": 4812, "bytes": 11420918400 },
    { "ip": "192.168.1.42", "requests": 1940, "bytes": 4612804120 },
    { "ip": "192.168.1.45", "requests": 1521, "bytes": 3510420040 },
    { "ip": "192.168.1.53", "requests": 912, "bytes": 1717357000 }
  ],
  "recent": [
    { "ip": "192.168.1.10", "status": "HIT", "path": "/FreeBSD:15:amd64/latest/All/jellyfin-10.11.11_1.pkg", "code": 200, "bytes": 89412040, "repo": "freebsd" },
    { "ip": "192.168.1.42", "status": "HIT", "path": "/FreeBSD:15:amd64/latest/All/radarr-7.0.3.10918.pkg", "code": 200, "bytes": 48219020, "repo": "freebsd" },
    { "ip": "192.168.1.10", "status": "REVALIDATED", "path": "/FreeBSD:15:amd64/latest/packagesite.pkg", "code": 200, "bytes": 7812400, "repo": "freebsd" },
    { "ip": "192.168.1.45", "status": "HIT", "path": "/FreeBSD:15:amd64/latest/All/postgresql17-server-17.4.pkg", "code": 200, "bytes": 19412800, "repo": "freebsd" },
    { "ip": "192.168.1.10", "status": "HIT", "path": "/debian/pool/main/c/curl/curl_8.11.1-1_amd64.deb", "code": 200, "bytes": 348120, "repo": "apt" },
    { "ip": "192.168.1.10", "status": "MISS", "path": "/fedora/updates/43/Everything/x86_64/Packages/p/podman-5.4.2-1.fc43.x86_64.rpm", "code": 200, "bytes": 16210840, "repo": "dnf" },
    { "ip": "192.168.1.53", "status": "HIT", "path": "/vuxml/vuln.xml.xz", "code": 200, "bytes": 1412900, "repo": "freebsd" },
    { "ip": "192.168.1.10", "status": "HIT", "path": "/alpine/v3.21/main/x86_64/musl-1.2.5-r8.apk", "code": 200, "bytes": 401920, "repo": "apk" }
  ]
}
EOF

cat > "$OUT_DIR/demo.js" <<'EOF'
(function () {
  window.__PKG_CACHE_DEMO_HOST = "pkg-cache.home.arpa";
  var STORAGE_KEY = "pkg-cache.demo.v1";
  var realFetch = window.fetch.bind(window);
  var state = null;
  var initPromise = null;

  var SAMPLE_FETCHES = [
    { ip: "192.168.1.10", status: "HIT", path: "/FreeBSD:15:amd64/latest/All/sonarr-4.0.20.3014.pkg", code: 200, bytes: 44120800, repo: "freebsd" },
    { ip: "192.168.1.45", status: "HIT", path: "/FreeBSD:15:amd64/latest/All/gitea-1.28.4.pkg", code: 200, bytes: 38910200, repo: "freebsd" },
    { ip: "192.168.1.10", status: "HIT", path: "/FreeBSD:15:amd64/latest/All/llvm19-19.1.7_1.pkg", code: 200, bytes: 142819200, repo: "freebsd" },
    { ip: "192.168.1.10", status: "HIT", path: "/debian/pool/main/o/openssl/libssl3t64_3.4.0-2_amd64.deb", code: 200, bytes: 2412800, repo: "apt" },
    { ip: "192.168.1.42", status: "MISS", path: "/FreeBSD:15:amd64/latest/All/vaultwarden-1.37.2_1.pkg", code: 200, bytes: 28412000, repo: "freebsd" },
    { ip: "192.168.1.10", status: "HIT", path: "/fedora/releases/43/Everything/x86_64/os/Packages/k/kernel-core-6.13.5.rpm", code: 200, bytes: 18912400, repo: "dnf" },
    { ip: "192.168.1.10", status: "HIT", path: "/alpine/v3.21/community/x86_64/ca-certificates-20241121-r1.apk", code: 200, bytes: 294120, repo: "apk" }
  ];

  function save() {
    if (!state) return;
    try { sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (e) {}
  }

  function ensureState() {
    if (state) return Promise.resolve(state);
    if (initPromise) return initPromise;
    try {
      var raw = sessionStorage.getItem(STORAGE_KEY);
      if (raw) {
        state = JSON.parse(raw);
        return Promise.resolve(state);
      }
    } catch (e) {}
    initPromise = Promise.all([
      realFetch("repos.json", { cache: "no-cache" }).then(function (r) { return r.json(); }),
      realFetch("stats.json", { cache: "no-cache" }).then(function (r) { return r.json(); })
    ]).then(function (pair) {
      var now = Math.floor(Date.now() / 1000);
      var stats = pair[1];
      var age = Math.max(86400, stats.generated - stats.since);
      stats.generated = now;
      stats.started = now - age;
      stats.since = now - age;
      state = { repos: pair[0], stats: stats, cursor: 0 };
      save();
      return state;
    });
    return initPromise;
  }

  window.fetch = function (input, init) {
    var url = typeof input === "string" ? input : (input && input.url) || "";
    var clean = url.split("?")[0];
    if (clean === "repos.json" || clean.endsWith("/repos.json")) {
      return ensureState().then(function (s) {
        return new Response(JSON.stringify(s.repos), { status: 200, headers: { "Content-Type": "application/json" } });
      });
    }
    if (clean === "stats.json" || clean.endsWith("/stats.json")) {
      return ensureState().then(function (s) {
        s.stats.generated = Math.floor(Date.now() / 1000);
        return new Response(JSON.stringify(s.stats), { status: 200, headers: { "Content-Type": "application/json" } });
      });
    }
    return realFetch(input, init);
  };

  function simulateFetch() {
    ensureState().then(function (s) {
      var item = SAMPLE_FETCHES[s.cursor % SAMPLE_FETCHES.length];
      s.cursor += 1;
      if (!s.repos[item.repo]) return;
      var key = item.status.toLowerCase();
      s.stats.requests[key] = (s.stats.requests[key] || 0) + 1;
      s.stats.requests.total += 1;
      s.stats.bytes[key] = (s.stats.bytes[key] || 0) + item.bytes;
      s.stats.bytes.total += item.bytes;
      if (key === "miss") {
        s.stats.cache.bytes += item.bytes;
        s.stats.cache.objects += 1;
      }
      var fam = s.stats.repos[item.repo] || { requests: 0, cached: 0, bytes: 0, cached_bytes: 0 };
      fam.requests += 1;
      fam.bytes += item.bytes;
      if (key !== "miss") {
        fam.cached += 1;
        fam.cached_bytes += item.bytes;
      }
      s.stats.repos[item.repo] = fam;
      var cl = s.stats.clients.find(function (c) { return c.ip === item.ip; });
      if (cl) {
        cl.requests += 1;
        cl.bytes += item.bytes;
      }
      s.stats.recent.unshift(item);
      if (s.stats.recent.length > 12) s.stats.recent.length = 12;
      save();
      if (typeof window.refresh === "function") window.refresh();
    });
  }

  function showInlinePreview(title, text) {
    var old = document.getElementById("pkg-cache-demo-modal");
    if (old) old.remove();
    var dlg = document.createElement("dialog");
    dlg.id = "pkg-cache-demo-modal";
    dlg.style.cssText = "max-width:680px;width:calc(100% - 32px);border:1px solid var(--border);border-radius:10px;background:var(--card);color:var(--fg-body);padding:16px";
    dlg.innerHTML =
      '<div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px">' +
      '<strong style="color:var(--fg)">' + title + '</strong>' +
      '<button type="button" id="pkg-cache-demo-close" style="border:1px solid var(--border);background:transparent;color:var(--fg-body);border-radius:6px;padding:3px 10px;cursor:pointer">Close</button>' +
      "</div>" +
      '<pre style="margin:0;max-height:60vh;overflow:auto;background:var(--inset);border:1px solid var(--border);border-radius:6px;padding:12px;font-size:12px;line-height:1.5"></pre>';
    dlg.querySelector("pre").textContent = text;
    document.body.appendChild(dlg);
    dlg.querySelector("#pkg-cache-demo-close").addEventListener("click", function () { dlg.close(); dlg.remove(); });
    dlg.addEventListener("click", function (ev) { if (ev.target === dlg) { dlg.close(); dlg.remove(); } });
    dlg.showModal();
  }

  function mountControls() {
    var style = document.createElement("style");
    style.textContent =
      "main { padding-bottom: 72px !important; }\n" +
      "#families .chip { cursor: pointer; border: 1px solid transparent; transition: border-color .15s; }\n" +
      "#families .chip:hover { border-color: var(--accent); }";
    document.head.appendChild(style);

    var families = document.getElementById("families");
    if (families) {
      var hintP = families.nextElementSibling;
      if (hintP && hintP.classList.contains("hint")) {
        hintP.textContent += " Click On or Off above to toggle a repository family in this demo.";
      }
      families.addEventListener("click", function (e) {
        var chip = e.target.closest(".chip");
        if (!chip) return;
        var rowEl = chip.parentElement;
        var rows = Array.prototype.slice.call(families.children);
        var idx = rows.indexOf(rowEl);
        var keys = ["freebsd", "apt", "dnf", "apk", "pacman"];
        var k = keys[idx];
        if (!k) return;
        ensureState().then(function (s) {
          s.repos[k] = !s.repos[k];
          save();
          if (typeof window.loadRepos === "function") window.loadRepos();
        });
      });
    }

    var footer = document.querySelector("footer");
    if (footer) {
      footer.addEventListener("click", function (e) {
        var a = e.target.closest("a");
        if (!a) return;
        var href = a.getAttribute("href");
        if (href === "stats.json") {
          e.preventDefault();
          ensureState().then(function (s) {
            showInlinePreview("GET /stats.json", JSON.stringify(s.stats, null, 2));
          });
        } else if (href === "healthz") {
          e.preventDefault();
          showInlinePreview("GET /healthz", "pkg-cache ok\n");
        }
      });
    }

    var isProd = location.hostname === "daemonless.io";
    var fjordUrl = isProd
      ? "https://fjord.daemonless.io/demo/#/stacks/pkg-cache"
      : location.origin + "/demo/#/stacks/pkg-cache";
    var proxyUrl = isProd
      ? "https://daemonless.io/reverse-proxy/demo/"
      : location.origin + "/reverse-proxy/demo/";

    var pill = document.createElement("div");
    pill.id = "pkg-cache-demo-pill";
    pill.setAttribute("role", "note");
    pill.style.cssText = [
      "position:fixed",
      "right:16px",
      "bottom:12px",
      "z-index:25",
      "display:flex",
      "align-items:center",
      "gap:8px",
      "padding:5px 10px",
      "border-radius:9999px",
      "font-size:12px",
      "line-height:1.3",
      "background:var(--card)",
      "color:var(--muted)",
      "border:1px solid var(--border)",
      "box-shadow:0 4px 14px rgba(0,0,0,0.28)"
    ].join(";");

    var dot = document.createElement("span");
    dot.style.cssText = "width:7px;height:7px;border-radius:9999px;background:var(--accent);flex-shrink:0";
    pill.appendChild(dot);

    var label = document.createElement("span");
    label.textContent = "Simulated cache";
    pill.appendChild(label);

    var simBtn = document.createElement("button");
    simBtn.type = "button";
    simBtn.textContent = "+ Fetch";
    simBtn.title = "Simulate a package fetch hitting the cache";
    simBtn.style.cssText = "padding:1px 7px;border-radius:9999px;border:1px solid var(--border);background:transparent;color:var(--accent);cursor:pointer;font-size:11px;font-weight:600";
    simBtn.addEventListener("click", simulateFetch);
    pill.appendChild(simBtn);

    var linkCss = "color:var(--fg-body);text-decoration:underline;text-underline-offset:2px";

    var fjordLink = document.createElement("a");
    fjordLink.href = fjordUrl;
    fjordLink.textContent = "Fjord";
    fjordLink.style.cssText = linkCss;
    pill.appendChild(fjordLink);

    var proxyLink = document.createElement("a");
    proxyLink.href = proxyUrl;
    proxyLink.textContent = "Proxy";
    proxyLink.style.cssText = linkCss;
    pill.appendChild(proxyLink);

    var docsLink = document.createElement("a");
    docsLink.href = "https://daemonless.io/pkg-cache/";
    docsLink.textContent = "Docs";
    docsLink.style.cssText = linkCss;
    pill.appendChild(docsLink);

    var resetBtn = document.createElement("button");
    resetBtn.type = "button";
    resetBtn.textContent = "Reset";
    resetBtn.style.cssText = "padding:1px 7px;border-radius:9999px;border:1px solid var(--border);background:transparent;color:var(--fg-body);cursor:pointer;font-size:11px";
    resetBtn.addEventListener("click", function () {
      if (!window.confirm("Reset the demo and discard simulated changes in this tab?")) return;
      try { sessionStorage.removeItem(STORAGE_KEY); } catch (e) {}
      location.reload();
    });
    pill.appendChild(resetBtn);

    document.body.appendChild(pill);

    setInterval(function () {
      if (!document.hidden) simulateFetch();
    }, 10000);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", mountControls, { once: true });
  } else {
    mountControls();
  }
})();
EOF

python3 - "$WWW_DIR/index.html" "$OUT_DIR/index.html" <<'PY'
import pathlib, sys
src, dst = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
html = src.read_text(encoding="utf-8")
needle = "<script>\n  const $ = id =>"
assert needle in html, "expected main script marker in index.html"
html = html.replace(needle, '<script src="demo.js"></script>\n' + needle, 1)
dst.write_text(html, encoding="utf-8")
PY

echo "Built pkg-cache static demo in $OUT_DIR"
