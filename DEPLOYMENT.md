# Deployment Guide - GiyaPay Headless CMS

The site is hosted on **Netlify** (free plan). Every push to `main` deploys to production, and every pull request gets its own preview URL.

Netlify detects Next.js and runs it with its Next.js runtime, so SSR, ISR (`revalidate = 30`), draft mode, middleware, the API routes and `next/image` all work without extra setup. Build settings live in [`netlify.toml`](./netlify.toml).

## One-time setup

1. Sign in at <https://app.netlify.com> with GitHub.
2. **Add new site → Import an existing project → GitHub →** `BIMS-Tech/giyapay-headless-cms`.
   - Netlify needs access to the `BIMS-Tech` organization. An org owner may need to approve the Netlify GitHub app.
   - Leave the build settings as detected. `netlify.toml` sets the build command, publish directory and Node version.
3. Before the first deploy, add the environment variables below under **Site configuration → Environment variables**. You can also fill in and run [`netlify-env-setup.sh`](./netlify-env-setup.sh).
4. Deploy. The site is served at `https://<site-name>.netlify.app`.

## Environment variables

| Variable | Required | Notes |
| --- | --- | --- |
| `CONTENTFUL_SPACE_ID` | Yes | Contentful → Settings → General settings |
| `CONTENTFUL_ACCESS_TOKEN` | Yes | Content Delivery API token |
| `CONTENTFUL_PREVIEW_ACCESS_TOKEN` | Yes | Content Preview API token |
| `CONTENTFUL_PREVIEW_SECRET` | For preview | Must match `x-contentful-preview-secret` in Contentful's preview URLs |
| `CONTENTFUL_REVALIDATE_SECRET` | For webhook | Must match the `secret` query parameter on the Contentful webhook |
| `NEXT_PUBLIC_BASE_URL` | No | Public URL for SEO metadata and the sitemap. Defaults to the Netlify site URL. Set it to the custom domain once that is live. |

## Custom domain

1. **Domain management → Add a domain** and enter the domain.
2. At the DNS provider, point the domain at Netlify using the records Netlify shows (a `CNAME` to `<site-name>.netlify.app` for `www`, and Netlify's load balancer `A` record or an `ALIAS` for the apex).
3. Netlify issues a free Let's Encrypt certificate once DNS resolves.
4. Set `NEXT_PUBLIC_BASE_URL` to the domain and redeploy.

## Update Contentful after moving hosts

Anything in Contentful that still points at the old Vercel URL has to change to the new domain:

- **Content preview URLs** (Settings → Content preview), in this format:
  `https://<your-site>/api/enable-draft?path=%2F{locale}%2F{entry.fields.slug}&x-contentful-preview-secret=<CONTENTFUL_PREVIEW_SECRET>`
  Remove any `x-vercel-protection-bypass` parameter.
- **Webhook** for on-demand revalidation (Settings → Webhooks):
  `POST https://<your-site>/api/revalidate?secret=<CONTENTFUL_REVALIDATE_SECRET>`

## Free plan limits

The free plan gets 300 credits a month. Production deploys, bandwidth, requests and serverless compute all draw from it, and Deploy Previews do not. If the credits run out, Netlify pauses the site until the next month, because the free plan cannot buy extra credits. Check usage under **Team settings → Billing → Usage**. If traffic grows past the free allowance, move to the Pro plan.

## Local build

Yarn 3.2.1 is committed in `.yarn/releases` and selected through `yarnPath` in `.yarnrc.yml`, so any installed Yarn version (including Yarn 1) runs the right one.

```bash
yarn install
yarn build
yarn start
```

## Google Cloud Run (manual only)

The older Cloud Run setup (`Dockerfile`, `deploy-cloud-run.sh`, `.github/workflows/deploy-cloud-run.yml`) is kept as a fallback. Its workflow no longer runs on push. To use it, run it from **GitHub → Actions → Deploy to Cloud Run → Run workflow**. It deploys to the `giyapay-qr-test` project and needs the `GCP_SA_KEY` and Contentful secrets set in GitHub.
