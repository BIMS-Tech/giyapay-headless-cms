#!/bin/bash
# Sets the site's environment variables on Netlify.
# Requires the Netlify CLI (`npm i -g netlify-cli`), `netlify login`, and `netlify link` run in this folder.
# Replace the placeholder values with the real ones before running. Do not commit real values.

set -e

# Contentful (Settings → API keys in Contentful)
netlify env:set CONTENTFUL_SPACE_ID "your-space-id-here"
netlify env:set CONTENTFUL_ACCESS_TOKEN "your-delivery-token-here"
netlify env:set CONTENTFUL_PREVIEW_ACCESS_TOKEN "your-preview-token-here"

# Must match the secret in Contentful's content preview URLs (`x-contentful-preview-secret=...`)
netlify env:set CONTENTFUL_PREVIEW_SECRET "your-preview-secret-here"

# Must match the `secret=...` query parameter on the Contentful webhook that calls /api/revalidate
netlify env:set CONTENTFUL_REVALIDATE_SECRET "your-revalidate-secret-here"

# Public site URL used for SEO metadata and the sitemap. Leave unset to use the Netlify URL.
# netlify env:set NEXT_PUBLIC_BASE_URL "https://www.giyapay.com"

echo "Environment variables set. Trigger a new deploy so the build picks them up."
