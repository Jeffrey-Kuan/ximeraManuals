// alt-a11y.js
//
// Gives each picture its description as real alternative text.
//
// \xmalt{...} puts the description on the page in a "Show Alt Text" block
// under the picture. That block is for people who can see the page. The
// picture itself is left without a usable name: a photo arrives with
// alt="PIC", and a drawn picture (TikZ, an inline <svg>) with no name at
// all, so a screen reader says "PIC" or reads loose labels from inside the
// drawing.
//
// This file copies the description to where a screen reader looks for it:
//   * a photo (<img>) gets it as its alt attribute;
//   * a drawing (<svg>) gets role="img" and aria-label;
//   * Ximera's wrapper around an image, which claims role="img" itself and
//     points at a label that does not exist, stops being an image: the
//     picture inside it carries the description, once.
// The "Show Alt Text" block stays as it is.
//
// A description is given to the nearest picture before it, and each picture
// takes one description only.
//
// Each picture also gets a link, "Open this picture in a new tab" (see
// openLink below).
//
// Loaded by answer-a11y.js.

const described = new WeakSet();
const used = new WeakSet();

function pictures() {
  const root = document.querySelector('main') || document.body;
  return [...root.querySelectorAll('img, svg')].filter(
    (el) => !el.closest('mjx-container, button, summary, .ximera-chrome, nav, header')
  );
}

function describe(details) {
  if (described.has(details)) return;
  const summary = details.querySelector('summary');
  if (!summary || !/alt text/i.test(summary.textContent)) return;
  const copy = details.cloneNode(true);
  copy.querySelector('summary').remove();
  copy.querySelectorAll('mjx-assistive-mml').forEach((n) => n.remove());
  const text = copy.textContent.replace(/\s+/g, ' ').trim();
  if (!text) return;

  // The nearest picture that comes before this block and is not yet described.
  let target = null;
  for (const pic of pictures()) {
    const before = pic.compareDocumentPosition(details) & Node.DOCUMENT_POSITION_FOLLOWING;
    if (before && !used.has(pic)) target = pic;
    if (!before) break;
  }
  if (!target) return;
  described.add(details);
  used.add(target);

  if (target.tagName.toLowerCase() === 'img') {
    target.alt = text;
  } else {
    target.setAttribute('role', 'img');
    target.setAttribute('aria-label', text);
  }
  const wrapper = target.closest('.image-environment[role="img"]');
  if (wrapper) {
    const ref = wrapper.getAttribute('aria-labelledby');
    if (!ref || !document.getElementById(ref)) {
      // The wrapper says it is an image and points at a label that does
      // not exist. The picture inside now has the description, so the
      // wrapper stops being an image: one picture, one description, and
      // the "Show Alt Text" block is no longer inside an image.
      wrapper.removeAttribute('aria-labelledby');
      wrapper.removeAttribute('role');
    }
  }
}

// A link under each picture that opens the picture by itself in a new tab.
// On the page a picture is never wider than the text (src/custom.css), so a
// wide drawing is scaled down and its labels can get small. In a tab of its
// own it has its full size, and can be enlarged and scrolled both ways.
// A photo's link goes to its file. A drawing is part of the page, not a file,
// so its link goes to a copy of the drawing made here.
const linked = new WeakSet();

function openLink(pic) {
  if (linked.has(pic)) return;
  let href;
  if (pic.tagName.toLowerCase() === 'img') {
    href = pic.currentSrc || pic.src;
  } else {
    const copy = pic.cloneNode(true);
    copy.removeAttribute('style');
    if (!copy.getAttribute('xmlns')) copy.setAttribute('xmlns', 'http://www.w3.org/2000/svg');
    const xml = new XMLSerializer().serializeToString(copy);
    href = URL.createObjectURL(new Blob([xml], { type: 'image/svg+xml' }));
  }
  if (!href) return;
  linked.add(pic);
  const p = document.createElement('p');
  p.className = 'xm-open-picture';
  const a = document.createElement('a');
  a.href = href;
  a.target = '_blank';
  a.rel = 'noopener';
  a.textContent = 'Open this picture in a new tab';
  p.append(a);
  // After the picture's "Show Alt Text" block when it has one.
  const next = pic.nextElementSibling;
  const after = next && next.tagName.toLowerCase() === 'details' ? next : pic;
  after.after(p);
}

function describeAll() {
  document.querySelectorAll('details').forEach(describe);
  pictures().forEach(openLink);
}

describeAll();
new MutationObserver(describeAll).observe(document.documentElement, { childList: true, subtree: true });
