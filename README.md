# natkiva.com

The Natkiva company website: plain static HTML and CSS (one small script for the phone menu). It shows general
information about the app and collects "more information" requests. It is hosted on Netlify, on its own.

**This site must never talk to the Natkiva app or to any clinic, including test and dev.** No links into a clinic or
the console, no posts or calls to any natkiva.com subdomain or app path, no keys, and nothing loaded from another
server (fonts, scripts, styles, images, trackers). `bash check.sh` fails if any of that appears; run it before every
commit.

Ported on 2026-12-18 from the last version that lived in the app repository (r2-front-desk, commit ca2982e6,
`marketing/natkiva/`), wording unchanged.

## Layout

- `site/` is what gets published (pages, `styles.css`, `site.js`, `assets/`).
- `netlify.toml` sets the publish folder, the security headers, the www to natkiva.com redirect and the page addresses
  (`/about`, `/privacy`, `/terms`, `/platform/...` as before).
- `check.sh` is the no-connection check.

## Deploys

Netlify publishes the `site/` folder as is (no build command). Connect the Netlify site to this repository; each push
to the main branch publishes. Nothing else is deployed.

## Contact form

The Contact page form is a Netlify Form named `contact` (fields: name, practice, email, phone, message; a hidden
spam-trap field). Submissions go to the Netlify dashboard: Site, then Forms, then `contact`. Email notifications for
new submissions are set by the owner in Netlify (Site configuration, then Notifications, then Form submission
notifications). The form asks people not to include patient information.

## DNS at GoDaddy

When the site is created in Netlify and natkiva.com is added as its custom domain (Domain management), Netlify shows
the exact records. In general:

- `natkiva.com` (the apex, host `@`): an A record (or ALIAS/ANAME) pointing at Netlify's load balancer address.
- `www.natkiva.com` (host `www`): a CNAME pointing at the Netlify site's own address (`<site-name>.netlify.app`).

Use the values Netlify gives, remove any older A/CNAME records for `@` and `www` that point elsewhere, and leave the
other subdomains' records alone. Then let Netlify issue the HTTPS certificate.
