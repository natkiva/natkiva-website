#!/bin/bash
# Fails if the site could talk to the Natkiva app or load anything from another server.
# Run from anywhere: bash check.sh
cd "$(dirname "$0")" || exit 2
fail=0
hit() { echo "FAIL: $1"; echo "$2" | sed 's/^/    /'; fail=1; }
look() { grep -rnE "$2" site 2>/dev/null; }

# 1. any natkiva.com subdomain (the site itself is the bare natkiva.com)
out=$(look x '[A-Za-z0-9-]+\.natkiva\.com'); [ -n "$out" ] && hit "natkiva.com subdomain referenced in site/" "$out"
out=$(grep -nE '[A-Za-z0-9-]+\.natkiva\.com' netlify.toml | grep -v 'www\.natkiva\.com'); [ -n "$out" ] && hit "natkiva.com subdomain in netlify.toml" "$out"

# 2. app paths and anything that sends data from the browser
out=$(look x '(href|src|action)="/(lead|rest|auth|functions|storage|login|app-pass)([/"?#.]|$)'); [ -n "$out" ] && hit "link or post to an app path" "$out"
out=$(look x 'fetch\(|XMLHttpRequest|sendBeacon|WebSocket|EventSource|supabase|/functions/v1|/rest/v1|/auth/v1|apikey|api_key|Bearer '); [ -n "$out" ] && hit "network call or key in site/" "$out"

# 3. remote scripts, styles, fonts, images, frames, trackers
out=$(look x '<script[^>]*src="(https?:)?//'); [ -n "$out" ] && hit "remote script" "$out"
out=$(look x '<link[^>]*href="(https?:)?//' | grep -v 'rel="canonical" href="https://natkiva\.com'); [ -n "$out" ] && hit "remote <link> (stylesheet, font, preconnect, icon)" "$out"
out=$(look x '<(img|source|video|audio|iframe|embed|object)[^>]*(src|srcset|data)="(https?:)?//'); [ -n "$out" ] && hit "remote media or frame" "$out"
out=$(look x '<iframe|@import|url\(["'"'"']?(https?:)?//'); [ -n "$out" ] && hit "frame, @import or remote url() in CSS" "$out"
out=$(look x 'fonts\.googleapis|fonts\.gstatic|googletagmanager|google-analytics|gtag\(|facebook\.net|fbq\(|hotjar|segment\.(io|com)|clarity\.ms|plausible|matomo|cdn\.|unpkg|jsdelivr|cloudflare'); [ -n "$out" ] && hit "font service, tracker or CDN" "$out"

# 4. every form posts to this site
out=$(look x '<form' | grep -vE 'action="/[^/]'); [ -n "$out" ] && hit "form without a local action" "$out"

if [ $fail -eq 0 ]; then echo "check.sh: OK (no app hosts, no app paths, no remote loads, forms post locally)"; fi
exit $fail
