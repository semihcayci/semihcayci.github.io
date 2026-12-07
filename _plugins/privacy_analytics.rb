require "json"

# Umami's website ID is public, not a credential. Set these from the private
# Umami Cloud website settings. Empty values leave analytics completely disabled.
module PrivacyAnalytics
  WEBSITE_ID = "f72375bc-02ca-4dc9-9ee6-3d1fea7d8671".freeze
  SCRIPT_URL = "https://cloud.umami.is/script.js".freeze
  PUBLIC_PATHS = %w[/ /research/ /publications/ /teaching/].freeze

  def self.script(website_id = WEBSITE_ID, script_url = SCRIPT_URL)
    <<~JS
      (function () {
        "use strict";
        var websiteId = #{JSON.generate(website_id)};
        var scriptUrl = #{JSON.generate(script_url)};
        var paths = #{JSON.generate(PUBLIC_PATHS)};
        function optedOut() {
          try {
            if (localStorage.getItem("umami.disabled")) return true;
          } catch (_) {}
          var signals = [navigator.doNotTrack, window.doNotTrack, navigator.msDoNotTrack];
          return navigator.globalPrivacyControl === true || signals.some(function (value) {
            return value === "1" || value === "yes";
          });
        }
        if (!websiteId || !scriptUrl || optedOut() ||
            location.hostname !== "semihcayci.github.io" ||
            paths.indexOf(location.pathname) === -1) return;

        function start() {
          if (optedOut()) return;
          var tracker = document.createElement("script");
          tracker.src = scriptUrl;
          tracker.async = true;
          tracker.referrerPolicy = "no-referrer";
          tracker.setAttribute("data-website-id", websiteId);
          tracker.setAttribute("data-domains", "semihcayci.github.io");
          tracker.setAttribute("data-auto-track", "false");
          tracker.setAttribute("data-exclude-search", "true");
          tracker.setAttribute("data-exclude-hash", "true");
          tracker.setAttribute("data-do-not-track", "true");
          tracker.setAttribute("data-performance", "false");
          tracker.setAttribute("data-errors", "false");
          tracker.setAttribute("data-fetch-credentials", "omit");
          tracker.onload = function () {
            if (optedOut() || !window.umami || typeof window.umami.track !== "function") return;
            var referrer = "";
            try {
              var source = new URL(document.referrer);
              if (source.protocol === "https:" || source.protocol === "http:") {
                referrer = source.origin + "/";
              }
            } catch (_) {}
            // One pageview only. No query strings, fragments, screen dimensions,
            // custom visitor IDs, clicks, session replays, or error reporting.
            var result = window.umami.track({
              website: websiteId,
              hostname: location.hostname,
              url: location.pathname,
              title: document.title,
              referrer: referrer
            });
            if (result && typeof result.catch === "function") result.catch(function () {});
          };
          document.head.appendChild(tracker);
        }
        // The page finishes loading before any request to the analytics service.
        if (document.readyState === "complete") start();
        else window.addEventListener("load", start, { once: true });
      })();
    JS
  end

  def self.apply(page)
    return unless Jekyll.env == "production" && page.output_ext == ".html"
    return unless PUBLIC_PATHS.include?(page.url)
    return unless WEBSITE_ID.match?(/\A[0-9a-f-]{36}\z/i) && SCRIPT_URL.start_with?("https://")
    return if page.output.include?('id="privacy-analytics"')

    page.output = page.output.sub("</head>", %(<script id="privacy-analytics">#{script}</script></head>))
  end

  # An unlisted, untracked page for setting Umami's standard browser opt-out.
  # It has no external assets and does not change the main site's navigation.
  def self.preferences_page
    <<~HTML
      <!doctype html>
      <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <meta name="robots" content="noindex, nofollow">
        <meta name="referrer" content="no-referrer">
        <title>Analytics preferences | Semih Cayci</title>
        <style>
          * { box-sizing: border-box; }
          body { margin: 0; padding: 3rem 1.25rem; background: #fff; color: #333;
            font: 1rem/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; }
          main { max-width: 38rem; margin: 0 auto; }
          h1 { font-size: 1.8rem; line-height: 1.25; font-weight: 600; }
          .status { padding: 1rem; border: 1px solid #d5e0e8; border-radius: .4rem; background: #f7fafc; }
          .actions { display: flex; flex-wrap: wrap; gap: .75rem; margin: 1.5rem 0; }
          button { padding: .65rem 1rem; border: 1px solid #00549f; border-radius: .3rem;
            background: #00549f; color: #fff; font: inherit; cursor: pointer; }
          button.secondary { background: #fff; color: #00549f; }
          button:disabled { opacity: .5; cursor: default; }
          button:focus-visible, a:focus-visible { outline: 3px solid #00549f; outline-offset: 3px; }
          a { color: #00549f; }
          .note { color: #555; font-size: .95rem; }
        </style>
      </head>
      <body>
        <main>
          <h1>Exclude your own visits</h1>
          <p>Save a preference in this browser to keep your future visits to semihcayci.github.io out of the website's analytics.</p>
          <p id="status" class="status" role="status" aria-live="polite">Checking this browser's preference…</p>
          <div class="actions">
            <button id="exclude" type="button" disabled>Exclude this browser</button>
            <button id="include" class="secondary" type="button" disabled>Remove exclusion</button>
          </div>
          <p class="note">Set this once in each browser and on each device you use. Clearing this website's stored data removes the preference. Private browsing uses a separate, temporary setting.</p>
          <p class="note">Existing statistics are unchanged. This page itself is never tracked.</p>
          <noscript><p>JavaScript must be enabled to save this browser preference.</p></noscript>
          <p><a href="/">Back to homepage</a></p>
        </main>
        <script>
          (function () {
            "use strict";
            var status = document.getElementById("status");
            var exclude = document.getElementById("exclude");
            var include = document.getElementById("include");
            function showError() {
              status.textContent = "This browser could not save or read the preference. Allow website storage, then try again.";
              exclude.disabled = false;
              include.disabled = false;
            }
            function refresh() {
              var disabled = Boolean(localStorage.getItem("umami.disabled"));
              status.textContent = disabled
                ? "Your visits are excluded in this browser. You can browse the website normally."
                : "This browser is not excluded by this setting. Browser privacy preferences still apply.";
              exclude.disabled = disabled;
              include.disabled = !disabled;
            }
            exclude.addEventListener("click", function () {
              try {
                localStorage.setItem("umami.disabled", "1");
                if (!localStorage.getItem("umami.disabled")) throw new Error("Preference not saved");
                refresh();
              } catch (_) { showError(); }
            });
            include.addEventListener("click", function () {
              try {
                localStorage.removeItem("umami.disabled");
                if (localStorage.getItem("umami.disabled")) throw new Error("Preference not removed");
                refresh();
              } catch (_) { showError(); }
            });
            window.addEventListener("storage", function () {
              try { refresh(); } catch (_) { showError(); }
            });
            try { refresh(); } catch (_) { showError(); }
          })();
        </script>
      </body>
      </html>
    HTML
  end

  class PreferencesPage < Jekyll::Generator
    safe true

    def generate(site)
      page = Jekyll::PageWithoutAFile.new(site, site.source, "analytics-preferences", "index.html")
      page.data.merge!("layout" => nil, "sitemap" => false, "nav" => false, "search_exclude" => true)
      page.content = PrivacyAnalytics.preferences_page
      site.pages << page
    end
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |page|
  PrivacyAnalytics.apply(page)
end
