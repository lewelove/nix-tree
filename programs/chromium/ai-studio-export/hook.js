/*
 * The API key exists only in the app's own request headers. Copy it from
 * there so the export never carries a hardcoded or user-supplied key, and so
 * it always belongs to the signed-in session that is running right now.
 *
 * The app sends its RPCs through XMLHttpRequest (Angular's HttpClient), so
 * that path matters most; fetch is patched too in case that ever changes.
 *
 * Runs in the page world at document_start, before any app script.
 */
(() => {
  const HEADER = "x-goog-api-key";

  const remember = (name, value) => {
    if (typeof name === "string" && name.toLowerCase() === HEADER && value) {
      window.__aistudioApiKey = String(value);
    }
  };

  const setHeader = XMLHttpRequest.prototype.setRequestHeader;
  XMLHttpRequest.prototype.setRequestHeader = function (name, value) {
    try {
      remember(name, value);
    } catch (error) {
      // A header we cannot read must not break the page's own request.
    }
    return setHeader.call(this, name, value);
  };

  const originalFetch = window.fetch;
  window.fetch = function (input, init) {
    try {
      const headers =
        (init && init.headers) || (input instanceof Request ? input.headers : null);

      if (headers && typeof headers.get === "function") {
        remember(HEADER, headers.get(HEADER));
      } else if (headers && typeof headers === "object") {
        for (const name of Object.keys(headers)) {
          remember(name, headers[name]);
        }
      }
    } catch (error) {
      // Same here.
    }

    return originalFetch.apply(this, arguments);
  };
})();
