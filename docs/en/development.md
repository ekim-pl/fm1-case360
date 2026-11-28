# Maintain the configurator and site

## Add a UI translation

Copy the `pl` or `zh` catalog in `web/translations.js` under a new BCP 47
language tag, translate the values, and add the same tag to the language
selector in `web/index.html`. Keep the English message keys. Missing strings
fall back to English. Static labels use `data-i18n` or `data-i18n-label`.
Dynamic labels use the same lookup via `t()`. File and API identifiers stay
stable across languages.

## Rebuild the offline site

Edit the Pages sources in `website/en/`. From the repository root, run `ekim-pages build --out docs/site` with the template revision in `website/template-version.txt`. Open `docs/site/index.html` to check the result. The English Markdown guides live in `docs/en/`.
