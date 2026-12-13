// Both scripts are deferred. Configure Globe before the CDN script runs.
const wrapper = document.querySelector('.gtranslate_wrapper');
const source = document.documentElement.lang;
const compact = window.matchMedia('(max-width: 760px)').matches;
window.gtranslateSettings = {
    default_language: source,
    native_language_names: true,
    detect_browser_language: true,
    languages: [...new Set([
        source, 'en', 'pl', 'de', 'fr', 'it', 'es', 'pt', 'nl', 'el', 'ro',
        'uk', 'sk', 'cs', 'hu', 'tr', 'ja', 'ko', 'zh-CN', 'zh-TW'
    ])],
    globe_color: getComputedStyle(document.documentElement).getPropertyValue('--accent').trim(),
    globe_size: compact ? 30 : 40,
    flag_size: compact ? 24 : 32,
    horizontal_position: 'inline',
    wrapper_selector: '.gtranslate_wrapper'
};

document.querySelectorAll('pre, code').forEach(element => {
    element.translate = false;
    element.classList.add('notranslate');
});

// Globe's preload handler treats a second focus or pointer event as a callback.
for (const type of ['focusin', 'pointerenter']) {
    wrapper.addEventListener(type, event => {
        if (window.gt_translate_script) event.stopImmediatePropagation();
    });
}

window.addEventListener('error', event => {
    if (event.target === window.gt_translate_script) wrapper.classList.add('unavailable');
}, true);

document.addEventListener('DOMContentLoaded', () => {
    const globe = wrapper.querySelector('.gglobe');
    if (!globe) return;

    // Globe inserts a clickable span after the language links.
    wrapper.prepend(globe);
    globe.tabIndex = 0;
    globe.setAttribute('role', 'button');
    globe.setAttribute('aria-label', wrapper.dataset.label);
    globe.setAttribute('aria-expanded', 'false');
    wrapper.querySelectorAll('a[data-gt-lang]').forEach(link => {
        link.setAttribute('aria-label', link.title);
        link.lang = link.dataset.gtLang;
        link.querySelector('img')?.setAttribute('alt', '');
    });
    globe.addEventListener('click', () => {
        globe.setAttribute('aria-expanded', globe.getAttribute('aria-expanded') !== 'true');
    });
    document.addEventListener('click', () => globe.setAttribute('aria-expanded', 'false'));
    wrapper.addEventListener('keydown', event => {
        if (event.target === globe && ['Enter', ' '].includes(event.key)) {
            event.preventDefault();
            globe.click();
        } else if (event.key === 'Escape' && globe.getAttribute('aria-expanded') === 'true') {
            globe.click();
            globe.focus();
        }
    });
});
