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
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |page|
  PrivacyAnalytics.apply(page)
end
