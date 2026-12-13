// math-a11y.js -- numbered equations for screen readers.
//
// Loaded by answer-a11y.js.
//
// MathJax keeps a hidden copy of each formula as MathML, which a screen
// reader reads (NVDA hands it to MathCAT). In that copy a numbered equation
// is a table, even an equation of one line, and its row is an <mlabeledtr>:
// a row whose first cell is the equation's number. MathCAT does not read
// such a row: NVDA said "error speaking math" for every numbered equation.
//
// So, in the hidden copy only (what is shown on the screen is not touched):
//
//   * An equation of one row is no table any more: the copy holds just the
//     formula, as for \[ ... \]. Its number is said in words before it,
//     "Equation 1", the name its links have too (links-a11y.js).
//   * A table of several rows (align) stays a table; each <mlabeledtr>
//     becomes an ordinary row, <mtr>, with the number still its first cell.
//
// The changed formula goes into the page as a new <math> element. A browser
// hands a screen reader the MathML of a <math> element as one piece of
// text, and may have made that text already, with the old row in it; a
// change deep inside does not make it again. A new element does.
//
// MathJax writes the copy again when it lays a formula out again (a window
// made narrower, for one), so the page is watched for new copies.

const MATHML = 'http://www.w3.org/1998/Math/MathML';

// "(1)" -> "Equation 1"
function equationName(labelCell) {
  const shown = labelCell.textContent.trim();
  const m = shown.match(/^\((.*)\)$/);
  return 'Equation ' + (m ? m[1] : shown);
}

function fix(math) {
  const fresh = math.cloneNode(true);
  const table = fresh.querySelector('mtable');
  const rows = table ? [...table.children] : [];
  const only = rows.length === 1 ? rows[0] : null;
  let name = null;

  if (only && only.localName === 'mlabeledtr' && only.children.length === 2
      && table.parentNode === fresh) {
    // One row, the number and one cell: the formula alone.
    const [label, cell] = only.children;
    name = equationName(label);
    table.replaceWith(...cell.childNodes);
  } else {
    for (const row of fresh.querySelectorAll('mlabeledtr')) {
      const mtr = document.createElementNS(MATHML, 'mtr');   // a bare row
      while (row.firstChild) mtr.appendChild(row.firstChild);
      row.replaceWith(mtr);
    }
  }

  math.replaceWith(fresh);
  if (name) {
    // The hidden copy's box (mjx-assistive-mml) is not shown, so these
    // words are for screen readers only.
    const words = document.createElement('span');
    words.className = 'xm-equation-name';
    words.textContent = name + '. ';
    fresh.before(words);
  }
}

function fixAll() {
  const maths = new Set();
  for (const row of document.querySelectorAll('mjx-assistive-mml mlabeledtr')) {
    const math = row.closest('math');
    if (math) maths.add(math);
  }
  for (const math of maths) fix(math);
}

function start() {
  fixAll();
  new MutationObserver(fixAll).observe(document.body, { childList: true, subtree: true });
}

if (document.body) start();
else document.addEventListener('DOMContentLoaded', start);
