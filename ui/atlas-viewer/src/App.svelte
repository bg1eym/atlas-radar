<script>
const ATLAS_PUBLIC_BASE = import.meta.env.VITE_ATLAS_PUBLIC_DATA_BASE;
const USE_ATLAS_PUBLIC = !!ATLAS_PUBLIC_BASE && typeof window !== "undefined" && !["localhost","127.0.0.1"].includes(window.location.hostname);

  import RunBrowser from "./RunBrowser.svelte";
  import DashboardView from "./Dashboard/DashboardView.svelte";
  import DebugPanel from "./DebugPanel.svelte";
  import { fetchWithMeta } from "./api.js";
  import { isPublicData, getLatestUrl, getIndexUrl } from "./config.js";

  let selectedRunId = $state(null);
  let runs = $state([]);
  let debugMode = $state(false);
  let debugInfo = $state({});
  let refreshTrigger = $state(0);
  let loadedItemCount = $state(null);

  const selectedRunMeta = $derived(runs.find((r) => r.run_id === selectedRunId) ?? null);

  $effect(() => {
    if (typeof window !== "undefined") {
      debugMode = new URLSearchParams(window.location.search).get("debug") === "1";
      const hash = window.location.hash.slice(1);
      const m = hash.match(/^\/?run\/([^/]+)/);
      if (m && m[1]) selectedRunId = m[1];
    }
  });

  $effect(() => {
    selectedRunId;
    loadedItemCount = null;
  });

  async function loadRuns() {
    try {
      if (debugMode) {
        const url = isPublicData() ? getIndexUrl() : "/api/atlas/";
        const meta = await fetchWithMeta(url || "/api/atlas/", { as: "json" });
        if (meta) {
          debugInfo = { ...debugInfo, runs: { url: meta.url, status: meta.status, contentType: meta.contentType, bodyPreview: meta.bodyPreview } };
          runs = (meta.data?.runs ?? []).map((r) => (typeof r === "string" ? { run_id: r } : r));
        }
      } else if (isPublicData() && getLatestUrl()) {
        const latestUrl = getLatestUrl();
        const latestRes = await fetch(latestUrl + (latestUrl.includes("?") ? "&" : "?") + "v=" + Date.now());
        const latest = latestRes.ok ? await latestRes.json() : null;
        const runIdFromLatest = latest?.run_id;
        const indexUrl = getIndexUrl();
        const indexRes = indexUrl ? await fetch(indexUrl + (indexUrl.includes("?") ? "&" : "?") + "v=" + Date.now()) : null;
        const indexData = indexRes?.ok ? await indexRes.json() : { runs: [] };
        runs = (indexData.runs ?? []).map((r) => (typeof r === "string" ? { run_id: r } : r));
        if (runIdFromLatest && !runs.some((x) => x.run_id === runIdFromLatest)) {
          runs = [{ run_id: runIdFromLatest, published_at: latest?.published_at }].concat(runs);
        }
        if (runIdFromLatest && !selectedRunId) {
          selectedRunId = runIdFromLatest;
          if (typeof window !== "undefined") window.location.hash = `#/run/${runIdFromLatest}`;
        }
        if (runs.length > 0 && !selectedRunId) selectedRunId = runs[0].run_id;
      } else {
        const v = `?v=${Date.now()}`;
        let loadedRuns = [];
        if (USE_ATLAS_PUBLIC && ATLAS_PUBLIC_BASE) {
          try {
            const idx = await (await fetch(`${ATLAS_PUBLIC_BASE}/index.json${v}`)).json();
            const latest = await (await fetch(`${ATLAS_PUBLIC_BASE}/latest.json${v}`)).json();
            const ids = Array.isArray(idx) ? idx : (idx?.runs ?? []);
            loadedRuns = ids.map((x) => (typeof x === "string" ? { run_id: x } : { run_id: String(x.run_id ?? x) }));
            if (latest?.run_id && !loadedRuns.find((r) => r.run_id === latest.run_id)) {
              loadedRuns.unshift({ run_id: String(latest.run_id), published_at: latest?.published_at });
            }
          } catch {
            loadedRuns = [];
          }
        } else {
          const r = await fetch(`/api/atlas/${v}`);
          const data = await r.json();
          loadedRuns = data.runs ?? [];
        }
        runs = loadedRuns.filter((run) => !(run.run_id || "").startsWith("ui-smoke-"));
        if (runs.length > 0 && !selectedRunId) selectedRunId = runs[0].run_id;
      }
      if (debugMode && selectedRunId) {
        debugInfo = { ...debugInfo, runId: selectedRunId };
      }
    } catch (e) {
      runs = [];
    }
  }

  $effect(() => {
    loadRuns();
  });

  function onSelectRun(id) {
    selectedRunId = id;
    if (typeof window !== "undefined") window.location.hash = `#/run/${id}`;
    if (debugMode) {
      debugInfo = { ...debugInfo, runId: id };
    }
  }

  function onRefresh() {
    refreshTrigger++;
    loadRuns();
  }
</script>

<div class="app">
  <aside class="sidebar">
    <h1>Atlas Radar</h1>
    <RunBrowser {runs} {selectedRunId} selectedRunItemCount={loadedItemCount} onSelect={onSelectRun} onRefresh={onRefresh} />
  </aside>
  <main class="main">
    {#if debugMode}
      <DebugPanel {debugInfo} />
    {/if}
    {#if selectedRunId}
      <DashboardView
        runId={selectedRunId}
        runMeta={selectedRunMeta}
        refreshTrigger={refreshTrigger}
        {debugMode}
        {debugInfo}
        onRunDataLoaded={(data) => { loadedItemCount = data?.itemCount ?? null; }}
        onDebugUpdate={(slot, info) => {
          debugInfo = { ...debugInfo, [slot]: info };
        }}
      />
    {:else}
      <p class="empty">Select a run from the sidebar</p>
    {/if}
  </main>
</div>

<style>
  .app {
    display: flex;
    height: 100vh;
    font-family: system-ui, sans-serif;
  }
  .sidebar {
    width: 280px;
    border-right: 1px solid var(--border);
    overflow-y: auto;
    background: var(--surface);
  }
  .main {
    flex: 1;
    overflow: auto;
    padding: 0;
  }
  .empty {
    color: var(--text-muted);
    padding: 2rem;
    font-size: 0.8rem;
  }
  h1 {
    font-size: 0.9rem;
    padding: 0.75rem 1rem;
    margin: 0;
    border-bottom: 1px solid var(--border);
    font-weight: 700;
    letter-spacing: 0.05em;
  }
</style>
