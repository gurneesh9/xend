// Cross-Origin Isolation service worker.
// Patches COOP + COEP headers on every response so SharedArrayBuffer
// (required by flutter_rust_bridge Wasm) is available on web.
// Source pattern: https://fzyzcjy.github.io/flutter_rust_bridge/manual/miscellaneous/web-cross-origin

self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (event) => event.waitUntil(clients.claim()));

self.addEventListener("fetch", (event) => {
  // Skip cross-origin requests that can't be intercepted.
  if (
    event.request.cache === "only-if-cached" &&
    event.request.mode !== "same-origin"
  ) {
    return;
  }

  event.respondWith(
    fetch(event.request)
      .then((response) => {
        // Don't patch opaque (cross-origin no-cors) responses — they're
        // already restricted and patching headers would break them.
        if (response.type === "opaque") return response;

        const newHeaders = new Headers(response.headers);
        newHeaders.set("Cross-Origin-Opener-Policy", "same-origin");
        newHeaders.set("Cross-Origin-Embedder-Policy", "require-corp");

        return new Response(response.body, {
          status: response.status,
          statusText: response.statusText,
          headers: newHeaders,
        });
      })
      .catch((e) => {
        console.warn("[coi] fetch failed:", e);
        return fetch(event.request);
      })
  );
});
