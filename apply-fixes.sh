#!/usr/bin/env bash
#
# apply-fixes.sh — Re-apply custom fixes after a new Froala release.
#
# Fixes applied:
#   1. core bundles      — imageOutputSize leaves an image's own width/height
#                          attributes alone (hasAttribute() check)
#   2. word_paste.min.js — Preserve "data-fr-image-pasted" during paste cleanup
#   3. dark.css          — Remove unscoped .fr-clearfix / .fr-hide-by-clipping rules
#   4. dark.min.css      — Same as above (minified version)
#   5. image.min.js      — Re-mark pasted images after cleanup so uploads always run
#   6. image.min.js      — Avoid S3 key collisions during simultaneous image uploads
#   7. S3 image bundles  — Honor an exact server-signed S3 key when supplied
#   8. core bundles      — Format a text selection inside one selected table cell
#                          instead of overwriting it
#   9. url bundles       — Give a typed www./bare-domain link a real scheme, not "//"
#  10. link bundles      — Open Link opens a new tab and leaves the link's target alone
#  11. link bundles      — Put the caret after a link inserted at the caret
#  12. core bundles      — Redo first saves typing that is still waiting for its
#                          undo step (undo does upstream since 5.6.1)
#  13. core bundles      — Enter at the end of a formatted P/DIV keeps its formatting
#                          (ENTER_BR)
#  14. colors bundles    — Enter in the HEX field applies the colour
#  15. lists bundles     — The list type "Default" resets the markers
#  16. core bundles      — Style inlining scores the selector that matched (selector
#                          lists, :where)
#  17. image bundles     — An image copied in a browser is uploaded from the clipboard
#  18. image + core bundles — A handle resize writes the new width/height
#                          attributes, in whole pixels
#  19. table bundles     — Table properties keeps an unaligned table where it was
#  20. core bundles      — Style inlining keeps properties the browser lacks (mso-*)
#  21. image bundles     — A resize starts from the image's own width, so Cmd/Ctrl+-
#                          shrinks it and a drag doesn't grow it by 2px
#  22. line_breaker bundles — The "+" shows between two touching tables
#  23. line_breaker bundles — The "+" below an inline image adds a line under it
#  24. table bundles     — The table hover outline is never saved
#  25. table bundles     — Back/Escape on the Insert table grid keeps the caret
#  26. image bundles     — Escape on a selected image doesn't reach a dialog around
#                          the editor
#  27. link bundles      — Insert with an empty URL keeps the popup open, field marked
#  28. emoticons bundles — A flag is saved without a zero-width joiner
#  29. word_paste bundles — A paragraph border (Outlook's line above "From:")
#                          survives the unwrap of its div
#  30. core + AI bundles — The AI popup stays on screen: not flipped above the
#                          editor (dialogs, editors low on a page), top kept below
#                          the window's and scroll box's top
#  31. AI bundles        — Esc in the AI popup closes it, and not the dialog around it
#  32. core bundles      — An expanded "more" row is as tall as its buttons' real
#                          lines (AI Assist was cut off at 386–404px)
#  33. core bundles      — A shortcut whose command has no toolbar button runs the
#                          plugin command with the editor (no TypeError)
#  34. core bundles      — A Safari/Apple Mail/Notes copy (caret-color) is not taken
#                          for Word
#  35. core bundles      — The selection actions popup doesn't take the focus back
#                          from the toolbar (Alt+F10 with words selected)
#  36. (upstream since 5.6.1) keys.forceUndo clears its typing timer handle, so
#                          undo stops saving a step every time
#  37. core bundles      — Formatting into a non-editable wrapper of blocks
#                          (<signature>) no longer recurses until the stack overflows
#  38. core bundles      — Formatting met from outside goes around a non-editable
#                          wrapper of blocks instead of wrapping it (Select All +
#                          Bold no longer bolds the whole signature)
#  39. image bundles     — An image copied in Safari or Apple Mail (caret-color) is
#                          uploaded from the clipboard, not taken for OneNote
#  40. AI bundles        — Enter in the AI prompt asks a follow-up typed under a
#                          suggestion; on an empty prompt it inserts the suggestion
#  41. AI bundles        — The AI popup is moved up when the answer makes it tall
#                          (editors low on a page or in a dialog kept Insert below
#                          the window)
#  42. find_and_replace bundles — Find and Replace opens inside the editor, at its
#                          right edge (it took the window's x for the toolbar's,
#                          so it ran past an editor that isn't at the page's left)
#  43. core bundles      — Style inlining leaves out the editing area's own rules
#                          (.fr-element): saved images no longer get its 1px padding
#  44. core bundles      — Style inlining keeps its record of each element's
#                          properties per element, not one per kind of element
#  45. core bundles      — imageOutputSize writes no height="auto" for an image
#                          styled height: auto
#  46. core bundles      — Two lists side by side that look the same are joined
#                          (a pasted list's data-pasted, list-style-type or
#                          top/bottom margins kept them apart)
#  47. core bundles      — A cell selected by a click formats the text the caret
#                          or selection is in, not the whole cell (or nothing)
#  48. lists bundles     — A list command leaves a non-editable wrapper of blocks
#                          (<signature>) alone
#  49. core bundles      — html.wrap puts the selection back only where its
#                          offsets fit (no IndexSizeError on a selection that
#                          ends in another node)
#  50. core bundles      — html.wrap (ENTER_BR) splits an inline wrapper that
#                          spans lines at its <br>s, so a block command works on
#                          the line it is given
#  51. core bundles      — paste.clean called by a plugin takes its own undo
#                          snapshot (a null step broke undo on the next paste)
#  52. image bundles     — An image taken out of the styled span it was pasted
#                          in leaves no empty span behind (Word for the web's
#                          sized, grey image box beside each logo)
#  53. image bundles     — A copy with text or several pictures, and the
#                          pictures as files, pastes all of it (only the first
#                          file was pasted: the text and other pictures lost)
#  54. core bundles      — An event aimed at a text node reaches Froala's
#                          delegated handlers from its element (it threw
#                          "TypeError: Illegal invocation")
#  55. core bundles      — Backspace's keyup with no second selection marker
#                          leaves the line alone (it threw reading 'nextSibling')
#  56. core bundles      — A space before or after more of the same line stays
#                          a space (words at a formatting boundary were glued
#                          by &nbsp; after a paste from Docs, Word or a page)
#  57. core bundles      — Backspace after a link or formatted text that leaves
#                          a space at its end (ENTER_BR) keeps the space and the
#                          caret there (it threw reading 'textContent')
#  58. word_paste bundles — A Word for the web list whose items start with
#                          white space pastes (it threw "Failed to execute
#                          'querySelectorAll'" and the paste was lost)
#  59. core bundles      — A selection that starts or ends inside a
#                          non-editable fr-deletable element (a merge tag, a
#                          signature) removes that element whole: Backspace,
#                          Delete or typing over it did nothing. A drag of
#                          such a selection moves the element whole
#  60. core bundles      — Cells of a role="presentation" (layout) table keep
#                          their width attribute instead of becoming an inline
#                          width, which classic Outlook scales with Windows'
#                          display scaling
#  61. core bundles      — Office's clipboard is read as its document: Word for
#                          the web's blank lines, headings, nested lists, line
#                          breaks and table width; desktop Word's link colour
#  62. core bundles      — A paste continues the paragraph at the caret with the
#                          first pasted paragraph, as Word and Google Docs do
#  63. core bundles      — A table keeps its column widths (Google Docs, Excel)
#                          when the paste drops its column group
#  64. core bundles      — An editor started on an element keeps showing its
#                          content until it sets it (no blank frame on open)
#  65. core bundles      — One paragraph pasted or dropped into a line with text
#                          joins that line in its own font, size and colour,
#                          whatever its paragraph styles (a styled paragraph
#                          split the line, and words dragged within a styled
#                          paragraph became a paragraph of their own)
#  66. core bundles      — Paragraphs pasted into a list item are items: the
#                          first continues the item at the caret, as Word and
#                          Google Docs paste them
#  67. word_paste bundles — Clean keeps the space Word gives a paragraph before
#                          and after (a table's cells arrived as tall rows)
#
# Usage:
#   ./apply-fixes.sh
#

set -euo pipefail

cd "$(dirname "$0")"

PASS=0
FAIL=0
SKIP=0

python3 << 'PYEOF'
import re, sys, json

results = []

def apply_fix(filepath, desc, search_re, replace_fn, already_applied_check, count=1):
    """Apply a regex-based fix to a file (count=0 fixes every occurrence)."""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
    except FileNotFoundError:
        results.append(("SKIP", desc, "file not found"))
        return

    # Check if fix is already applied
    if already_applied_check(content):
        results.append(("SKIP", desc, "already applied"))
        return

    # Try to apply
    new_content, replaced = search_re.subn(replace_fn, content, count=count)
    if replaced == 0:
        results.append(("FAIL", desc, "pattern not found - upstream may have changed"))
        return

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(new_content)
    results.append(("OK", desc, ""))


# ── Fix 1: core bundles — hasAttribute guard for width/height ──────────────
#
# imageOutputSize writes each image's width/height attributes into the HTML
# that html.get returns; an attribute the image already has stays as it is.
# Up to 5.6.0 this ran in the image plugin (and the script patched only
# image.min.js); 5.6.1 moved it into the core as html._applyImageOutputSize,
# which puts the attributes back as they were after the get.
#
# Upstream pattern (variable names change each release):
#   V1=V2.style.width||V1,V3=V2.style.height||FUNC(V2).height()
#
# Fixed pattern:
#   V1=!V2.hasAttribute("width")&&(V2.style.width||V1),
#   V3=!V2.hasAttribute("height")&&(V2.style.height||FUNC(V2).height())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: hasAttribute guard for width/height',
        re.compile(
            r'([\w$]+)=([\w$]+)\.style\.width\|\|\1,'
            r'([\w$]+)=\2\.style\.height\|\|([\w$]+)\(\2\)\.height\(\)'
        ),
        lambda m: (
            f'{m[1]}=!{m[2]}.hasAttribute("width")&&({m[2]}.style.width||{m[1]}),'
            f'{m[3]}=!{m[2]}.hasAttribute("height")&&({m[2]}.style.height||{m[4]}({m[2]}).height())'
        ),
        lambda c: re.search(r'=!([\w$]+)\.hasAttribute\("width"\)&&\(\1\.style\.width\|\|', c) is not None
    )


# ── Fix 7: image bundles — honor an exact server-signed S3 key ───────────────
#
# Froala normally derives the object key from keyStart. Exact-key POST policies
# instead sign one server-generated key, so appending timestamps or filenames
# makes the browser request fail policy validation. Prefer an explicit `key`
# while preserving the collision-resistant keyStart behavior as a fallback.

exact_s3_key_pattern = re.compile(
    r'(\w)\.append\("key",(\w)\.opts\.imageUploadToS3\.keyStart'
    r'\+\(new Date\)\.getTime\(\)\+"-"\+'
    r'(?:Math\.random\(\)\.toString\(36\)\.slice\(2\)\+"-"\+)?'
    r'\((\w)\.name\|\|"untitled"\)\)'
)

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: honor an exact server-signed S3 key',
        exact_s3_key_pattern,
        lambda m: (
            f'{m[1]}.append("key",{m[2]}.opts.imageUploadToS3.key||'
            f'{m[2]}.opts.imageUploadToS3.keyStart+(new Date).getTime()+"-"'
            f'+Math.random().toString(36).slice(2)+"-"+({m[3]}.name||"untitled"))'
        ),
        lambda c: '.opts.imageUploadToS3.key||' in c
    )


# ── Fix 2: word_paste.min.js — preserve data-fr-image-pasted ───────────────
#
# Upstream pattern:
#   .startsWith("data-")||V.toLowerCase().startsWith("xml:")
#
# Fixed pattern:
#   .startsWith("data-")&&"data-fr-image-pasted"!==V.toLowerCase()||V.toLowerCase().startsWith("xml:")

apply_fix(
    "js/plugins/word_paste.min.js",
    'word_paste.min.js: preserve data-fr-image-pasted attribute',
    re.compile(
        r'\.startsWith\("data-"\)\|\|(\w)\.toLowerCase\(\)\.startsWith\("xml:"\)'
    ),
    lambda m: (
        f'.startsWith("data-")&&"data-fr-image-pasted"!=={m[1]}.toLowerCase()'
        f'||{m[1]}.toLowerCase().startsWith("xml:")'
    ),
    lambda c: 'data-fr-image-pasted' in c and 'startsWith("data-")&&"data-fr-image-pasted"' in c
)


# ── Fix 3: dark.min.css — remove unscoped generic rules ────────────────────
#
# These two rules are not scoped to .dark-theme and conflict with the base stylesheet.

apply_fix(
    "css/themes/dark.min.css",
    'dark.min.css: remove unscoped .fr-clearfix/.fr-hide-by-clipping',
    re.compile(
        r'\.fr-clearfix::after\{clear:both;display:block;content:"";height:0\}'
        r'\.fr-hide-by-clipping\{position:absolute;width:1px;height:1px;'
        r'padding:0;margin:-1px;overflow:hidden;clip:rect\(0, 0, 0, 0\);border:0\}'
    ),
    '',
    lambda c: '.fr-clearfix::after' not in c
)


# ── Fix 4: dark.css — remove unscoped generic rules (unminified) ───────────

apply_fix(
    "css/themes/dark.css",
    'dark.css: remove unscoped .fr-clearfix/.fr-hide-by-clipping',
    re.compile(
        r'\.fr-clearfix::after\s*\{[^}]*\}\s*'
        r'\.fr-hide-by-clipping\s*\{[^}]*\}\s*',
        re.DOTALL
    ),
    '',
    lambda c: '.fr-clearfix::after' not in c
)


# ── Fix 5: image.min.js — re-mark pasted images after cleanup ──────────────
#
# The image plugin marks pasted <img> tags in paste.beforeCleanup, but Froala's
# cleanup can remove that internal data attribute when htmlAllowedAttrs is
# customized. Re-marking uploadable images in paste.afterCleanup keeps
# paste.after deterministic without requiring app-level sanitizer knowledge.
# The pasted HTML is parsed in an inert document, as the plugin's own marking
# does since 5.6.1: in the editor's document a pasted <img> would start
# loading and run its handlers.
#
# Upstream pattern (variable names change each release):
#   function X(e){e=e.replace(/<img /gi,'<img data-fr-image-pasted="true" ');
#     var t=S.doc.implementation.createHTMLDocument("").createElement("div");return t.innerHTML=e,…,e}function Y(e){
#   (5.6.0 and before: var t=S.doc.createElement("div"))

apply_fix(
    "js/plugins/image.min.js",
    'image.min.js: re-mark pasted images after cleanup',
    re.compile(
        r'(function [A-Za-z_$][\w$]*\(e\)\{e=e\.replace\(/<img /gi,\'<img data-fr-image-pasted="true" \'\);'
        r'var t=([A-Za-z_$][\w$]*)\.doc\.implementation\.createHTMLDocument\(""\)\.createElement\("div"\);'
        r'return t\.innerHTML=e,[A-Za-z_$][\w$]*=0<t\.textContent\.trim\(\)\.length,e\})'
        r'(function [A-Za-z_$][\w$]*\(e\)\{)'
    ),
    lambda m: (
        m[1]
        + f'function frReMarkPastedImages(e){{var t={m[2]}.doc.implementation.createHTMLDocument("").createElement("div");t.innerHTML=e;'
        + 'for(var a=t.querySelectorAll("img"),i=0;i<a.length;i++){'
        + 'var n=a[i].getAttribute("src")||"";'
        + '(0===n.indexOf("data:")||0===n.indexOf("blob:")||0===n.indexOf("http"))'
        + '&&a[i].setAttribute("data-fr-image-pasted","true")}'
        + 'return t.innerHTML}'
        + m[3]
    ),
    lambda c: 'function frReMarkPastedImages(e){' in c
)

apply_fix(
    "js/plugins/image.min.js",
    'image.min.js: run re-mark hook after paste cleanup',
    re.compile(
        r'([A-Za-z_$][\w$]*)\.events\.on\("paste\.before",([A-Za-z_$][\w$]*)\),'
        r'\1\.events\.on\("paste\.beforeCleanup",([A-Za-z_$][\w$]*)\),'
        r'\1\.events\.on\("paste\.after",([A-Za-z_$][\w$]*)\)'
    ),
    lambda m: (
        f'{m[1]}.events.on("paste.before",{m[2]}),'
        f'{m[1]}.events.on("paste.beforeCleanup",{m[3]}),'
        f'{m[1]}.events.on("paste.afterCleanup",frReMarkPastedImages),'
        f'{m[1]}.events.on("paste.after",{m[4]})'
    ),
    lambda c: '.events.on("paste.afterCleanup",frReMarkPastedImages)' in c
)


# ── Fix 6: image.min.js — collision-resistant S3 object keys ─────────────────
#
# Froala's S3 uploader used Date.getTime() alone for pasted Blob filenames and
# S3 keys. Multi-image Word paste can enqueue several uploads in the same
# millisecond, causing every image to POST to the same object key and resolve to
# the same CDN URL. Add a random segment to the key so simultaneous uploads do
# not overwrite each other.

apply_fix(
    "js/plugins/image.min.js",
    'image.min.js: avoid S3 key collisions for simultaneous uploads',
    re.compile(
        r'i\.append\("key",S\.opts\.imageUploadToS3\.keyStart\+\(new Date\)\.getTime\(\)\+"-"\+\(e\.name\|\|"untitled"\)\)'
    ),
    lambda m: (
        'i.append("key",S.opts.imageUploadToS3.keyStart+(new Date).getTime()+"-"'
        '+Math.random().toString(36).slice(2)+"-"+(e.name||"untitled"))'
    ),
    lambda c: 'Math.random().toString(36).slice(2)+"-"+(e.name||"untitled")' in c
)


# ── Fix 8: core bundles — keep the text when formatting inside one table cell ─
#
# A click in a table cell marks it .fr-selected-cell (for the table popup), and
# the mark can outlive a drag that then selects text in that cell. With exactly
# one selected cell, format.applyStyle/apply first insert a temporary marker
# with html.insert, which replaces the selected text: changing the font, size,
# colour or bold of copy in a template table emptied the cell. A text selection
# means the user is formatting that text, so drop the cell mark and let the
# normal text path format the selection.
#
# Upstream pattern (variable names change each release):
#   V1=V2.table.selectedCells();if(!V3&&0<V1.length&&V4){
#
# Fixed pattern:
#   V1=V2.table.selectedCells();if(!V3&&1===V1.length&&!V2.selection.isCollapsed()
#     &&(V2.$el.find(".fr-selected-cell").removeClass("fr-selected-cell"),
#        V1=V2.table.selectedCells()),!V3&&0<V1.length&&V4){

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: keep the selected text when formatting inside one selected table cell',
        re.compile(r'(\w)=(\w)\.table\.selectedCells\(\);if\(!(\w)&&0<\1\.length&&(\w)\)\{'),
        lambda m: (
            f'{m[1]}={m[2]}.table.selectedCells();'
            f'if(!{m[3]}&&1==={m[1]}.length&&!{m[2]}.selection.isCollapsed()'
            f'&&({m[2]}.$el.find(".fr-selected-cell").removeClass("fr-selected-cell"),'
            f'{m[1]}={m[2]}.table.selectedCells()),'
            f'!{m[3]}&&0<{m[1]}.length&&{m[4]}){{'
        ),
        # Fix 47 widens this condition to a caret in the cell (frHeldCell).
        lambda c: 'frHeldCell' in c or re.search(
            r'if\(!\w&&1===\w\.length&&!\w\.selection\.isCollapsed\(\)'
            r'&&\(\w\.\$el\.find\("\.fr-selected-cell"\)\.removeClass\("fr-selected-cell"\),',
            c,
        ) is not None
    )


# ── Fix 9: url bundles — a typed www./bare-domain link gets a real scheme ────
#
# The url plugin links a typed "www.example.com" or "example.org" as
# href="//www.example.com". A protocol-relative link has no page to take its
# scheme from in an email, so it opens nothing, and link tracking skips it.
# Use the link plugin's linkAutoPrefix (what the Insert Link popup adds),
# falling back to https://.
#
# Upstream pattern (variable names change each release):
#   .PLUGINS.url=function(V1){…/^((http|https|ftp|ftps|mailto|tel|sms|notes|data)\:)/i.test(V2)||(V2="//".concat(V2))
#
# Fixed pattern:
#   …||(V2=(V1.opts.linkAutoPrefix||"https://").concat(V2))

for url_bundle in (
    "js/plugins/url.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        url_bundle,
        f'{url_bundle}: give a typed www./bare-domain link a real scheme',
        re.compile(
            r'(\.PLUGINS\.url=function\(([\w$]+)\)\{[\s\S]*?'
            r'/\^\(\(http\|https\|ftp\|ftps\|mailto\|tel\|sms\|notes\|data\)\\:\)/i\.test\(([\w$]+)\)\|\|)'
            r'\(\3="//"\.concat\(\3\)\)'
        ),
        lambda m: f'{m[1]}({m[3]}=({m[2]}.opts.linkAutoPrefix||"https://").concat({m[3]}))',
        lambda c: re.search(r'\(([\w$]+)=\([\w$]+\.opts\.linkAutoPrefix\|\|"https://"\)\.concat\(\1\)\)', c)
        is not None
    )


# ── Fix 10: link bundles — Open Link opens a new tab ─────────────────────────
#
# The link popup's Open Link button set target="_self" on a link without a
# target and opened it there: the editor's own tab navigated away (losing the
# unsaved message), and target="_self" was written into the content. Always
# open a new tab, without changing the link.
#
# Upstream pattern (variable names change each release):
#   (V.target||(V.target="_self"),this.browser.msie||this.browser.edge
#     ?this.o_win.open(V.href,V.target):this.o_win.open(V.href,V.target,"noopener"))
#
# Fixed pattern:
#   (this.browser.msie||this.browser.edge
#     ?this.o_win.open(V.href,"_blank"):this.o_win.open(V.href,"_blank","noopener"))

for link_bundle in (
    "js/plugins/link.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        link_bundle,
        f'{link_bundle}: Open Link opens a new tab and leaves the target alone',
        re.compile(
            r'\(([\w$]+)\.target\|\|\(\1\.target="_self"\),this\.browser\.msie\|\|this\.browser\.edge'
            r'\?this\.o_win\.open\(\1\.href,\1\.target\):this\.o_win\.open\(\1\.href,\1\.target,"noopener"\)\)'
        ),
        lambda m: (
            f'(this.browser.msie||this.browser.edge?this.o_win.open({m[1]}.href,"_blank")'
            f':this.o_win.open({m[1]}.href,"_blank","noopener"))'
        ),
        lambda c: re.search(r'this\.o_win\.open\([\w$]+\.href,"_blank","noopener"\)', c) is not None
    )


# ── Fix 11: link bundles — caret after a link inserted at the caret ──────────
#
# A link inserted at a caret (URL and text typed in the popup) was left with
# its text selected, so the next key the user typed replaced the new link. When
# the insert started from a caret, put the caret after the link instead; a link
# made from selected text keeps that text selected, as before.
#
# Upstream pattern (variable names change each release):
#   else if(V1.format.remove("a"),V1.selection.isCollapsed())
#   …1==V2.length&&V1.$wp&&!V3&&(V4(V2[0]).prepend(V5.START_MARKER).append(V5.END_MARKER),V1.selection.restore())
#
# Fixed pattern (the collapsed branch records it on the editor, the end uses it):
#   else if(V1.format.remove("a"),V1._frLinkAtCaret=V1.selection.isCollapsed())
#   …1==V2.length&&V1.$wp&&!V3&&(V1._frLinkAtCaret?V4(V2[0]).after(V5.MARKERS)
#     :V4(V2[0]).prepend(V5.START_MARKER).append(V5.END_MARKER),V1.selection.restore()),V1._frLinkAtCaret=!1

for link_bundle in (
    "js/plugins/link.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        link_bundle,
        f'{link_bundle}: put the caret after a link inserted at the caret',
        re.compile(
            r'else if\(([\w$]+)\.format\.remove\("a"\),\1\.selection\.isCollapsed\(\)\)'
            r'([\s\S]*?)'
            r'1==([\w$]+)\.length&&\1\.\$wp&&!([\w$]+)&&\(([\w$]+)\(\3\[0\]\)\.prepend\(([\w$]+)\.START_MARKER\)'
            r'\.append\(\6\.END_MARKER\),\1\.selection\.restore\(\)\)'
        ),
        lambda m: (
            f'else if({m[1]}.format.remove("a"),{m[1]}._frLinkAtCaret={m[1]}.selection.isCollapsed())'
            f'{m[2]}'
            f'1=={m[3]}.length&&{m[1]}.$wp&&!{m[4]}&&({m[1]}._frLinkAtCaret?{m[5]}({m[3]}[0]).after({m[6]}.MARKERS)'
            f':{m[5]}({m[3]}[0]).prepend({m[6]}.START_MARKER).append({m[6]}.END_MARKER),'
            f'{m[1]}.selection.restore()),{m[1]}._frLinkAtCaret=!1'
        ),
        lambda c: '._frLinkAtCaret=' in c
    )


# ── Fix 12: core bundles — undo/redo save pending typing first ───────────────
#
# Typing saves its undo step only after a 500 ms timer. Undo pressed within
# that time stepped back past the typing, then the timer saved the reverted
# state and dropped the redo stack: the typing was gone for good. Flush the
# pending step (keys.forceUndo) before undoing or redoing, so undo removes just
# the typing and redo brings it back. Undo does this upstream since 5.6.1
# (run:function(){var V1;V2.keys.forceUndo(),…); redo still doesn't.
#
# Upstream pattern (variable names change each release):
#   redo:function(){var V1;V2.undo_index<V2.undo_stack.length&&
#
# Fixed pattern:
#   redo:function(){var V1;V2.keys&&V2.keys.forceUndo(),V2.undo_index<V2.undo_stack.length&&

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: redo saves pending typing first',
        re.compile(r'redo:function\(\)\{var ([\w$]+);([\w$]+)\.undo_index<\2\.undo_stack\.length&&'),
        lambda m: (
            f'redo:function(){{var {m[1]};{m[2]}.keys&&{m[2]}.keys.forceUndo(),'
            f'{m[2]}.undo_index<{m[2]}.undo_stack.length&&'
        ),
        lambda c: re.search(r'redo:function\(\)\{var [\w$]+;([\w$]+)\.keys&&\1\.keys\.forceUndo\(\),', c)
        is not None
    )


# ── Fix 13: core bundles — Enter at the end of a formatted block keeps it ────
#
# With enter: ENTER_BR, html.defaultTag() is null, and Enter at the end of a
# block closed the block and put the new line after it as bare text: the font,
# size, alignment, line height or indent of a <p style> (pasted from Word, set
# with the toolbar) or <div style="text-align:center"> was gone from the next
# line, though Enter in the middle of the same block keeps it. For a P or DIV
# with formatting (style, align, dir), open the new line with a copy of the
# block, as the ENTER_P branch does. Unformatted blocks, Shift+Enter and the
# clearFormatOnEnterNewLine option behave as before.
#
# Upstream pattern (variable names change each release):
#   ("PRE"!=O.tagName||E.nextSibling||(T=!0),F.node.isBlock(O)&&!T||(N="<br/>"),""),S="",L="",C="";
#   (R=F.html.defaultTag())&&F.node.isBlock(O)&&(…),F.node.openTagString(R.get(0)));do{
#
# Fixed pattern (appended before do{):
#   ,!F.html.defaultTag()&&!T&&("P"===O.tagName||"DIV"===O.tagName)
#     &&(O.getAttribute("style")||O.getAttribute("align")||O.getAttribute("dir"))
#     &&!F.opts.clearFormatOnEnterNewLine
#     &&(L=F.node.openTagString($(O).clone().removeAttr("id").removeAttr("data-pasted").get(0)),
#        C=F.node.closeTagString(O));do{

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: Enter at the end of a formatted block keeps its formatting',
        re.compile(
            r'\("PRE"!=([\w$]+)\.tagName\|\|([\w$]+)\.nextSibling\|\|\(([\w$]+)=!0\),([\w$]+)\.node\.isBlock\(\1\)'
            r'&&!\3\|\|\([\w$]+="<br/>"\),""\),[\w$]+="",([\w$]+)="",([\w$]+)="";'
            r'\(([\w$]+)=\4\.html\.defaultTag\(\)\)&&\4\.node\.isBlock\(\1\)&&\(\5="<"\.concat\(\7,">"\),'
            r'\6="</"\.concat\(\7,">"\),\1\.tagName===\7\.toUpperCase\(\)\)&&\(\7=([\w$]+)\(\1\)\.clone\(\)'
            r'\.removeAttr\("id"\)\.removeAttr\("data-pasted"\),\4\.opts\.clearFormatOnEnterNewLine&&\7\.attr\("style"\)'
            r'&&\7\.removeAttr\("style"\),\5=\4\.node\.openTagString\(\7\.get\(0\)\)\)'
            r'(?=;do\{)'
        ),
        lambda m: (
            f'{m[0]},!{m[4]}.html.defaultTag()&&!{m[3]}&&("P"==={m[1]}.tagName||"DIV"==={m[1]}.tagName)'
            f'&&({m[1]}.getAttribute("style")||{m[1]}.getAttribute("align")||{m[1]}.getAttribute("dir"))'
            f'&&!{m[4]}.opts.clearFormatOnEnterNewLine'
            f'&&({m[5]}={m[4]}.node.openTagString({m[8]}({m[1]}).clone().removeAttr("id").removeAttr("data-pasted")'
            f'.get(0)),{m[6]}={m[4]}.node.closeTagString({m[1]}))'
        ),
        lambda c: re.search(
            r'!([\w$]+)\.html\.defaultTag\(\)&&![\w$]+&&\("P"===([\w$]+)\.tagName\|\|"DIV"===\2\.tagName\)', c
        ) is not None
    )


# ── Fix 14: colors bundles — Enter in the HEX field applies the colour ───────
#
# The colour popup's keyboard handler ran the focused element's command on
# Enter and stopped the event. The HEX input has no command, so Enter after
# typing a colour did nothing and the popup stayed open; only OK worked. On
# Enter in the input, run the popup's OK button instead.
#
# Upstream pattern (variable names change each release):
#   function(P,…){E.events.on("popup.tab",function(…){… K.KEYCODE.ENTER===T&&(E.button.exec(L),R=!1)
#
# Fixed pattern:
#   … K.KEYCODE.ENTER===T&&(E.button.exec(L.is("input")?P.find(".fr-submit"):L),R=!1)

for colors_bundle in (
    "js/plugins/colors.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        colors_bundle,
        f'{colors_bundle}: Enter in the HEX field applies the colour',
        re.compile(
            r'(function\(([\w$]+),[\w$]+\)\{([\w$]+)\.events\.on\("popup\.tab",function\([\w$]+\)\{[\s\S]*?)'
            r'([\w$]+)\.KEYCODE\.ENTER===([\w$]+)&&\(\3\.button\.exec\(([\w$]+)\),([\w$]+)=!1\)'
        ),
        lambda m: (
            f'{m[1]}{m[4]}.KEYCODE.ENTER==={m[5]}&&({m[3]}.button.exec({m[6]}.is("input")?{m[2]}.find(".fr-submit"):{m[6]}),'
            f'{m[7]}=!1)'
        ),
        lambda c: re.search(r'\.button\.exec\(([\w$]+)\.is\("input"\)\?[\w$]+\.find\("\.fr-submit"\):\1\)', c)
        is not None
    )


# ── Fix 15: lists bundles — the list type "Default" resets the markers ───────
#
# Choosing Default in the numbered or bulleted list options of a list that
# already had a type (Lower Alpha, Square, …) left list-style-type in place,
# so the list kept its old markers. Clear the property for Default.
#
# Upstream pattern (variable names change each release):
#   (A=$(R[N].parentNode),T&&"default"!==T)&&A.css("list-style-type",T)
#
# Fixed pattern:
#   (A=$(R[N].parentNode),T)&&A.css("list-style-type","default"===T?"":T)

for lists_bundle in (
    "js/plugins/lists.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        lists_bundle,
        f'{lists_bundle}: the list type Default resets the markers',
        re.compile(
            r'\(([\w$]+)=([\w$]+)\(([\w$]+)\[([\w$]+)\]\.parentNode\),([\w$]+)&&"default"!==\5\)'
            r'&&\1\.css\("list-style-type",\5\)'
        ),
        lambda m: (
            f'({m[1]}={m[2]}({m[3]}[{m[4]}].parentNode),{m[5]})'
            f'&&{m[1]}.css("list-style-type","default"==={m[5]}?"":{m[5]})'
        ),
        lambda c: re.search(r'\.css\("list-style-type","default"===([\w$]+)\?"":\1\)', c) is not None
    )


# ── Fix 16: core bundles — style inlining scores the selector that matched ───
#
# With useClasses: false, html.get copies the page's CSS rules into inline
# styles and lets the most specific rule win. The specificity was counted over
# the rule's whole selectorText: every part of a selector list ("td, th") was
# added up, and :where(...) counted although it adds none. So
# `.fr-view :where(table:not([border='0'])>*>tr)>td, … th` outscored
# `.fr-view table td.fr-highlighted`: a cell style or table style (Highlighted,
# Dashed Borders, a borderless template table) showed in the editor but the
# saved email got the default 1px #ddd border. Score only the part of the list
# that matches the element, without its :where(...) groups.
#
# Upstream pattern (variable names change each release):
#   L[E[I]]||(L[E[I]]={});for(var B=1e3*U+(N=R[H].selectorText,
#
# Fixed pattern:
#   L[E[I]]||(L[E[I]]={});for(var B=1e3*U+(N=function(s,e){…}(R[H].selectorText,E[I]),

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: style inlining scores the selector that matched',
        re.compile(
            r'([\w$]+)\[([\w$]+)\[([\w$]+)\]\]\|\|\(\1\[\2\[\3\]\]=\{\}\);'
            r'for\(var ([\w$]+)=1e3\*([\w$]+)\+\(([\w$]+)=([\w$]+)\[([\w$]+)\]\.selectorText,'
        ),
        lambda m: (
            f'{m[1]}[{m[2]}[{m[3]}]]||({m[1]}[{m[2]}[{m[3]}]]={{}});'
            f'for(var {m[4]}=1e3*{m[5]}+({m[6]}=function(s,e){{'
            r'for(var x=s.split(/,(?![^(]*\))/),i=0;i<x.length;i++){var q=x[i].trim();'
            r'try{if(e.matches(q.replace(/::/g,":")))'
            r'return q.replace(/:where\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)/g,"")}catch(z){}}'
            r'return s'
            f'}}({m[7]}[{m[8]}].selectorText,{m[2]}[{m[3]}]),'
        ),
        lambda c: 'return q.replace(/:where\\(' in c
    )


# ── Fix 17: image bundles — an image copied in a browser is uploaded ─────────
#
# Pasting an image copied from a web page (clipboard: the image file plus
# <img src="https://…">) should insert the file. The paste handler assigned
# FileReader.onload the value of an expression that ran at once: it inserted
# the page's remote src before the file was read, so the email linked to the
# other site's image (which can move or need a login) instead of an upload.
# Make onload a function that inserts the file's data URL; the pasted-image
# path then uploads it. The files manager plugin has the same code.
#
# 5.6.1 moved the image plugin's insert into a function of its own, still
# called at once with the page's src; in Firefox, when the HTML comes from the
# editor's own copy cache with no HTML on the clipboard, it now compares the
# file with that src first (left as it is). The files manager plugin keeps the
# 5.6.0 code.
#
# Upstream patterns (variable names change each release):
#   files manager: R.onload=(A=T,(W=E.opts.imageDefaultWidth)…,void E.events.trigger("paste.after")),R.readAsDataURL(
#   image:         …?Se(n,t):(i=n,e=t,(t=new FileReader).onload=ye(e),t.readAsDataURL(
#
# Fixed patterns:
#   files manager: R.onload=function(frEvent){A=frEvent.target.result,(W=E.opts.imageDefaultWidth)…,
#                    void E.events.trigger("paste.after")},R.readAsDataURL(
#   image:         …?Se(n,t):(i=n,e=t,(t=new FileReader).onload=function(frLoaded){ye(frLoaded.target.result)},
#                    t.readAsDataURL(

for files_bundle in (
    "js/plugins/files_manager.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        files_bundle,
        f'{files_bundle}: an image copied in a browser is uploaded from the clipboard (files manager)',
        re.compile(
            r'([\w$]+)\.onload=\(([\w$]+)=[\w$]+,(\(([\w$]+)=([\w$]+)\.opts\.imageDefaultWidth\)[\s\S]{0,500}?'
            r',void \5\.events\.trigger\("paste\.after"\))\),\1\.readAsDataURL\('
        ),
        lambda m: (
            f'{m[1]}.onload=function(frEvent){{{m[2]}=frEvent.target.result,{m[3]}}},{m[1]}.readAsDataURL('
        ),
        lambda c: '.onload=function(frEvent){' in c,
        count=0,
    )

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: an image copied in a browser is uploaded from the clipboard',
        re.compile(
            r'(\?[\w$]+\([\w$]+,[\w$]+\):\([\w$]+=[\w$]+,[\w$]+=[\w$]+,)'
            r'\(([\w$]+)=new FileReader\)\.onload=([\w$]+)\([\w$]+\),\2\.readAsDataURL\('
        ),
        lambda m: (
            f'{m[1]}({m[2]}=new FileReader).onload=function(frLoaded){{{m[3]}(frLoaded.target.result)}},'
            f'{m[2]}.readAsDataURL('
        ),
        lambda c: '.onload=function(frLoaded){' in c,
    )


# ── Fix 18: image bundles — resizing keeps width/height attributes in step ───
#
# imageOutputSize writes an image's width/height attributes (what Outlook
# sizes it by) and, with Fix 1, only when they are missing. Resizing with the
# corner handles changed the CSS size only, so the saved image kept the old
# width attribute with the new height: distorted in Outlook. Drop the
# attributes when a resize ends, as Froala's size popup does, so the new size
# is written; and write whole pixels, since `height="180.984"` is not a valid
# HTML dimension. The attributes are written by the core since 5.6.1 (see
# Fix 1), so the whole-pixel step patches the core bundles.
#
# Upstream patterns (variable names change each release):
#   image: R=null,P.hide(),A(),B(),E.undo.saveStep(),E.events.trigger("image.resizeEnd",[I])
#   core:  n&&o.setAttribute("width","".concat(n).replace(/px/,"")),r&&o.setAttribute("height","".concat(r).replace(/px/,""))
#
# Fixed patterns:
#   image: …,I.removeAttr("width").removeAttr("height"),E.undo.saveStep(),…
#   core:  n&&o.setAttribute("width",frPixels(n)),r&&o.setAttribute("height",frPixels(r))
#            where frPixels rounds a px/number value and keeps a percentage

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: a handle resize writes the new width/height attributes',
        re.compile(
            r'(([\w$]+)=null,([\w$]+)\.hide\(\),([\w$]+)\(\),([\w$]+)\(\),)([\w$]+)\.undo\.saveStep\(\),'
            r'\6\.events\.trigger\("image\.resizeEnd",\[([\w$]+)\]\)'
        ),
        lambda m: (
            f'{m[1]}{m[7]}.removeAttr("width").removeAttr("height"),{m[6]}.undo.saveStep(),'
            f'{m[6]}.events.trigger("image.resizeEnd",[{m[7]}])'
        ),
        lambda c: re.search(r'([\w$]+)\.removeAttr\("width"\)\.removeAttr\("height"\),[\w$]+\.undo\.saveStep\(\),'
                            r'[\w$]+\.events\.trigger\("image\.resizeEnd",\[\1\]\)', c) is not None
    )

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: image size attributes are whole pixels',
        re.compile(
            r'([\w$]+)&&([\w$]+)\.setAttribute\("width",""\.concat\(\1\)\.replace\(/px/,""\)\),'
            r'([\w$]+)&&\2\.setAttribute\("height",""\.concat\(\3\)\.replace\(/px/,""\)\)'
        ),
        lambda m: (
            f'{m[1]}&&{m[2]}.setAttribute("width",function(v){{v="".concat(v).replace(/px$/,"");'
            r'return/^\d+(\.\d+)?$/.test(v)?String(Math.round(parseFloat(v))):v'
            f'}}({m[1]})),'
            f'{m[3]}&&{m[2]}.setAttribute("height",function(v){{v="".concat(v).replace(/px$/,"");'
            r'return/^\d+(\.\d+)?$/.test(v)?String(Math.round(parseFloat(v))):v'
            f'}}({m[3]}))'
        ),
        lambda c: 'String(Math.round(parseFloat(v))):v' in c,
    )


# ── Fix 19: table bundles — Table properties keeps an unaligned table put ────
#
# The Table properties popup read a table with no alignment class and no
# margin:auto as aligned "left", so saving any property (a background, a
# width) added fr-table-left-align, which is float:left: the saved email's
# table floated and the next paragraph moved up beside it. Read such a table
# as having no alignment, so Save leaves it where it was.
#
# Upstream pattern (variable names change each release):
#   …:S&&/\bmargin\s*:\s*auto\b/i.test(F)?"center":"left"
#
# Fixed pattern:
#   …:S&&/\bmargin\s*:\s*auto\b/i.test(F)?"center":""

for table_bundle in (
    "js/plugins/table.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        table_bundle,
        f'{table_bundle}: Table properties keeps an unaligned table put',
        re.compile(r'(\?"rightNoWrap":([\w$]+)&&/\\bmargin\\s\*:\\s\*auto\\b/i\.test\(([\w$]+)\)\?"center":)"left"'),
        lambda m: f'{m[1]}""',
        lambda c: re.search(r'/\\bmargin\\s\*:\\s\*auto\\b/i\.test\([\w$]+\)\?"center":""', c) is not None
    )
    # The popup then shows no alignment as active (it looked up ".fr-table--align" and threw).
    apply_fix(
        table_bundle,
        f'{table_bundle}: Table properties shows no alignment as active for an unaligned table',
        re.compile(
            r':\(([\w$]+)=([\w$]+)\.find\("\.fr-table-"\.concat\(([\w$]+),"-align"\)\)\.get\(0\)\)\.innerHTML='
            r'([\w$]+)\.icon\.create\(""\.concat\(\3,"TableAlignActive"\)\),\1\.focus\(\),'
        ),
        lambda m: (
            f':{m[3]}&&(({m[1]}={m[2]}.find(".fr-table-".concat({m[3]},"-align")).get(0)).innerHTML='
            f'{m[4]}.icon.create("".concat({m[3]},"TableAlignActive"))),{m[1]}&&{m[1]}.focus(),'
        ),
        lambda c: re.search(r'\),([\w$]+)&&\1\.focus\(\),[\w$]+\.data\("tableAlign"', c) is not None
    )


# ── Fix 20: core bundles — style inlining keeps properties the browser lacks ─
#
# With useClasses: false, html.get puts an element's own inline declarations
# back through the CSSOM after inlining the page's rules. A property the
# browser doesn't implement (mso-padding-alt, mso-line-height-rule, …) is
# silently dropped there, so the saved HTML lost Outlook-only styles, e.g. the
# padding of an email button in Outlook. Write such declarations back into the
# style attribute after the CSSOM ones.
#
# Upstream pattern (variable names change each release):
#   for(var T,S,A=E[F].getAttribute("fr-original-style").split(";"),M=0;M<A.length;M++)
#     0<A[M].indexOf(":")&&(S=(T=A[M].split(":"))[0],T.splice(0,1),E[F].style[S.trim()]=T.join(":").trim())
#
# Fixed pattern:
#   {for(var T,S,A=…,frKeep=[],M=0;M<A.length;M++)0<A[M].indexOf(":")&&(S=…,T.splice(0,1),
#     S.trim() in E[F].style?E[F].style[S.trim()]=T.join(":").trim():frKeep.push(…));
#   frKeep.length&&E[F].setAttribute("style",…+frKeep.join("; "))}

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: style inlining keeps properties the browser lacks',
        re.compile(
            r'for\(var ([\w$]+),([\w$]+),([\w$]+)=([\w$]+)\[([\w$]+)\]\.getAttribute\("fr-original-style"\)\.split\(";"\),'
            r'([\w$]+)=0;\6<\3\.length;\6\+\+\)0<\3\[\6\]\.indexOf\(":"\)&&\(\2=\(\1=\3\[\6\]\.split\(":"\)\)\[0\],'
            r'\1\.splice\(0,1\),\4\[\5\]\.style\[\2\.trim\(\)\]=\1\.join\(":"\)\.trim\(\)\)'
        ),
        lambda m: (
            f'{{for(var {m[1]},{m[2]},{m[3]}={m[4]}[{m[5]}].getAttribute("fr-original-style").split(";"),frKeep=[],'
            f'{m[6]}=0;{m[6]}<{m[3]}.length;{m[6]}++)0<{m[3]}[{m[6]}].indexOf(":")&&'
            f'({m[2]}=({m[1]}={m[3]}[{m[6]}].split(":"))[0],{m[1]}.splice(0,1),'
            f'{m[2]}.trim() in {m[4]}[{m[5]}].style?{m[4]}[{m[5]}].style[{m[2]}.trim()]={m[1]}.join(":").trim()'
            f':frKeep.push({m[2]}.trim()+": "+{m[1]}.join(":").trim()));'
            f'frKeep.length&&{m[4]}[{m[5]}].setAttribute("style",'
            f'(({m[4]}[{m[5]}].getAttribute("style")||"").replace(/;?\\s*$/,"")+"; "+frKeep.join("; "))'
            f'.replace(/^;\\s*/,""))}}'
        ),
        lambda c: 'frKeep.push(' in c
    )


# ── Fix 21: image bundles — a resize starts from the image's own width ───────
#
# A resize (a handle drag, or Cmd/Ctrl+= / Cmd/Ctrl+- on a selected image, which
# simulates one) started from E.width(), the image's box including the
# padding: 0 1px Froala gives images in the editor, and wrote it back as the CSS
# width. Every resize began 2px wider: Cmd+- grew the image by 1px and Cmd+=
# by 3px. Start from the computed CSS width, which writing back keeps as is.
#
# Upstream patterns (variable names change each release):
#   .data("start-width",I.width())   …   .data("start-height",I.height())…;W=I.width();
#
# Fixed patterns:
#   .data("start-width",parseFloat(getComputedStyle(I.get(0)).width)||I.width())
#   …;W=parseFloat(getComputedStyle(I.get(0)).width)||I.width();

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: a resize starts from the image\'s own width',
        re.compile(r'\.data\("start-width",([\w$]+)\.width\(\)\)'),
        lambda m: f'.data("start-width",parseFloat(getComputedStyle({m[1]}.get(0)).width)||{m[1]}.width())',
        lambda c: '.data("start-width",parseFloat(getComputedStyle(' in c,
        count=0,
    )
    apply_fix(
        image_bundle,
        f'{image_bundle}: a resize writes back the image\'s own width',
        re.compile(
            r'(\.data\("start-height",([\w$]+)\.height\(\)\)(?:,[\w$]+\.events\.trigger\("image\.resizeStart",\[\2\]\))?;'
            r'([\w$]+)=)\2\.width\(\);'
        ),
        lambda m: f'{m[1]}parseFloat(getComputedStyle({m[2]}.get(0)).width)||{m[2]}.width();',
        lambda c: re.search(r'\.data\("start-height",[\w$]+\.height\(\)\)[^;]*;[\w$]+=parseFloat\(getComputedStyle\(', c)
        is not None,
        count=0,
    )


# ── Fix 22: line_breaker bundles — the "+" shows between two touching tables ──
#
# Between two elements the line breaker hid itself when the second one started
# above the first one's bottom, taken as offset().top + height(). height() is
# offsetHeight, rounded (51.78 -> 52), while offset() keeps the fraction, so
# two tables that touch looked as if they overlapped by a fraction of a pixel
# and the "+" never showed. Allow a 1px overlap.
#
# Upstream pattern (variable names change each release):
#   var r=e.parent(),o=e.offset().top+e.height(),i=t.offset().top;if(i<o)return;
#
# Fixed pattern:
#   var r=e.parent(),o=e.offset().top+e.height(),i=t.offset().top;if(i<o-1)return;

for line_breaker_bundle in (
    "js/plugins/line_breaker.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        line_breaker_bundle,
        f'{line_breaker_bundle}: the "+" shows between two touching tables',
        re.compile(
            r'(([\w$]+)=([\w$]+)\.offset\(\)\.top\+\3\.height\(\),([\w$]+)=[\w$]+\.offset\(\)\.top;'
            r'if\(\4<\2)\)return;'
        ),
        lambda m: f'{m[1]}-1)return;',
        lambda c: re.search(r'\.offset\(\)\.top\+[\w$]+\.height\(\),[\w$]+=[\w$]+\.offset\(\)\.top;if\([\w$]+<[\w$]+-1\)return;', c)
        is not None
    )


# ── Fix 23: line_breaker bundles — the "+" below an inline element adds a line ─
#
# Clicking the "+" below an element inserted MARKERS + <br> after it. After an
# inline element (an image in a paragraph) the caret then sat on the element's
# own line, so the typed text went beside the image. After an inline-level
# element insert <br> + MARKERS + <br>, so the caret starts a new line. Block
# elements (tables, block images) are unchanged.
#
# Upstream pattern (variable names change each release):
#   :r.after("".concat(b.MARKERS,"<br>")),e.selection.restore(),s.undo.saveStep(),s.toolbar.enable()}
#
# Fixed pattern:
#   :r.after((/^inline/.test(getComputedStyle(r.get(0)).display)?"<br>":"")+"".concat(b.MARKERS,"<br>")),…

for line_breaker_bundle in (
    "js/plugins/line_breaker.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        line_breaker_bundle,
        f'{line_breaker_bundle}: the "+" below an inline element adds a line under it',
        re.compile(
            r':([\w$]+)\.after\(""\.concat\(([\w$]+)\.MARKERS,"<br>"\)\)'
            r'(,[\w$]+\.selection\.restore\(\),([\w$]+)\.undo\.saveStep\(\),\4\.toolbar\.enable\(\)\})'
        ),
        lambda m: (
            f':{m[1]}.after((/^inline/.test(getComputedStyle({m[1]}.get(0)).display)?"<br>":"")'
            f'+"".concat({m[2]}.MARKERS,"<br>")){m[3]}'
        ),
        lambda c: '.after((/^inline/.test(getComputedStyle(' in c
    )


# ── Fix 24: table bundles — the table hover outline is never saved ────────────
#
# Core dragSelectControls gives the table under the mouse the class
# fr-selection-handle-hover (a yellow outline). It is taken off for undo
# snapshots and on the next mouse move or key, but html.beforeGet only took off
# fr-selected-cell and fr-selection-handle-selected. Clicking a "+" insert
# helper stops that mouse move, so with useClasses: false html.get inlined the
# class as outline: … 2px into the saved table. Take the hover class off in
# html.beforeGet and put it back in html.afterGet, as -selected is.
#
# Upstream pattern (variable names change each release):
#   (t=R.$el.find("table.fr-selection-handle-selected"))&&t.length&&d(t,"fr-selection-handle-selected")}),
#   R.events.on("html.afterGet",function(){…;a=[],t&&t.length&&t.addClass("fr-selection-handle-selected")
#
# Fixed pattern:
#   …&&d(t,"fr-selection-handle-selected"),(R.frHoverHandles=R.$el.find(".fr-selection-handle-hover")).length
#     &&d(R.frHoverHandles,"fr-selection-handle-hover")}),R.events.on("html.afterGet",function(){…
#     t&&t.length&&t.addClass("fr-selection-handle-selected"),R.frHoverHandles&&R.frHoverHandles.length
#     &&R.frHoverHandles.addClass("fr-selection-handle-hover"),R.frHoverHandles=null

for table_bundle in (
    "js/plugins/table.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        table_bundle,
        f'{table_bundle}: the table hover outline is never saved',
        re.compile(
            r'(\(([\w$]+)=([\w$]+)\.\$el\.find\("table\.fr-selection-handle-selected"\)\)&&\2\.length&&'
            r'([\w$]+)\(\2,"fr-selection-handle-selected"\))'
            r'(\}\),\3\.events\.on\("html\.afterGet",function\(\)\{[^{}]*?'
            r'\2&&\2\.length&&\2\.addClass\("fr-selection-handle-selected"\))'
        ),
        lambda m: (
            f'{m[1]},({m[3]}.frHoverHandles={m[3]}.$el.find(".fr-selection-handle-hover")).length&&'
            f'{m[4]}({m[3]}.frHoverHandles,"fr-selection-handle-hover"){m[5]},'
            f'{m[3]}.frHoverHandles&&{m[3]}.frHoverHandles.length&&'
            f'{m[3]}.frHoverHandles.addClass("fr-selection-handle-hover"),{m[3]}.frHoverHandles=null'
        ),
        lambda c: '.frHoverHandles=' in c
    )


# ── Fix 25: table bundles — Back/Escape on the insert grid keeps the caret ────
#
# The Insert table grid takes the focus (its first cell) and may keep the
# selection as markers. Clicking its toolbar button again restores the
# selection and focuses the editor, but Back (and Escape, which clicks Back)
# only hid the popup: the focus stayed on the page, so typing went nowhere.
# Restore the selection the way the insertTable toggle does and focus the
# editor again.
#
# Upstream pattern (variable names change each release):
#   :0<P().length?u():(R.popups.hide("table.insert"),R.toolbar.showInline())
#
# Fixed pattern:
#   :0<P().length?u():(R.$el.find(".fr-marker").length&&(R.events.disableBlur(),R.selection.restore()),
#     R.popups.hide("table.insert"),R.toolbar.showInline(),R.events.focus())

for table_bundle in (
    "js/plugins/table.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        table_bundle,
        f'{table_bundle}: Back/Escape on the insert grid keeps the caret',
        re.compile(
            r'(:0<[\w$]+\(\)\.length\?[\w$]+\(\):\()(([\w$]+)\.popups\.hide\("table\.insert"\),\3\.toolbar\.showInline\(\)\))'
        ),
        lambda m: (
            f'{m[1]}{m[3]}.$el.find(".fr-marker").length&&({m[3]}.events.disableBlur(),{m[3]}.selection.restore()),'
            f'{m[2][:-1]},{m[3]}.events.focus())'
        ),
        lambda c: re.search(
            r'\.selection\.restore\(\)\),[\w$]+\.popups\.hide\("table\.insert"\),[\w$]+\.toolbar\.showInline\(\),'
            r'[\w$]+\.events\.focus\(\)\)', c
        ) is not None
    )


# ── Fix 26: image bundles — Escape on a selected image stays in the editor ────
#
# Escape on a selected image leaves the image (caret after it) and prevents
# the default, but let the event bubble on: a dialog around the editor (PA's
# composer, a MUI Dialog) took the same Escape as "close". Stop it there.
#
# Upstream pattern (variable names change each release; the files_manager copy
# of this code, which has no ?null: guard, is left alone):
#   …?null:E)||t!=xe.KEYCODE.BACKSPACE&&t!=xe.KEYCODE.DELETE?E&&t==xe.KEYCODE.ESC?(a=E,D(!0),S.selection.setAfter(a.get(0)),S.selection.restore(),e.preventDefault(),!1)
#
# Fixed pattern:
#   …,S.selection.restore(),e.preventDefault(),e.stopPropagation(),!1)

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: Escape on a selected image stays in the editor',
        re.compile(
            r'(!\(([\w$]+)=[\w$]+\?null:\2\)\|\|[\w$]+!=[\w$]+\.KEYCODE\.BACKSPACE&&[\w$]+!=[\w$]+\.KEYCODE\.DELETE\?'
            r'\2&&[\w$]+==[\w$]+\.KEYCODE\.ESC\?\(([\w$]+)=\2,[\w$]+\(!0\),([\w$]+)\.selection\.setAfter\(\3\.get\(0\)\),'
            r'\4\.selection\.restore\(\),([\w$]+)\.preventDefault\(\),)!1\)'
        ),
        lambda m: f'{m[1]}{m[5]}.stopPropagation(),!1)',
        lambda c: re.search(
            r'\?null:[\w$]+\)\|\|[\w$]+!=[\w$]+\.KEYCODE\.BACKSPACE&&[\w$]+!=[\w$]+\.KEYCODE\.DELETE\?'
            r'[\w$]+&&[\w$]+==[\w$]+\.KEYCODE\.ESC\?\([\w$]+=[\w$]+,[\w$]+\(!0\),[\w$]+\.selection\.setAfter\([\w$]+\.get\(0\)\),'
            r'[\w$]+\.selection\.restore\(\),[\w$]+\.preventDefault\(\),[\w$]+\.stopPropagation\(\),!1\)', c
        ) is not None
    )


# ── Fix 27: link bundles — an empty URL keeps the link popup open ─────────────
#
# link.insert() restored the selection and hid the popup before it checked the
# URL, then marked the URL field of the popup it had already closed: Insert
# with no URL just closed the popup. Leave the popup (and the saved selection)
# alone when the URL is empty, so the check marks the field of the open popup.
#
# Upstream pattern (variable names change each release):
#   r=(i||"A"==b.el.tagName?"A"==b.el.tagName&&b.$el.focus():(b.selection.restore(),b.popups.hide("link.insert")),e)
#
# Fixed pattern:
#   …:(e&&e!==b.opts.linkAutoPrefix?(b.selection.restore(),b.popups.hide("link.insert")):0),e)

for link_bundle in (
    "js/plugins/link.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        link_bundle,
        f'{link_bundle}: an empty URL keeps the link popup open',
        re.compile(
            r'(\([\w$]+\|\|"A"==([\w$]+)\.el\.tagName\?"A"==\2\.el\.tagName&&\2\.\$el\.focus\(\):)'
            r'(\(\2\.selection\.restore\(\),\2\.popups\.hide\("link\.insert"\)\)),([\w$]+)\)'
        ),
        lambda m: f'{m[1]}({m[4]}&&{m[4]}!=={m[2]}.opts.linkAutoPrefix?{m[3]}:0),{m[4]})',
        lambda c: re.search(
            r'\$el\.focus\(\):\(([\w$]+)&&\1!==[\w$]+\.opts\.linkAutoPrefix\?\([\w$]+\.selection\.restore\(\),', c
        ) is not None
    )


# ── Fix 28: emoticons bundles — a flag is saved without a zero-width joiner ───
#
# The emoticons plugin builds each emoji from its code by joining the parts
# with &zwj;. A country flag is two regional indicator letters with nothing
# between them, so the flag was saved as letter, ZWJ, letter, which mail
# clients that don't special-case it show as two letters. Join a regional
# indicator (U+1F1E6–U+1F1FF) without the ZWJ; real ZWJ sequences keep it.
#
# Upstream pattern (variable names change each release):
#   reduce(function(e,c){return(e?"".concat(e,"&zwj;&#x"):"&#x").concat(c.toLowerCase(),";")},"")
#
# Fixed pattern:
#   reduce(function(e,c){return(e?"".concat(e,/^1f1[ef]/i.test(c)?"&#x":"&zwj;&#x"):"&#x").concat(…)},"")

for emoticons_bundle in (
    "js/plugins/emoticons.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        emoticons_bundle,
        f'{emoticons_bundle}: a flag is saved without a zero-width joiner',
        re.compile(
            r'reduce\(function\(([\w$]+),([\w$]+)\)\{return\(\1\?""\.concat\(\1,"&zwj;&#x"\):"&#x"\)'
            r'(\.concat\(\2\.toLowerCase\(\),";"\)\})'
        ),
        lambda m: (
            f'reduce(function({m[1]},{m[2]}){{return({m[1]}?"".concat({m[1]},/^1f1[ef]/i.test({m[2]})?"&#x":"&zwj;&#x")'
            f':"&#x"){m[3]}'
        ),
        lambda c: '/^1f1[ef]/i.test(' in c
    )


# ── Fix 29: word_paste bundles — a paragraph border survives the unwrap ───────
#
# Word and Outlook write a paragraph border as a wrapping div
# (mso-element:para-border-div) that carries the border and padding, with
# border:none;padding:0 on the p inside. The clean-up unwraps a lone p from its
# div and so dropped the border: an Outlook reply lost the grey line above its
# "From:" header. Move the div's border and padding onto the p first: the
# sides the div draws replace the p's own border (border:none), and the div's
# padding replaces the p's.
#
# Upstream pattern (variable names change each release):
#   return t&&"P"===t.tagName&&"DIV"===t.parentNode.tagName&&1==t.parentNode.children.length&&I(t).unwrap(),!0
#
# Fixed pattern:
#   …&&1==t.parentNode.children.length&&(function(frP,frDiv){…border-<side> of each drawn side, padding-<side>…}
#     (t,t.parentNode.style),I(t).unwrap()),!0

for word_paste_bundle in (
    "js/plugins/word_paste.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        word_paste_bundle,
        f'{word_paste_bundle}: a paragraph border survives the unwrap',
        re.compile(
            r'(([\w$]+)&&"P"===\2\.tagName&&"DIV"===\2\.parentNode\.tagName&&1==\2\.parentNode\.children\.length&&)'
            r'([\w$]+\(\2\)\.unwrap\(\)),!0'
        ),
        lambda m: (
            f'{m[1]}((function(frP,frDiv){{var frSides=["top","right","bottom","left"],'
            f'frDrawn=frSides.filter(function(frSide){{var frStyle=frDiv.getPropertyValue("border-"+frSide+"-style");'
            f'return frStyle&&"none"!==frStyle&&"hidden"!==frStyle}});'
            f'frDrawn.length&&frP.style.removeProperty("border"),'
            f'frDrawn.forEach(function(frSide){{frP.style.setProperty("border-"+frSide,frDiv.getPropertyValue("border-"+frSide))}}),'
            f'frSides.forEach(function(frSide){{frDiv.getPropertyValue("padding-"+frSide)&&'
            f'frP.style.setProperty("padding-"+frSide,frDiv.getPropertyValue("padding-"+frSide))}})}})'
            f'({m[2]},{m[2]}.parentNode.style),{m[3]}),!0'
        ),
        lambda c: 'frDrawn.length&&frP.style.removeProperty("border")' in c
    )


# ── Fix 30: core + AI bundles — the AI popup stays on screen ───────────────
#
# AI Assist keeps its popup in the editor box, its bottom on the bottom of the
# editing area (or of the window). position.at() flips a popup above its anchor
# when it doesn't fit below, adding the popup parent's page offset to the top it
# was given; AI Assist's top already holds that offset, so the check counted the
# box's offset twice: in a dialog, or once the editor sat ~400px down a page
# with a short body, the popup jumped above the editor when the answer came and
# the dialog clipped it, hiding Insert and Close. Leave a popup in the editor
# box where its plugin put it (only AI Assist positions one there), and have AI
# Assist keep its popup's top, and the X on its corner, below the top of the
# window and of any scrolling or clipping box the editor is in. (5.6.1 also
# moves a popup that fits neither below nor above up into the window, from the
# same sum; a popup in the editor box is left out of that too.)
#
# Upstream patterns (variable names change each release):
#   core: !g.helpers.isMobile()&&g.$tb&&r.parent().length&&r.parent().get(0)!==g.$tb.get(0)?(o=r.parent().offset().top,…
#         (5.6.0 and before: …!==g.$tb.get(0)&&(o=r.parent().offset().top,…)
#   AI:   T.opts.toolbarBottom&&(r=n<0?Math.abs(n)+i+i:n+i),r+=T.helpers.scrollTop(),
#         (5.5.0 and before added T.$box.offset().top here; 5.6.0 passes a page top)
#
# Fixed patterns:
#   core: …&&r.parent().get(0)!==g.$tb.get(0)&&!(g.$box&&r.parent().get(0)===g.$box.get(0))?(o=r.parent().offset().top,…
#   AI:   T.opts.toolbarBottom&&(…),r=Math.max(r,function(e){for(var t=0;e&&1===e.nodeType&&e!==e.ownerDocument.body;
#           e=e.parentNode)/auto|scroll|hidden|clip|overlay/.test(getComputedStyle(e).overflowY)&&(t=Math.max(t,
#           e.getBoundingClientRect().top));return t}(T.$box[0].parentNode)+15),r+=T.helpers.scrollTop(),

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: a popup in the editor box is not flipped above it',
        re.compile(
            r'(!([\w$]+)\.helpers\.isMobile\(\)&&\2\.\$tb&&([\w$]+)\.parent\(\)\.length&&'
            r'\3\.parent\(\)\.get\(0\)!==\2\.\$tb\.get\(0\))\?\(([\w$]+)=\3\.parent\(\)\.offset\(\)\.top,'
        ),
        lambda m: f'{m[1]}&&!({m[2]}.$box&&{m[3]}.parent().get(0)==={m[2]}.$box.get(0))?({m[4]}={m[3]}.parent().offset().top,',
        lambda c: re.search(r'&&!\(([\w$]+)\.\$box&&[\w$]+\.parent\(\)\.get\(0\)===\1\.\$box\.get\(0\)\)\?\(', c) is not None
    )

for ai_bundle in (
    "js/plugins/ai_assist.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        ai_bundle,
        f'{ai_bundle}: the AI popup keeps its top inside the window and its scroll box',
        re.compile(
            r'(([\w$]+)\.opts\.toolbarBottom&&\(([\w$]+)=[\w$]+<0\?Math\.abs\([\w$]+\)\+[\w$]+\+[\w$]+:[\w$]+\+[\w$]+\),)'
            r'(\3\+=\2\.helpers\.scrollTop\(\),)'
        ),
        lambda m: (
            f'{m[1]}{m[3]}=Math.max({m[3]},function(e){{for(var t=0;e&&1===e.nodeType&&e!==e.ownerDocument.body;'
            f'e=e.parentNode)/auto|scroll|hidden|clip|overlay/.test(getComputedStyle(e).overflowY)&&'
            f'(t=Math.max(t,e.getBoundingClientRect().top));return t}}({m[2]}.$box[0].parentNode)+15),{m[4]}'
        ),
        lambda c: '/auto|scroll|hidden|clip|overlay/.test(getComputedStyle(e).overflowY)' in c
    )


# ── Fix 31: AI bundles — Esc closes the AI popup ────────────────────────────
#
# The AI Assist popup is marked fr-do-not-hide and its X has tabindex=-1, so
# Esc (handled by the popup's keyboard navigation, which only hides popups that
# allow it) left it open and a keyboard user couldn't close it. Esc pressed in
# the popup now closes it as the X does, and goes no further, so a dialog the
# editor sits in stays open.
#
# Upstream pattern (variable names change each release):
#   f.on("keydown",O),l.bindPopup(f),T.events.on("popups.hide.aiAssist.promptPopup",B)
#
# Fixed pattern:
#   …,T.events.on("popups.hide.aiAssist.promptPopup",B),T.events.on("popup.tab",function(e){
#     if("Escape"===e.key&&f&&f.isVisible()&&f.get(0).contains(e.target))return e.preventDefault(),
#     e.stopPropagation(),f.removeClass("fr-do-not-hide"),T.popups.hide("aiAssist.promptPopup"),!1})

for ai_bundle in (
    "js/plugins/ai_assist.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        ai_bundle,
        f'{ai_bundle}: Esc closes the AI popup',
        re.compile(
            r'(\.on\("keydown",[\w$]+\),[\w$]+\.bindPopup\(([\w$]+)\),'
            r'([\w$]+)\.events\.on\("popups\.hide\.aiAssist\.promptPopup",[\w$]+\))'
        ),
        lambda m: (
            f'{m[1]},{m[3]}.events.on("popup.tab",function(e){{if("Escape"===e.key&&{m[2]}&&{m[2]}.isVisible()'
            f'&&{m[2]}.get(0).contains(e.target))return e.preventDefault(),e.stopPropagation(),'
            f'{m[2]}.removeClass("fr-do-not-hide"),{m[3]}.popups.hide("aiAssist.promptPopup"),!1}})'
        ),
        lambda c: '.events.on("popup.tab",function(e){if("Escape"===e.key&&' in c
    )


# ── Fix 32: core bundles — an expanded "more" row is as tall as its buttons ─
#
# The toolbar estimated an expanded "more" row's line count from its buttons'
# total width. The buttons wrap within the row's content box (after the
# padding-left that lines them up under their group button), so the estimate
# came up a line short at some widths (386–404px editors): the row, overflow:
# hidden, cut off its last line, AI Assist included. Count the lines the
# buttons actually wrap to, for every expanded row (a row that fits the
# estimate can still wrap, so the estimate no longer decides).
#
# Upstream pattern (variable names change each release):
#   s.hasClass("fr-expanded")&&(…,T.$tb.outerWidth()<n)?(i=Math.floor(n/T.$tb.outerWidth()),
#     n+=i*(n/s[0].childElementCount),i=Math.ceil(n/T.$tb.outerWidth()),
#     a=(T.helpers.getPX(a.css("height"))+e+t)*i,s.css("height",a)):s.css("height","")
#   (5.6.0 and before: …,T.$tb.outerWidth()<n&&(…,s.css("height",a))):s.css("height",""), which kept
#   the height an expanded row had once it fitted)
#
# Fixed pattern:
#   s.hasClass("fr-expanded")&&(…,!0)?(a=T.helpers.getPX(a.css("height"))+e+t,n=1/0,e=-1/0,
#     i.each(function(){var frR=this.getBoundingClientRect();frR.height&&(n=Math.min(n,frR.bottom),
#     e=Math.max(e,frR.bottom))}),i=e<n?1:1+Math.round((e-n)/a),s.css("height",1<i?a*i:"")):s.css("height","")

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: an expanded "more" row is as tall as its buttons',
        re.compile(
            r'([\w$]+)\.\$tb\.outerWidth\(\)<([\w$]+)\)\?\(([\w$]+)=Math\.floor\(\2/\1\.\$tb\.outerWidth\(\)\),'
            r'\2\+=\3\*\(\2/([\w$]+)\[0\]\.childElementCount\),\3=Math\.ceil\(\2/\1\.\$tb\.outerWidth\(\)\),'
            r'([\w$]+)=\(\1\.helpers\.getPX\(\5\.css\("height"\)\)\+([\w$]+)\+([\w$]+)\)\*\3,\4\.css\("height",\5\)\)'
        ),
        lambda m: (
            f'!0)?({m[5]}={m[1]}.helpers.getPX({m[5]}.css("height"))+{m[6]}+{m[7]},{m[2]}=1/0,{m[6]}=-1/0,'
            f'{m[3]}.each(function(){{var frR=this.getBoundingClientRect();frR.height&&'
            f'({m[2]}=Math.min({m[2]},frR.bottom),{m[6]}=Math.max({m[6]},frR.bottom))}}),'
            f'{m[3]}={m[6]}<{m[2]}?1:1+Math.round(({m[6]}-{m[2]})/{m[5]}),'
            f'{m[4]}.css("height",1<{m[3]}?{m[5]}*{m[3]}:""))'
        ),
        lambda c: 'var frR=this.getBoundingClientRect();' in c
    )


# ── Fix 33: core bundles — a shortcut runs a plugin command with the editor ──
#
# When no toolbar button takes a shortcut's command, the shortcuts module ran
# the command's callback unbound and without arguments, so a plugin command
# (AI Assist's Cmd/Ctrl+Shift+I in an editor without that button) threw a
# TypeError. Call it as the command module does: this = the editor, then the
# command name and the shortcut's value, if it has one.
#
# Upstream pattern (variable names change each release):
#   r.events.trigger("shortcut",[e,n,o]) … "keydown"===e.type&&((r.commands[n]||Z.COMMANDS[n].callback)(),i=!0)
#
# Fixed pattern:
#   … "keydown"===e.type&&(r.commands[n]?r.commands[n]():Z.COMMANDS[n].callback.apply(r,null==o?[n]:[n,o]),i=!0)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: a shortcut runs a plugin command with the editor',
        re.compile(
            r'(\.events\.trigger\("shortcut",\[[\w$]+,[\w$]+,([\w$]+)\]\).{0,200}?"keydown"===[\w$]+\.type&&)'
            r'\(\(([\w$]+)\.commands\[([\w$]+)\]\|\|([\w$]+)\.COMMANDS\[\4\]\.callback\)\(\),'
        ),
        lambda m: (
            f'{m[1]}({m[3]}.commands[{m[4]}]?{m[3]}.commands[{m[4]}]():'
            f'{m[5]}.COMMANDS[{m[4]}].callback.apply({m[3]},null=={m[2]}?[{m[4]}]:[{m[4]},{m[2]}]),'
        ),
        lambda c: re.search(r'\.COMMANDS\[[\w$]+\]\.callback\.apply\([\w$]+,null==[\w$]+\?\[', c) is not None
    )


# ── Fix 34: core bundles — a WebKit copy is not taken for Word ──────────────
#
# The paste module's Word check matched caret-color: rgb(0, 0, 0), which Safari,
# Apple Mail and Notes write on every copy, so pasting an Apple Mail reply asked
# about Microsoft Word and ran the Word clean-up. Office content still carries
# its own markers (mso-, class=Mso, w:WordDocument, OneNote.File, …).
#
# Upstream pattern:
#   …|OneNote\.File|caret-color:\s*rgb\(0,\s*0,\s*0\)|OutlineElement|…
#
# Fixed pattern:
#   …|OneNote\.File|OutlineElement|…

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: a WebKit copy is not taken for Word',
        re.compile(r'(\|OneNote\\\.File)\|caret-color:\\s\*rgb\\\(0,\\s\*0,\\s\*0\\\)(\|OutlineElement\|)'),
        lambda m: f'{m[1]}{m[2]}',
        lambda c: r'|OneNote\.File|OutlineElement|' in c
    )


# ── Fix 35: core bundles — selection actions leave the toolbar its focus ────
#
# 150 ms after a key-up Froala 5 shows the floating selection actions (Improve
# Writing) over a selection, and popups.show() focuses the editor again: Alt+F10
# with words selected moved the focus to the toolbar and straight back. Only
# open the selection actions while the editor has the focus; an open one is
# still moved with the selection.
#
# Upstream pattern (variable names change each release):
#   t.hasClass("fr-active")?(…position.at(…)):(s.popups.show("selectionActions.buttons",e.left,e.top),…)
#
# Fixed pattern:
#   t.hasClass("fr-active")?(…):s.core.hasFocus()&&(s.popups.show("selectionActions.buttons",e.left,e.top),…)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: selection actions leave the toolbar its focus',
        re.compile(r'\)\):\(([\w$]+)\.popups\.show\("selectionActions\.buttons",'),
        lambda m: f')):{m[1]}.core.hasFocus()&&({m[1]}.popups.show("selectionActions.buttons",',
        lambda c: re.search(r'\.core\.hasFocus\(\)&&\([\w$]+\.popups\.show\("selectionActions\.buttons",', c) is not None
    )


# ── Fix 36: core bundles — undo after typing stops saving a step every time ─
#
# keys.forceUndo() (run before every undo and redo) saves the typing still
# waiting for its undo step and cancels that timer, but kept the timer's handle,
# so from the first keystroke on every undo saved a step first. When saving
# changes the snapshot (an html.get hook that re-serialises the DOM), that
# dropped the redo stack and undo kept restoring the same state.
#
# Froala clears the handle since 5.6.1, with the code this fix wrote
# (forceUndo:function(){n&&(clearTimeout(n),n=null,g.undo.saveStep(),o=null)}),
# so there is nothing left to apply.


# ── Fix 37: core bundles — formatting into a non-editable wrapper of blocks ─
#
# With allowStylingOnNonEditable, format.apply re-entered a non-editable
# ancestor that isn't a block tag. For a wrapper that holds blocks (PA's
# <signature contenteditable="false"><p>…</p></signature>) it went back down to
# the block and up to the wrapper again until the stack overflowed: Bold over a
# selection ending in the signature formatted nothing. Skip such a wrapper and
# go on after it, as is done without allowStylingOnNonEditable; an inline
# non-editable element (a merge tag) is still formatted whole.
#
# Upstream pattern (variable names change each release):
#   if(M.opts.allowStylingOnNonEditable){if(!M.node.isBlock(n))return void $(n,s,l);
#
# Fixed pattern:
#   if(M.opts.allowStylingOnNonEditable){if(!M.node.isBlock(n))return void([].some.call(n.querySelectorAll("*"),
#     M.node.isBlock)?n.nextSibling&&!M.node.hasClass(n.nextSibling,"fr-marker")&&$(n.nextSibling,s,l):$(n,s,l));

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: formatting skips a non-editable wrapper of blocks',
        re.compile(
            r'(\.opts\.allowStylingOnNonEditable\)\{)if\(!([\w$]+)\.node\.isBlock\(([\w$]+)\)\)'
            r'return void ([\w$]+)\(\3,([\w$]+),([\w$]+)\);'
        ),
        lambda m: (
            f'{m[1]}if(!{m[2]}.node.isBlock({m[3]}))return void([].some.call({m[3]}.querySelectorAll("*"),{m[2]}.node.isBlock)'
            f'?{m[3]}.nextSibling&&!{m[2]}.node.hasClass({m[3]}.nextSibling,"fr-marker")&&{m[4]}({m[3]}.nextSibling,{m[5]},{m[6]})'
            f':{m[4]}({m[3]},{m[5]},{m[6]}));'
        ),
        lambda c: re.search(r'\.querySelectorAll\("\*"\),[\w$]+\.node\.isBlock\)\?', c) is not None
    )


# ── Fix 38: core bundles — formatting goes around a non-editable wrapper of blocks
#
# Fix 37 covered the walk entering such a wrapper from inside. The walk also
# meets it from outside, as the next node after a block or as a sibling of
# inline text, and with allowStylingOnNonEditable it then wrapped it whole in
# the format: Select All + Bold saved <strong><signature><p>…</p></signature>
# </strong>, and the recipient read the whole signature in bold (italic,
# underline, colour and size alike). Treat a wrapper that holds blocks as
# Froala does any non-editable element without allowStylingOnNonEditable: go
# on after it, unless the selection ends inside it. An inline non-editable
# element (a merge tag) is still formatted whole.
#
# Upstream patterns (variable names change each release):
#   walk start: "false"===t){if(!M.opts.allowStylingOnNonEditable)return void(a.nextSibling&&!x(a.nextSibling)
#                 .hasClass("fr-marker")&&$(a.nextSibling,s,l));
#   sibling loop: E.tagName&&E.hasAttribute("contenteditable")&&"false"===E.getAttribute("contenteditable")
#                 &&!M.opts.allowStylingOnNonEditable&&!E.classList.contains("fr-anchor")
#
# Fixed patterns:
#   walk start: …;if(!M.node.isBlock(a)&&[].some.call(a.querySelectorAll("*"),M.node.isBlock))return void(
#                 !a.querySelector(".fr-marker")&&a.nextSibling&&!x(a.nextSibling).hasClass("fr-marker")
#                 &&$(a.nextSibling,s,l));
#   sibling loop: …&&(!M.opts.allowStylingOnNonEditable||!M.node.isBlock(E)&&[].some.call(
#                 E.querySelectorAll("*"),M.node.isBlock))&&!E.classList.contains("fr-anchor")

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: formatting from outside goes around a non-editable wrapper of blocks',
        re.compile(
            r'("false"===[\w$]+\)\{if\(!([\w$]+)\.opts\.allowStylingOnNonEditable\)return void\(([\w$]+)\.nextSibling&&'
            r'!([\w$]+)\(\3\.nextSibling\)\.hasClass\("fr-marker"\)&&([\w$]+)\(\3\.nextSibling,([\w$]+),([\w$]+)\)\);)'
            r'(?!if\(!)'
        ),
        lambda m: (
            f'{m[1]}if(!{m[2]}.node.isBlock({m[3]})&&[].some.call({m[3]}.querySelectorAll("*"),{m[2]}.node.isBlock))'
            f'return void(!{m[3]}.querySelector(".fr-marker")&&{m[3]}.nextSibling&&'
            f'!{m[4]}({m[3]}.nextSibling).hasClass("fr-marker")&&{m[5]}({m[3]}.nextSibling,{m[6]},{m[7]}));'
        ),
        lambda c: re.search(
            r'allowStylingOnNonEditable\)return void\([^;]*\);if\(![\w$]+\.node\.isBlock\(([\w$]+)\)&&'
            r'\[\]\.some\.call\(\1\.querySelectorAll\("\*"\),[\w$]+\.node\.isBlock\)\)return void\(!\1\.querySelector',
            c,
        ) is not None
    )
    apply_fix(
        core_bundle,
        f'{core_bundle}: formatting a run of siblings goes around a non-editable wrapper of blocks',
        re.compile(
            r'(([\w$]+)\.tagName&&\2\.hasAttribute\("contenteditable"\)&&"false"===\2\.getAttribute\("contenteditable"\)&&)'
            r'!([\w$]+)\.opts\.allowStylingOnNonEditable(&&!\2\.classList\.contains\("fr-anchor"\))'
        ),
        lambda m: (
            f'{m[1]}(!{m[3]}.opts.allowStylingOnNonEditable||!{m[3]}.node.isBlock({m[2]})&&'
            f'[].some.call({m[2]}.querySelectorAll("*"),{m[3]}.node.isBlock)){m[4]}'
        ),
        lambda c: re.search(
            r'&&\(![\w$]+\.opts\.allowStylingOnNonEditable\|\|![\w$]+\.node\.isBlock\(([\w$]+)\)&&'
            r'\[\]\.some\.call\(\1\.querySelectorAll\("\*"\),[\w$]+\.node\.isBlock\)\)&&!\1\.classList\.contains\("fr-anchor"\)',
            c,
        ) is not None
    )


# ── Fix 39: image bundles — an image copied in Safari or Apple Mail is uploaded
#
# The image paste handler leaves OneNote content to the HTML paste, before it
# looks for the clipboard's image file. Its OneNote check matched
# caret-color: rgb(, which Safari, Apple Mail and Notes write on every copy, so
# an image copied there was never read from the clipboard: Apple Mail's
# webkit-fake-url:// image was dropped, and Safari's was linked to the page it
# came from instead of uploaded. Look for OneNote's own markers instead
# (OneNote.File, OutlineElement), as the core's Word check does since Fix 34.
#
# Upstream pattern (variable names change each release):
#   e=/caret-color:\s*rgb\(/.test(t)||/direction:\s*ltr.*margin-top:\s*0in/.test(t)||…
#
# Fixed pattern:
#   e=/OneNote\.File|OutlineElement/.test(t)||/direction:\s*ltr.*margin-top:\s*0in/.test(t)||…

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins/files_manager.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: an image copied in Safari or Apple Mail is uploaded',
        re.compile(
            r'/caret-color:\\s\*rgb\\\(/(\.test\([\w$]+\)\|\|/direction:\\s\*ltr\.\*margin-top:\\s\*0in/\.test\()'
        ),
        lambda m: r'/OneNote\.File|OutlineElement/' + m[1],
        lambda c: r'/OneNote\.File|OutlineElement/.test(' in c and r'/caret-color:\s*rgb\(/.test(' not in c,
        count=0,
    )


# ── Fix 40: AI bundles — Enter in the AI prompt asks, or inserts the suggestion
#
# Once a suggestion is shown, the popup's keyboard navigation took Enter in the
# prompt for its visible submit button, Insert, and ran it as a command. Insert
# is a click handler, not a command, so Enter did nothing: a follow-up typed
# under a suggestion was never asked (the plugin's own Enter handler, which
# asks, never got the key). Enter in the prompt now asks what is typed there,
# as the arrow button does, and on an empty prompt under a suggestion it
# inserts the suggestion, as Insert does.
#
# Upstream pattern (variable names change each release):
#   f.on("click",'.fr-command[data-cmd="aiAssistInsert"]',N),…,f.on("click",".fr-ai-assist-submit-btn",w),
#     f.on("input",".fr-ai-assist-prompt-input",y),f.on("keydown",O),l.bindPopup(f),
#     T.events.on("popups.hide.aiAssist.promptPopup",B)
#
# Fixed pattern:
#   …,T.events.on("popups.hide.aiAssist.promptPopup",B),T.events.on("popup.tab",function(e){
#     if("Enter"===e.key&&!e.isComposing&&f&&f.isVisible()&&e.target&&e.target.classList&&
#     e.target.classList.contains("fr-ai-assist-prompt-input")){if(e.target.value.trim())return
#     e.preventDefault(),e.stopPropagation(),w(),!1;if(!f.find(".fr-ai-assist-response-layer").hasClass("fr-hidden")
#     &&f.find(".fr-ai-assist-response-content").html())return e.preventDefault(),e.stopPropagation(),N(),!1}})

for ai_bundle in (
    "js/plugins/ai_assist.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        ai_bundle,
        f'{ai_bundle}: Enter in the AI prompt asks, or inserts the suggestion',
        re.compile(
            r'([\w$]+)\.on\("click",\'\.fr-command\[data-cmd="aiAssistInsert"\]\',([\w$]+)\),'
            r'\1\.on\("click",\'\.fr-command\[data-cmd="aiAssistRefresh"\]\',[\w$]+\),'
            r'\1\.on\("click","\.fr-ai-assist-submit-btn",([\w$]+)\),'
            r'\1\.on\("input","\.fr-ai-assist-prompt-input",[\w$]+\),\1\.on\("keydown",[\w$]+\),'
            r'[\w$]+\.bindPopup\(\1\),([\w$]+)\.events\.on\("popups\.hide\.aiAssist\.promptPopup",[\w$]+\)'
        ),
        lambda m: (
            f'{m[0]},{m[4]}.events.on("popup.tab",function(e){{if("Enter"===e.key&&!e.isComposing&&{m[1]}&&'
            f'{m[1]}.isVisible()&&e.target&&e.target.classList&&e.target.classList.contains("fr-ai-assist-prompt-input"))'
            f'{{if(e.target.value.trim())return e.preventDefault(),e.stopPropagation(),{m[3]}(),!1;'
            f'if(!{m[1]}.find(".fr-ai-assist-response-layer").hasClass("fr-hidden")&&'
            f'{m[1]}.find(".fr-ai-assist-response-content").html())return e.preventDefault(),e.stopPropagation(),{m[2]}(),!1}}}})'
        ),
        lambda c: 'e.target.classList.contains("fr-ai-assist-prompt-input")){if(e.target.value.trim())' in c
    )


# ── Fix 41: AI bundles — the AI popup is moved up when the answer makes it tall
#
# AI Assist places its popup with its bottom on the bottom of the editing area
# (or of the window), sized for the empty prompt. When the answer arrives the
# popup grows downwards, and it was only moved back up if the top of the
# editing area plus the popup's new height still fitted in the window: with the
# editor low on a page or in a dialog it stayed put, ran off the bottom of the
# window, and Insert couldn't be reached. Move it whenever the editing area is
# in the window (Fix 30 keeps its top below the window's and scroll box's top);
# once the editing area has scrolled out of the window the popup stays with it.
#
# Upstream pattern (variable names change each release):
#   t=(r=T.$wp[0].getBoundingClientRect()).bottom,n=r.top,…,f.isVisible()&&n+(f.height()+i+20)<a&&(…position.at(null,r,f))
#
# Fixed pattern:
#   t=(r=T.$wp[0].getBoundingClientRect()).bottom,n=r.top,…,f.isVisible()&&n<a&&0<t&&(…position.at(null,r,f))

for ai_bundle in (
    "js/plugins/ai_assist.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        ai_bundle,
        f'{ai_bundle}: the AI popup is moved up when the answer makes it tall',
        re.compile(
            r'(([\w$]+)=\(([\w$]+)=[\w$]+\.\$wp\[0\]\.getBoundingClientRect\(\)\)\.bottom,([\w$]+)=\3\.top,'
            r'[\s\S]{0,1200}?"aiAssist\.promptPopup",null,[\w$]+\):[\w$]+\.isVisible\(\)&&)'
            r'\4\+\([\w$]+\.height\(\)\+[\w$]+\+20\)<([\w$]+)&&'
        ),
        lambda m: f'{m[1]}{m[4]}<{m[5]}&&0<{m[2]}&&',
        lambda c: re.search(
            r'"aiAssist\.promptPopup",null,[\w$]+\):[\w$]+\.isVisible\(\)&&[\w$]+<[\w$]+&&0<[\w$]+&&', c
        ) is not None
    )


# ── Fix 42: find_and_replace bundles — the popup opens inside the editor ────
#
# The popup goes in the toolbar (absolute), but its left was the editor box's
# right edge in window coordinates minus 500, so an editor away from the page's
# left (a dialog, a column) had it pushed right by that much, past the editor and
# cut off by the dialog. It was also placed before it is shown, while it has no
# width. It is now placed once shown: right-aligned in the editor box (never left
# of the box or the window), in its container's coordinates, 46px down as before.
#
# Upstream pattern (variable names change each release):
#   n=(t.style.position="absolute",o=n.right-500,l=46,t.offsetWidth),a=t.offsetHeight,
#   n=(0<=o&&…?(t.style.left=…o…):(t.style.left=…window.innerWidth/2…),s.selection.text().trim()),
#   a=(s.popups.show("findReplace.popup"),
#
# Fixed pattern:
#   n=(t.style.position="absolute",s.selection.text().trim()),
#   a=(s.popups.show("findReplace.popup"),o=s.$box[0].getBoundingClientRect(),
#   l=t.parentNode.getBoundingClientRect(),t.style.left=Math.max(Math.max(o.left,0),o.right-t.offsetWidth)-l.left+"px",
#   t.style.top="46px",

for find_bundle in (
    "js/plugins/find_and_replace.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        find_bundle,
        f'{find_bundle}: Find and Replace opens inside the editor',
        re.compile(
            r'(?P<n>[\w$]+)=\((?P<t>[\w$]+)\.style\.position="absolute",(?P<o>[\w$]+)=(?P=n)\.right-500,'
            r'(?P<l>[\w$]+)=46,(?P=t)\.offsetWidth\),(?P<a>[\w$]+)=(?P=t)\.offsetHeight,'
            r'(?P=n)=\(0<=(?P=o)&&0<=(?P=l)&&(?P=o)\+(?P=n)<=window\.innerWidth&&(?P=l)\+(?P=a)<=window\.innerHeight'
            r'\?\((?P=t)\.style\.left="".concat\((?P=o),"px"\),(?P=t)\.style\.top="".concat\((?P=l),"px"\)\)'
            r':\((?P=t)\.style\.left="".concat\(window\.innerWidth/2-(?P=n)/2,"px"\),'
            r'(?P=t)\.style\.top="".concat\(window\.innerHeight/20-(?P=a)/12,"px"\)\),'
            r'(?P<s>[\w$]+)\.selection\.text\(\)\.trim\(\)\),(?P=a)=\((?P=s)\.popups\.show\("findReplace\.popup"\),'
        ),
        lambda m: (
            f'{m["n"]}=({m["t"]}.style.position="absolute",{m["s"]}.selection.text().trim()),'
            f'{m["a"]}=({m["s"]}.popups.show("findReplace.popup"),'
            f'{m["o"]}={m["s"]}.$box[0].getBoundingClientRect(),{m["l"]}={m["t"]}.parentNode.getBoundingClientRect(),'
            f'{m["t"]}.style.left="".concat(Math.max(Math.max({m["o"]}.left,0),{m["o"]}.right-{m["t"]}.offsetWidth)-{m["l"]}.left,"px"),'
            f'{m["t"]}.style.top="46px",'
        ),
        lambda c: re.search(
            r'\.popups\.show\("findReplace\.popup"\),[\w$]+=[\w$]+\.\$box\[0\]\.getBoundingClientRect\(\),', c
        ) is not None
    )


# ── Fix 43: core bundles — style inlining leaves the editing area's rules out ─
#
# With useClasses: false, html.get copies every page rule that matches the
# content into the content's inline styles. Froala's CSS has two kinds of rule:
# .fr-view rules are the content's own look (image alignment, table borders,
# quotes) and are meant to be copied; .fr-element rules dress the editing area
# (1px of padding each side of an image, the selected cell's highlight,
# user-select). Those were copied too: `.fr-element img {padding: 0 1px}` (the
# image plugin's CSS and every theme) went into every image of every saved
# email, so a full-width image ran 2px past its column and a phone scrolled the
# email sideways. Leave out the parts of a selector list that name
# .fr-element, and score the specificity on what is left.
#
# Upstream pattern (variable names change each release; the scorer is Fix 16's):
#   var C=p[h].selectorText.replace(/body \s tbody \.fr-view /g,"").replace(/::/g,":"),m=void 0;
#   try{m=w.el.querySelectorAll(C)}catch(O){m=[]}…return s}(p[h].selectorText,
#
# Fixed pattern:
#   var frContentSelector=p[h].selectorText.split(/,(?![^(]*\))/).filter(function(q){
#     return!/\.fr-element(?![\w-])/.test(q)}).join(","),C=frContentSelector.replace(…).replace(…),m=void 0;
#   try{m=C?w.el.querySelectorAll(C):[]}catch(O){m=[]}…return s}(frContentSelector,

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: style inlining leaves the editing area's rules out",
        re.compile(
            r'var ([\w$]+)=([\w$]+)\[([\w$]+)\]\.selectorText\.replace\(/body \\s tbody \\\.fr-view /g,""\)'
            r'\.replace\(/::/g,":"\),([\w$]+)=void 0;try\{\4=([\w$]+)\.el\.querySelectorAll\(\1\)\}'
            r'catch\(([\w$]+)\)\{\4=\[\]\}(.*?)return s\}\(\2\[\3\]\.selectorText,',
            re.S
        ),
        lambda m: (
            f'var frContentSelector={m[2]}[{m[3]}].selectorText.split(/,(?![^(]*\\))/)'
            r'.filter(function(q){return!/\.fr-element(?![\w-])/.test(q)}).join(","),'
            f'{m[1]}=frContentSelector.replace(/body \\s tbody \\.fr-view /g,"").replace(/::/g,":"),'
            f'{m[4]}=void 0;try{{{m[4]}={m[1]}?{m[5]}.el.querySelectorAll({m[1]}):[]}}catch({m[6]}){{{m[4]}=[]}}'
            f'{m[7]}return s}}(frContentSelector,'
        ),
        lambda c: 'var frContentSelector=' in c
    )


# ── Fix 44: core bundles — style inlining keeps a record per element ─────────
#
# html.get records, for each element and property, the specificity of the rule
# that set it, or 1e4 for a property in the element's own style, so that a less
# specific rule doesn't override it. The record was a plain object keyed by the
# element, and an object key is a string: every cell was the same key
# ("[object HTMLTableCellElement]"), every image another, every link its href.
# Once a cell with a border in its own style was read, "border" counted as
# every cell's own, and a later cell with any style of its own (an alignment,
# a width) was left without the table's grid; an image with a width of its own
# lost max-width:100% the same way. Key the record by the element (a Map).
#
# Upstream pattern (variable names change each release):
#   html.beforeGet"),[]),l={},c=[];…l[m[M]]||(l[m[M]]={});…l[m[M]][y]…for(c.sort(
#
# Fixed pattern:
#   html.beforeGet"),[]),l=new Map,c=[];…l.has(m[M])||l.set(m[M],{});…l.get(m[M])[y]…for(c.sort(

def record_per_element(m):
    record = m['record']
    body = re.sub(
        rf'(?<![\w$.]){re.escape(record)}\[([\w$]+\[[\w$]+\])\]\|\|\({re.escape(record)}\[\1\]=\{{\}}\)',
        lambda n: f'{record}.has({n[1]})||{record}.set({n[1]},{{}})',
        m['body'],
    )
    body = re.sub(
        rf'(?<![\w$.]){re.escape(record)}\[([\w$]+\[[\w$]+\])\]',
        lambda n: f'{record}.get({n[1]})',
        body,
    )
    return f'{m["head"]}{record}=new Map,{body}{m["tail"]}'

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: style inlining keeps a record per element',
        re.compile(
            r'(?P<head>\.trigger\("html\.beforeGet"\),\[\]\),)(?P<record>[\w$]+)=\{\},'
            r'(?P<body>.*?)(?P<tail>for\([\w$]+\.sort\()',
            re.S
        ),
        record_per_element,
        lambda c: re.search(r'\.trigger\("html\.beforeGet"\),\[\]\),[\w$]+=new Map,', c) is not None
    )


# ── Fix 45: core bundles — imageOutputSize writes no height="auto" ───────────
#
# imageOutputSize gives an image its missing width/height attributes (what
# Outlook sizes it by) from its CSS size, or else from its size on screen. The
# usual fluid email image is styled `height: auto` with a width attribute only
# (a press release's), and got height="auto", which is no valid attribute
# value. Take the height from a CSS height in pixels, or from the screen when
# there is no CSS height; a keyword like auto writes none, which is what it
# means. (Measuring it on screen instead would freeze a fluid image's height
# at its size in the composer, out of proportion on a phone.) The core writes
# the attributes since 5.6.1 (see Fix 1); before, the image plugin did.
#
# Upstream pattern (variable names change each release; Fix 1 guards it):
#   r=o.style.height||k(o).height()
#
# Fixed pattern:
#   r=(/^\d+(\.\d+)?(px)?$/.test(o.style.height)?o.style.height:!o.style.height&&k(o).height())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: imageOutputSize writes no height="auto"',
        re.compile(r'([\w$]+)\.style\.height\|\|([\w$]+)\(\1\)\.height\(\)'),
        lambda m: (
            r'(/^\d+(\.\d+)?(px)?$/.test('
            f'{m[1]}.style.height)?{m[1]}.style.height'
            f':!{m[1]}.style.height&&{m[2]}({m[1]}).height())'
        ),
        lambda c: re.search(r'\(px\)\?\$/\.test\([\w$]+\.style\.height\)', c) is not None,
    )


# ── Fix 46: core bundles — lists that look the same are joined ──────────────
#
# clean.lists joins a list to the list just before it only when their opening
# tags are identical, attribute for attribute, so lists that look the same
# stayed apart, a gap between them:
# - Froala marks the first element of a paste with data-pasted="true" and
#   never takes it off. Word for the web writes one <ul> per item, and its
#   paste came out as a list of one item and a list of the rest.
# - A pasted list keeps styles the bullet button's plain <ul> has not: Word for
#   the web's list-style-type: disc, Google Docs' margin-top:0;margin-bottom:0.
#   A pasted item taken out with Backspace and bulleted again became a list of
#   its own.
# Join two lists that show the same thing: the same tag, direction, start,
# type and class, and the same marker and indent as the browser draws them
# (list-style, margins and padding on the sides). Space above and below, and
# data- attributes, don't keep them apart. A list with another marker or
# indent stays apart.
#
# Upstream pattern (variable names change each release):
#   if(w.node.isList(n.previousSibling)&&w.node.openTagString(n)===w.node.openTagString(n.previousSibling))
#
# Fixed pattern:
#   if(w.node.isList(n.previousSibling)&&function(frSameList){return frSameList(n)===frSameList(n.previousSibling)}(
#     function(q){…tag, dir, start, type, reversed, class + computed list-style and side margins/padding…}))

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: lists that look the same are joined',
        re.compile(
            r'if\(([\w$]+)\.node\.isList\(([\w$]+)\.previousSibling\)&&\1\.node\.openTagString\(\2\)'
            r'===\1\.node\.openTagString\(\2\.previousSibling\)\)'
        ),
        lambda m: (
            f'if({m[1]}.node.isList({m[2]}.previousSibling)&&function(frSameList){{'
            f'return frSameList({m[2]})===frSameList({m[2]}.previousSibling)}}(function(q){{'
            'var g={};try{g=(q.ownerDocument.defaultView||window).getComputedStyle(q)}catch(frError){}'
            'return[q.tagName,q.getAttribute("dir"),q.getAttribute("start"),q.getAttribute("type"),'
            'q.hasAttribute("reversed"),q.getAttribute("class"),g.listStyleType,g.listStyleImage,'
            'g.listStylePosition,g.marginLeft,g.marginRight,g.paddingLeft,g.paddingRight,g.direction].join("|")}))'
        ),
        lambda c: 'frSameList' in c,
    )


# ── Fix 47: core bundles — a clicked cell formats the text the caret is in ───
#
# A click in a table cell marks the cell selected (.fr-selected-cell), and with
# one selected cell the format module formats the whole cell: Bold with the
# caret on one line of a cell made every line bold, and a bullet list took the
# whole cell. Fix 8 let an inline format through when text is selected in the
# cell, but a list (or any block command: paragraph format, indent, quote)
# with text selected in the cell did nothing at all: the cell was let go, and
# the command was still cancelled. A cell that only holds the caret or the
# selection was selected by the click that put them there, not chosen as a
# cell: let it go and run the command on the text, as in any other block. A
# selection across cells keeps formatting whole cells.
#
# Upstream pattern (variable names change each release; Fix 8's condition):
#   if(!L&&1===r.length&&!M.selection.isCollapsed()&&(M.$el.find(".fr-selected-cell").removeClass(…),r=M.table.selectedCells())
#   …commands.before",function(e,t){var n=M.table&&0<M.table.selectedCells().length;
#     if(!L&&n&&["formatOLSimple",…,"clearFormatting"].includes(e))return M.undo.saveStep(),
#
# Fixed pattern:
#   if(!L&&1===r.length&&function(frHeldCell){…the selection starts and ends in it…}(r[0])&&(…)
#   …["formatOLSimple",…,"clearFormatting"].includes(e)&&(function frLetHeldCellGo(){…let a cell that holds the
#     selection go…}(),0<M.table.selectedCells().length))return M.undo.saveStep(),

held_cell = (
    'function(frHeldCell){{var frS={M}.selection.get(),frR=frS&&frS.rangeCount&&frS.getRangeAt(0);'
    'return!!frR&&frHeldCell.contains(frR.startContainer)&&frHeldCell.contains(frR.endContainer)}}'
)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: a clicked cell formats the text the caret is in (formats)',
        re.compile(
            r'if\(!([\w$]+)&&1===([\w$]+)\.length&&!([\w$]+)\.selection\.isCollapsed\(\)'
            r'&&\(\3\.\$el\.find\("\.fr-selected-cell"\)\.removeClass\("fr-selected-cell"\)'
        ),
        lambda m: (
            f'if(!{m[1]}&&1==={m[2]}.length&&' + held_cell.format(M=m[3]) + f'({m[2]}[0])'
            f'&&({m[3]}.$el.find(".fr-selected-cell").removeClass("fr-selected-cell")'
        ),
        lambda c: 'frHeldCell' in c and 'frLetHeldCellGo' in c,
    )
    # Only the block commands it takes over let the cell go: the table popup's own commands (rows, columns, cell
    # background, alignment) work on the marked cell.
    apply_fix(
        core_bundle,
        f'{core_bundle}: a clicked cell formats the text the caret is in (block commands)',
        re.compile(
            r'(\["formatOLSimple","formatOL","formatUL","paragraphFormat","paragraphStyle","outdent","indent","quote",'
            r'"clearFormatting"\]\.includes\(([\w$]+)\))\)return ([\w$]+)\.undo\.saveStep\(\),'
        ),
        lambda m: (
            f'{m[1]}&&(function frLetHeldCellGo(){{'
            f'var frC={m[3]}.table.selectedCells();1===frC.length&&' + held_cell.format(M=m[3]) + '(frC[0])'
            f'&&{m[3]}.$el.find(".fr-selected-cell").removeClass("fr-selected-cell")}}(),'
            f'0<{m[3]}.table.selectedCells().length))return {m[3]}.undo.saveStep(),'
        ),
        lambda c: 'frLetHeldCellGo' in c,
    )


# ── Fix 48: lists bundles — a list command leaves a non-editable wrapper alone ─
#
# The signature is a non-editable wrapper of paragraphs. Fixes 37 and 38 keep
# formatting out of it; a list command still turned its paragraphs into list
# items: Select All and the bullet button made the signature a bulleted list,
# and a selection that ended in it took its first line. Leave out the blocks
# inside a non-editable element of the editor, also when a list type is set.
#
# Upstream pattern (variable names change each release):
#   r=r.filter(function(e){return!A(e).closest(".fr-code-snippet").length})
#   …for(n=0;n<r.length;n++)"LI"==r[n].tagName&&(a=A(r[n].parentNode),t)&&a.css("list-style-type",
#
# Fixed pattern:
#   r=r.filter(function(e){return!A(e).closest(".fr-code-snippet").length&&!frNonEditable(e)})
#   …"LI"==r[n].tagName&&!frNonEditable(r[n])&&(a=A(r[n].parentNode),t)&&a.css("list-style-type",
#   (frNonEditable: the block's nearest contenteditable="false" ancestor lies inside the editor)

non_editable = (
    'function frNonEditable(q){{return!!(q=q.parentNode&&q.parentNode.closest'
    '&&q.parentNode.closest(\'[contenteditable="false"]\'))&&!!q.closest(".fr-element")}}'
)

for lists_bundle in (
    "js/plugins/lists.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        lists_bundle,
        f'{lists_bundle}: a list command leaves a non-editable wrapper alone',
        re.compile(
            r'([\w$]+)=\1\.filter\(function\(([\w$]+)\)\{return!([\w$]+)\(\2\)\.closest\("\.fr-code-snippet"\)\.length\}\)'
            r'(.*?)"LI"==([\w$]+)\[([\w$]+)\]\.tagName&&\(([\w$]+)=\3\(\5\[\6\]\.parentNode\),([\w$]+)\)'
            r'&&\7\.css\("list-style-type"',
            re.S
        ),
        lambda m: (
            f'{m[1]}={m[1]}.filter(function({m[2]}){{return!{m[3]}({m[2]}).closest(".fr-code-snippet").length'
            f'&&!(' + non_editable.format() + f')({m[2]})}})'
            f'{m[4]}"LI"=={m[5]}[{m[6]}].tagName&&!(' + non_editable.format() + f')({m[5]}[{m[6]}])'
            f'&&({m[7]}={m[3]}({m[5]}[{m[6]}].parentNode),{m[8]})&&{m[7]}.css("list-style-type"'
        ),
        lambda c: 'frNonEditable' in c,
    )


# ── Fix 49: core bundles — html.wrap puts the selection back where it fits ───
#
# html.wrap rebuilds a block's children, and when the selection's end node was
# among them it put a range back on the end node's copy, from the START
# offset to the end offset. That only fits a selection inside one node. A
# selection from one line into another node (Shift+Down into the signature's
# caret span, one character long) threw "IndexSizeError: Failed to execute
# 'setStart' on 'Range': The offset 2 is larger than the node's length (1)",
# and the list command stopped half done. Put the range back only when both
# offsets fit the node; the commands that wrap keep their own markers.
#
# Upstream pattern (variable names change each release):
#   s&&(e.innerHTML="",e.appendChild(o),u)&&(c=w.doc.createRange(),w.selection.get().removeAllRanges(),
#     c.setStart(l,f),c.setEnd(l,p),w.selection.get().addRange(c))
#
# Fixed pattern:
#   s&&(e.innerHTML="",e.appendChild(o),u&&function frRangeFits(q,a,b){…a and b <= q's length…}(l,f,p))&&(…)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: html.wrap puts the selection back where it fits',
        re.compile(
            r'([\w$]+)&&\(([\w$]+)\.innerHTML="",\2\.appendChild\(([\w$]+)\),([\w$]+)\)'
            r'&&\(([\w$]+)=([\w$]+)\.doc\.createRange\(\),\6\.selection\.get\(\)\.removeAllRanges\(\),'
            r'\5\.setStart\(([\w$]+),([\w$]+)\),\5\.setEnd\(\7,([\w$]+)\),\6\.selection\.get\(\)\.addRange\(\5\)\)'
        ),
        lambda m: (
            f'{m[1]}&&({m[2]}.innerHTML="",{m[2]}.appendChild({m[3]}),{m[4]}&&function frRangeFits(q,a,b){{'
            'if(!q)return!1;var z=q.nodeType===Node.TEXT_NODE?q.length:q.childNodes.length;return a<=z&&b<=z}'
            f'({m[7]},{m[8]},{m[9]}))&&({m[5]}={m[6]}.doc.createRange(),{m[6]}.selection.get().removeAllRanges(),'
            f'{m[5]}.setStart({m[7]},{m[8]}),{m[5]}.setEnd({m[7]},{m[9]}),{m[6]}.selection.get().addRange({m[5]}))'
        ),
        lambda c: 'frRangeFits' in c,
    )


# ── Fix 50: core bundles — html.wrap splits an inline wrapper at its lines ───
#
# With enter: ENTER_BR a line is the run of inline content between two <br>s,
# and html.wrap gives each run a temporary block so block commands (lists,
# alignment, paragraph format, indent) work on lines. Select All and a font,
# size or colour wrapped every line in one <span> around the <br>s; that span
# was one run, so the bullet button on one line made a single list item of
# every line, and Align Center centred them all. Before wrapping, split an
# inline element that holds <br>s (and no block) into one copy per line, the
# <br>s between them, as the lines were before the style. A non-editable
# element (a merge tag, the signature) is left whole.
#
# Upstream pattern (variable names change each release):
#   function l(e,t){var n=m();if(n=t?"div":n){for(var o=w.doc.createDocumentFragment(),
#
# Fixed pattern:
#   function l(e,t){var n=m();if(n=t?"div":n){(function frSplitLines(frEl){…})(e);for(var o=w.doc.createDocumentFragment(),

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: html.wrap splits an inline wrapper at its lines',
        re.compile(
            r'function ([\w$]+)\(([\w$]+),([\w$]+)\)\{var ([\w$]+)=([\w$]+)\(\);if\(\4=\3\?"div":\4\)\{'
            r'for\(var ([\w$]+)=([\w$]+)\.doc\.createDocumentFragment\(\)'
        ),
        lambda m: (
            f'function {m[1]}({m[2]},{m[3]}){{var {m[4]}={m[5]}();if({m[4]}={m[3]}?"div":{m[4]}){{'
            '(function frSplitLines(frEl){for(var frC=frEl.firstChild,frN;frC;frC=frN){frN=frC.nextSibling;'
            f'if(frC.nodeType===Node.ELEMENT_NODE&&"BR"!==frC.tagName&&!{m[7]}.node.isBlock(frC)'
            '&&"false"!==frC.contentEditable&&frC.querySelector("br")'
            f'&&!frC.querySelector({m[7]}.html.blockTagsQuery())){{'
            f'for(var frB;frB=frC.querySelector("br");){{var frR={m[7]}.doc.createRange(),frL=frC.cloneNode(!1);'
            'frR.setStart(frC,0),frR.setEndBefore(frB),frL.appendChild(frR.extractContents()),frL.removeAttribute("id"),'
            f'frL.firstChild&&frC.parentNode.insertBefore(frL,frC),frC.parentNode.insertBefore({m[7]}.doc.createElement("br"),frC),'
            f'frB.parentNode.removeChild(frB)}}frC.firstChild||frC.parentNode.removeChild(frC)}}}}}})({m[2]});'
            f'for(var {m[6]}={m[7]}.doc.createDocumentFragment()'
        ),
        lambda c: 'frSplitLines' in c,
    )


# ── Fix 51: core bundles — paste.clean takes its own undo snapshot ───────────
#
# paste.clean ends a paste by putting the snapshot taken when the paste began
# back as the step before it (undo.saveStep(y)), then forgets it (y = null).
# Only Froala's own paste handler takes that snapshot. A plugin that handles
# the paste itself and calls paste.clean (PA's Google Docs "keep formatting?"
# question) never had one: the first such paste saved a step from undefined
# (harmless, a plain save), and the next one saved null, which undo.saveStep
# writes into the stack. Undo then reached the null step and threw "Cannot read
# properties of null (reading 'html')", and nothing older could be undone.
# Take the snapshot at the start of paste.clean when none was taken, as the
# paste handler does (saving any typing still waiting for its step first).
#
# Upstream pattern (variable names change each release):
#   function m(e,t,n){var o=null,r=null,i=(0<=e.toLowerCase().indexOf("<body")…b.undo.saveStep(y),y=null,b.undo.saveStep()
#
# Fixed pattern:
#   function m(e,t,n){y||(b.keys.forceUndo(),y=b.snapshot.get());var o=null,…   (frPasteSnapshot marks it)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: paste.clean takes its own undo snapshot',
        re.compile(
            r'(function [\w$]+\(([\w$]+),[\w$]+,[\w$]+\)\{)'
            r'(var [\w$]+=null,[\w$]+=null,[\w$]+=\(0<=\2\.toLowerCase\(\)\.indexOf\("<body"\).*?)'
            r'([\w$]+)\.undo\.saveStep\(([\w$]+)\),\5=null,\4\.undo\.saveStep\(\)',
            re.S
        ),
        lambda m: (
            f'{m[1]}var frPasteSnapshot={m[5]}||({m[4]}.keys.forceUndo(),{m[4]}.snapshot.get());{m[5]}=frPasteSnapshot;'
            f'{m[3]}{m[4]}.undo.saveStep({m[5]}),{m[5]}=null,{m[4]}.undo.saveStep()'
        ),
        lambda c: 'frPasteSnapshot' in c,
    )


# ── Fix 52: image bundles — an image taken out of its span leaves no box ─────
#
# The image plugin moves a pasted image out of the inline formatting around it
# (a styled <span>, <b>, <i>), so the image isn't formatted text. Word for the
# web puts each image in a span of its own size, display: inline-block, with a
# grey background while it loads (WACImageContainer). The image came out and
# the span stayed, empty but still 161 x 76 px and grey, beside every logo of
# a pasted signature or release, in the editor and in the email. A wrapper the
# image leaves with nothing in it (no element, no text but spaces) goes too.
#
# Upstream pattern (variable names change each release):
#   …else t.parentNode.insertBefore(e,t);t=e.parentNode}else t=(e=t).parentNode}
#
# Fixed pattern:
#   …else{var frWrap=t;t.parentNode.insertBefore(e,t),frWrap.firstElementChild
#     ||frWrap.textContent.replace(/\u200B/g,"").trim()||frWrap.parentNode.removeChild(frWrap)}t=e.parentNode}…

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: an image taken out of its span leaves no empty span',
        re.compile(
            r'else ([\w$]+)\.parentNode\.insertBefore\(([\w$]+),\1\);\1=\2\.parentNode\}'
            r'else \1=\(\2=\1\)\.parentNode\}'
        ),
        lambda m: (
            f'else{{var frWrap={m[1]};{m[1]}.parentNode.insertBefore({m[2]},{m[1]}),frWrap.firstElementChild'
            r'||frWrap.textContent.replace(/\u200B/g,"").trim()||frWrap.parentNode.removeChild(frWrap)}'
            f'{m[1]}={m[2]}.parentNode}}else {m[1]}=({m[2]}={m[1]}).parentNode}}'
        ),
        lambda c: 'frWrap' in c,
    )


# ── Fix 53: image bundles — a copy with text and picture files pastes whole ───
#
# A browser or mail client that copies pictures also puts each picture on the
# clipboard as a file. The image plugin's paste handler took the first file
# and pasted only that, in place of the copy: right for one picture copied on
# its own (Fixes 17 and 39), but a copy with text in it (an Apple Mail or
# Safari signature: name, title, logo) lost the text, and a copy of several
# pictures kept only the first. When the copy holds text or more than one
# picture, paste its HTML, each picture taken from the clipboard's files in
# order when there is one file for each, as when the HTML can't show it
# (webkit-fake-url) or links another site; otherwise leave the HTML to the
# paste as it is (pictures it can't show become PA's placeholders).
#
# Since 5.6.1 Firefox takes the editor's own copy cache whenever the
# clipboard's HTML is empty, also when the clipboard has no HTML at all (a
# screenshot, a file), and flags that HTML as unchecked: it may be from an
# earlier copy. The image plugin then compares the picture file with it. This
# fix leaves such a paste alone, as it did on 5.6.0, which took the cache only
# when the clipboard had text/html.
#
# Upstream pattern (variable names change each release):
#   …var e=!1,i=a.types&&…"text/html");S.browser.mozilla&&(""===t||…)&&(t=S.paste.getCachedClipboardData("html"),e=!i);
#     var i=(new DOMParser).parseFromString(t,"text/html").querySelector("img");
#   (5.6.0: S.browser.mozilla&&e&&(…)&&(t=S.paste.getCachedClipboardData("html"));e=(new DOMParser)…)
#
# Fixed pattern:
#   …(t=S.paste.getCachedClipboardData("html"),e=!i);var frCopy=…,frImages=frCopy.querySelectorAll("img");
#     if(!e&&(1<frImages.length||frImages.length&&frCopy.body.textContent…trim())){…read the files, set the
#     sources, S.selection.restore(),S.paste.clean(frCopy.body.innerHTML)…;return!1}var i=(new DOMParser)…

def paste_whole_copy(m):
    S, t, a = m['S'], m['t'], m['a']
    paste_it = '1<frImages.length||frImages.length&&(frCopy.body?frCopy.body.textContent:"").replace(/\\u200B/g,"").trim()'
    if m.groupdict().get('unchecked'):
        paste_it = f'!{m["unchecked"]}&&({paste_it})'
    return (
        f'{m["head"]}var frCopy=(new DOMParser).parseFromString({t},"text/html"),frImages=frCopy.querySelectorAll("img");'
        f'if({paste_it}){{'
        f'for(var frFiles=[],frI=0;frI<{a}.items.length;frI++){{var frF="file"==={a}.items[frI].kind&&{a}.items[frI].getAsFile();'
        'frF&&/^image\\//.test(frF.type)&&frFiles.push(frF)}'
        'if(frFiles.length!==frImages.length)return!0;'
        f'{S}.selection.save();'
        'Promise.all(frFiles.map(function(frFile){return new Promise(function(frDone){var frReader=new FileReader;'
        'frReader.onload=function(){frDone(frReader.result)},frReader.onerror=function(){frDone(null)},frReader.readAsDataURL(frFile)})}))'
        '.then(function(frData){for(var frN=0;frN<frImages.length;frN++)frData[frN]&&frImages[frN].setAttribute("src",frData[frN]);'
        f'{S}.selection.restore(),{S}.paste.clean(frCopy.body.innerHTML)}});return!1}}'
        f'{m["tail"]}'
    )

for image_bundle in (
    "js/plugins/image.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        image_bundle,
        f'{image_bundle}: a copy with text and picture files pastes whole',
        re.compile(
            r'(?P<head>var (?P<a>[\w$]+)=[\w$]+\|\|[\w$]+&&[\w$]+\.clipboardData;if\((?P=a)&&(?P=a)\.items\)\{.{0,600}?'
            r'(?P<S>[\w$]+)\.browser\.mozilla&&\(""===(?P<t>[\w$]+)\|\|/<!--StartFragment-->\(\[ \]\)<!--EndFragment-->/\.test\((?P=t)\)\)'
            r'&&\((?P=t)=(?P=S)\.paste\.getCachedClipboardData\("html"\),(?P<unchecked>[\w$]+)=![\w$]+\);)'
            r'(?P<tail>var [\w$]+=\(new DOMParser\)\.parseFromString\((?P=t),"text/html"\)\.querySelector\("img"\);)',
            re.S
        ),
        paste_whole_copy,
        lambda c: 'frCopy' in c,
        count=0,
    )


# The files manager plugin has the same handler, the <img> looked up first.

def paste_whole_copy_files_manager(m):
    return paste_whole_copy(m).replace('frCopy', 'frFmCopy')

for files_bundle in (
    "js/plugins/files_manager.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        files_bundle,
        f'{files_bundle}: a copy with text and picture files pastes whole (files manager)',
        re.compile(
            r'(?P<head>var (?P<a>[\w$]+)=[\w$]+\|\|[\w$]+&&[\w$]+\.clipboardData;if\((?P=a)&&(?P=a)\.items\)\{'
            r'var (?P<t>[\w$]+)=\((?P=a)\|\|window\.clipboardData\)\.getData\("text/html"\)\|\|"",'
            r'[\w$]+=\(new DOMParser\)\.parseFromString\((?P=t),"text/html"\)\.querySelector\("img"\),'
            r"[\w$]+=/OneNote[^;]{0,200}?;if\((?P=t)\.match\('content=\"Microsoft OneNote'\)\|\|[\w$]+\)return!0;)"
            r'(?P<tail>if\([\w$]+&&!(?P<S>[\w$]+)\.opts\.imageUploadURL\))'
        ),
        paste_whole_copy_files_manager,
        lambda c: 'frFmCopy' in c,
    )


# ── Fix 54: core bundles — an event on a text node reaches delegated handlers ─
#
# Froala's event helper runs a delegated handler for each element between the
# event's target and the element listening, testing each one with
# Element.prototype.matches. A browser can aim an event at a text node (Chrome
# does for a drag of selected text, and extensions dispatch mouse events on
# text), and matches on a text node throws "TypeError: Illegal invocation":
# the editor's handlers for that event stopped, and LogRocket recorded it in
# four composer sessions in a week. Start from the text node's element, as
# jQuery does, and test elements only.
#
# Upstream pattern (variable names change each release):
#   return function(e){var t=e.target;if(o)for(o=T(o);t&&t!==this;)Element.prototype.matches.call(t,T(o))&&…
#
# Fixed pattern:
#   return function(e){var t=e.target;t&&3===t.nodeType&&(t=t.parentNode);if(o)for(o=T(o);t&&t!==this;)
#     1===t.nodeType&&Element.prototype.matches.call(t,T(o))&&…

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f'{core_bundle}: an event on a text node reaches delegated handlers',
        re.compile(
            r'return function\(([\w$]+)\)\{var ([\w$]+)=\1\.target;if\(([\w$]+)\)for\(\3=([\w$]+)\(\3\);\2&&\2!==this;\)'
            r'Element\.prototype\.matches\.call\(\2,'
        ),
        lambda m: (
            f'return function({m[1]}){{var {m[2]}={m[1]}.target;{m[2]}&&3==={m[2]}.nodeType&&({m[2]}={m[2]}.parentNode);'
            f'if({m[3]})for({m[3]}={m[4]}({m[3]});{m[2]}&&{m[2]}!==this;)1==={m[2]}.nodeType&&Element.prototype.matches.call({m[2]},'
        ),
        lambda c: re.search(r'&&3===[\w$]+\.nodeType&&\([\w$]+=[\w$]+\.parentNode\);if\(', c) is not None,
    )
    # $(target).closest(…) (the table plugin's mousedown and mouseup) asks a text node too: start from its element.
    apply_fix(
        core_bundle,
        f'{core_bundle}: closest() of a text node starts from its element',
        re.compile(r'closest:function\(([\w$]+)\)\{for\(var ([\w$]+)=0;\2<this\.length;\2\+\+\)\{var ([\w$]+)=Element\.prototype\.closest\.call\(this\[\2\],\1\);'),
        lambda m: (
            f'closest:function({m[1]}){{for(var {m[2]}=0;{m[2]}<this.length;{m[2]}++){{var frNode=this[{m[2]}];'
            f'frNode&&1!==frNode.nodeType&&(frNode=frNode.parentElement);var {m[3]}=frNode&&Element.prototype.closest.call(frNode,{m[1]});'
        ),
        lambda c: 'var frNode=this[' in c,
    )


# ── Fix 55: core bundles — Backspace's keyup tidies only a caret in the editor ─
#
# On keyup the keys module tidies the invisible spaces around the caret: when
# the caret's element holds a zero-width space besides other content, it saves
# the selection, and for Backspace at the top of an ENTER_BR editor reads the
# end marker's next sibling before it tidies and restores. With no selection in
# the document (or one outside this editor), selection.element() falls back to
# the editor itself and save() places no marker, so the keyup threw "Cannot
# read properties of undefined (reading 'nextSibling')". PA's signature caret
# (<span data-pa-signature-caret>, a zero-width space) is always at the top of
# a composer, so every such Backspace keyup threw (LogRocket, a composer session
# on 2026-11-06: ICAN's pitch, a press release in a table). There is no caret to
# tidy around then: the tidy runs only for a selection in this editor. save()
# can still fail for a caret in it (a marker it cannot place: it then removes
# them all), and an end marker missing is the same: nothing to tidy.
#
# Upstream pattern (variable names change each release):
#   ||(g.selection.save(),n=g.$el.find(".fr-marker")[1],e=(e||"").which,g.opts.enter===Z.ENTER_BR&&t===g.$el.get(0)&&8===e&&null==n.nextSibling||T(t),g.selection.restore())
#
# Fixed pattern:
#   ||!g.selection.inEditor()||(g.selection.save(),n=…[1],…&&8===e&&(!n||null==n.nextSibling)||T(t),g.selection.restore())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: Backspace's keyup tidies only a caret in the editor",
        re.compile(
            r'\|\|\((([\w$]+)\.selection\.save\(\),(([\w$]+)=\2\.\$el\.find\("\.fr-marker"\)\[1\],[^;]{0,120}?8===[\w$]+&&))null==\4\.nextSibling\|\|'
        ),
        lambda m: f'||!{m[2]}.selection.inEditor()||({m[1]}(!{m[4]}||null=={m[4]}.nextSibling)||',
        lambda c: re.search(
            r'\|\|![\w$]+\.selection\.inEditor\(\)\|\|\([\w$]+\.selection\.save\(\),[\w$]+=[\w$]+\.\$el\.find\("\.fr-marker"\)\[1\],[^;]{0,120}?8===[\w$]+&&\(![\w$]+\|\|null==',
            c,
        )
        is not None,
    )


# ── Fix 56: core bundles — a space before more of the line stays a space ─────
#
# spaces.normalize turns a text node's trailing space into &nbsp; when the node
# has no next sibling, taking it for the end of the line. The last text of an
# inline element has none: in <span>Hello </span><b>World</b> the space is
# followed by World on the same line, yet it became &nbsp;. Every paste from
# Google Docs, Word or another page wraps its runs in such spans, so the words
# at each formatting boundary were glued by &nbsp; (they no longer wrap in the
# email sent), and a merge tag copied in the editor came back after "Hello&nbsp;"
# whenever the paste used the browser's HTML instead of Froala's own copy.
# What follows the text is the next sibling of its first inline ancestor that
# has one, short of the block: the rule looks at that. The leading space is the
# same the other way: <span>Bold</span><span> normal</span> kept "Bold&nbsp;normal"
# because the rule that gives a leading &nbsp; its space back looked only at the
# text's own previous sibling.
#
# Upstream pattern (variable names change each release):
#   function o(e,t){var n=e.previousSibling,o=e.nextSibling,…;if(!p.html.isPreformatted(i)){
#   … !(!o||p.node.isBlock(o)||o&&o.nodeType===Node.ELEMENT_NODE&&p.win.getComputedStyle(o)&&"block"===p.win.getComputedStyle(o).display) …
#
# Fixed pattern:
#   …if(!p.html.isPreformatted(i)){var frNext=o||…(e),frPrev=n||…(e);
#   … !(!frNext||p.node.isBlock(frNext)||…getComputedStyle(frNext)…) …
#   … !frPrev||p.node.isVoid(frPrev)||p.node.isBlock(frPrev)||1!==(d=d.replace(/^\u00A0([^ $])/," $1")).length …

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: the next content of a text node's inline ancestors",
        re.compile(
            r'(function [\w$]+\(([\w$]+),[\w$]+\)\{var (?P<prev>[\w$]+)=\2\.previousSibling,([\w$]+)=\2\.nextSibling,[\w$]+=\2\.textContent,([\w$]+)=\2\.parentNode,[\w$]+=\[[^\]]*\];if\(!([\w$]+)\.html\.isPreformatted\(\5\)\)\{)'
        ),
        lambda m: (
            f'{m[1]}var frNext={m[4]}||function(x){{for(;!x.nextSibling&&x.parentNode&&x.parentNode!=={m[6]}.el'
            f'&&!{m[6]}.node.isBlock(x.parentNode);)x=x.parentNode;return x!=={m[2]}?x.nextSibling:null}}({m[2]}),'
            f'frPrev={m[3]}||function(x){{for(;!x.previousSibling&&x.parentNode&&x.parentNode!=={m[6]}.el'
            f'&&!{m[6]}.node.isBlock(x.parentNode);)x=x.parentNode;return x!=={m[2]}?x.previousSibling:null}}({m[2]});'
        ),
        lambda c: 'var frNext=' in c,
    )
    apply_fix(
        core_bundle,
        f"{core_bundle}: a space before more of the line stays a space",
        re.compile(
            r'!\(!([\w$]+)\|\|([\w$]+)\.node\.isBlock\(\1\)\|\|\1&&\1\.nodeType===Node\.ELEMENT_NODE&&\2\.win\.getComputedStyle\(\1\)&&"block"===\2\.win\.getComputedStyle\(\1\)\.display\)'
        ),
        lambda m: (
            f'!(!frNext||{m[2]}.node.isBlock(frNext)||frNext.nodeType===Node.ELEMENT_NODE&&'
            f'{m[2]}.win.getComputedStyle(frNext)&&"block"==={m[2]}.win.getComputedStyle(frNext).display)'
        ),
        lambda c: '!(!frNext||' in c,
    )

    apply_fix(
        core_bundle,
        f"{core_bundle}: a leading space after more of the line gets its space back",
        re.compile(
            r'!([\w$]+)\|\|([\w$]+)\.node\.isVoid\(\1\)\|\|\2\.node\.isBlock\(\1\)\|\|1!==\(([\w$]+)=\3\.replace\(/\^\\u00A0\(\[\^ \$\]\)/," \$1"\)\)\.length'
        ),
        lambda m: (
            f'!frPrev||{m[2]}.node.isVoid(frPrev)||{m[2]}.node.isBlock(frPrev)||1!==({m[3]}={m[3]}'
            f'.replace(/^\\u00A0([^ $])/," $1")).length'
        ),
        lambda c: '!frPrev||' in c,
    )


# ── Fix 57: core bundles — Backspace keeps a space left at an inline's end ───
#
# cursor.backspace deletes the character before the caret in the last text of
# what precedes the caret: the text itself, or the last text inside a link,
# <strong> or pasted <span> right before it. In ENTER_BR, when what is left
# ends with a space (or the text is emptied), it puts a zero-width space (and
# the selection markers) before the caret's marker so the space is not lost,
# then reads the text's next sibling, taking it for what it just put there.
# That holds only when the text is the marker's own previous sibling. After a
# link or formatted text the text is inside that element and has no next
# sibling: Backspace threw "Cannot read properties of null (reading
# 'textContent')", left Froala's caret marker in the line and the space was
# lost, gluing the words (LogRocket, a pitch edited on 2026-11-22). The
# zero-width space and markers go right after the text, where the normal path
# puts the caret too: for a text that is the marker's previous sibling that is
# the same place as before.
#
# Upstream pattern (variable names change each release):
#   (f.node.isBlock(p(e).parentsUntil(f.el).last().get(0))&&!f.opts.keepFormatOnDelete&&e.insertAdjacentHTML("beforebegin",U.MARKERS),e.insertAdjacentHTML("beforebegin",U.INVISIBLE_SPACE),n=n.nextSibling)
#
# Fixed pattern:
#   (p(n).after((f.node.isBlock(p(e).parentsUntil(f.el).last().get(0))&&!f.opts.keepFormatOnDelete?U.MARKERS:"")+U.INVISIBLE_SPACE),n=n.nextSibling)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: Backspace keeps a space left at an inline's end",
        re.compile(
            r'\(([\w$]+)\.node\.isBlock\(([\w$]+)\(([\w$]+)\)\.parentsUntil\(\1\.el\)\.last\(\)\.get\(0\)\)&&!\1\.opts\.keepFormatOnDelete&&'
            r'\3\.insertAdjacentHTML\("beforebegin",([\w$]+)\.MARKERS\),\3\.insertAdjacentHTML\("beforebegin",\4\.INVISIBLE_SPACE\),'
            r'([\w$]+)=\5\.nextSibling\)'
        ),
        lambda m: (
            f'({m[2]}({m[5]}).after(({m[1]}.node.isBlock({m[2]}({m[3]}).parentsUntil({m[1]}.el).last().get(0))'
            f'&&!{m[1]}.opts.keepFormatOnDelete?{m[4]}.MARKERS:"")+{m[4]}.INVISIBLE_SPACE),{m[5]}={m[5]}.nextSibling)'
        ),
        lambda c: re.search(
            r'\.opts\.keepFormatOnDelete\?[\w$]+\.MARKERS:""\)\+[\w$]+\.INVISIBLE_SPACE\),([\w$]+)=\1\.nextSibling\)',
            c,
        )
        is not None,
    )


# ── Fix 58: word_paste bundles — a Word for the web list item is copied whole ─
#
# A list copied from Word for the web is a div.ListContainerWrapper holding a
# <ul>/<ol> whose <li>s each hold one <p class="Paragraph">. The clean-up
# rebuilds each <li> from a copy of what is inside it, made by handing the
# <li>'s innerHTML to Froala's $(). $() reads a string as HTML only when its
# first character is "<"; anything else is a CSS selector for
# document.querySelectorAll. When the <li> starts with white space before its
# <p> (as Word for the web's clipboard has it), the paragraph's markup went to
# querySelectorAll: the paste threw "SyntaxError: Failed to execute
# 'querySelectorAll' on 'Document': ' <p class="Paragraph …' is not a valid
# selector" and nothing was pasted (LogRocket, a pitch on 2026-11-25). Copy the
# <li>'s content as nodes instead: its one element child when the rest is only
# formatting white space (what $() gave for an item starting with "<"), else
# the whole <li>, so text or more elements in it are kept.
#
# Upstream pattern (variable names change each release):
#   {var a=I(i.get(l).innerHTML),s=(a.find("span")
#
# Fixed pattern:
#   {var a=I(function(frLi){var frOnly=frLi.firstElementChild;return frOnly&&frOnly===frLi.lastElementChild&&
#     !Array.prototype.some.call(frLi.childNodes,function(frNode){return 3===frNode.nodeType&&/[^ \t\n\r\f]/.test(frNode.data)})
#     ?frOnly.cloneNode(!0):frLi.cloneNode(!0)}(i.get(l))),s=(a.find("span")

for word_paste_bundle in (
    "js/plugins/word_paste.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        word_paste_bundle,
        f"{word_paste_bundle}: a Word for the web list item is copied whole",
        re.compile(
            r'(\{var ([\w$]+)=)([\w$]+)\(([\w$]+)\.get\(([\w$]+)\)\.innerHTML\)(,[\w$]+=\(\2\.find\("span"\))'
        ),
        lambda m: (
            f'{m[1]}{m[3]}(function(frLi){{var frOnly=frLi.firstElementChild;'
            f'return frOnly&&frOnly===frLi.lastElementChild&&'
            f'!Array.prototype.some.call(frLi.childNodes,function(frNode){{return 3===frNode.nodeType&&/[^ \\t\\n\\r\\f]/.test(frNode.data)}})'
            f'?frOnly.cloneNode(!0):frLi.cloneNode(!0)}}({m[4]}.get({m[5]}))){m[6]}'
        ),
        lambda c: "?frOnly.cloneNode(!0):frLi.cloneNode(!0)}(" in c,
    )


# ── Fix 59: core bundles — a selection into a fr-deletable removes it whole ──
#
# selection.remove turns the selection into markers and then removes nothing
# when a marker is inside a contenteditable="false" element, so that text
# inside non-editable content is never edited piece by piece. It doesn't ask
# whether that element is fr-deletable, Froala's own mark for non-editable
# content that is removed as a whole (cursor.backspace and cursor.del already
# remove one next to the caret). So a selection that started or ended inside
# a merge tag or a signature (a double-click on a word, a triple-click on a
# line, a drag) was left as it was by Backspace and Delete, and typing over it
# replaced only the editable part: a signature could not be deleted by
# selecting it (a pitch on 2026-11-27; the user cleared the whole message and
# pasted it again). Each marker inside such an element now moves to its edge,
# the start marker before it and the end marker after it, so the element is
# removed with the rest of the selection. Only the outermost non-editable
# element counts: one inside a non-editable element that isn't fr-deletable
# stays locked, as before.
#
# Upstream pattern (variable names change each release):
#   if(function(){for(var e=b.$el.find(".fr-marker"),t=0;t<e.length;t++)if(E(e[t]).parentsUntil('.fr-element, [contenteditable="true"]','[contenteditable="false"]').length)return;return 1}())
#
# Fixed pattern:
#   for(var frDm=b.$el.find(".fr-marker"),frDi=0;frDi<frDm.length;frDi++){var frDw=E(frDm[frDi]).parentsUntil(
#     '.fr-element, [contenteditable="true"]','[contenteditable="false"]').last().get(0);frDw&&b.node.isDeletable(frDw)&&
#     ("true"===frDm[frDi].getAttribute("data-type")?E(frDw).before(frDm[frDi]):E(frDw).after(frDm[frDi]))}
#   if(function(){…}())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a selection into a fr-deletable element removes it whole",
        re.compile(
            r'(if\(function\(\)\{for\(var ([\w$]+)=([\w$]+)\.\$el\.find\("\.fr-marker"\),([\w$]+)=0;\4<\2\.length;\4\+\+\)'
            r'if\(([\w$]+)\(\2\[\4\]\)\.parentsUntil\(\'\.fr-element, \[contenteditable="true"\]\',\'\[contenteditable="false"\]\'\)'
            r'\.length\)return;return 1\}\(\)\))'
        ),
        lambda m: (
            f'for(var frDm={m[3]}.$el.find(".fr-marker"),frDi=0;frDi<frDm.length;frDi++){{'
            f'var frDw={m[5]}(frDm[frDi]).parentsUntil(\'.fr-element, [contenteditable="true"]\',\'[contenteditable="false"]\')'
            f'.last().get(0);frDw&&{m[3]}.node.isDeletable(frDw)&&("true"===frDm[frDi].getAttribute("data-type")'
            f'?{m[5]}(frDw).before(frDm[frDi]):{m[5]}(frDw).after(frDm[frDi]))}}{m[1]}'
        ),
        lambda c: "var frDm=" in c,
    )

# A drag from the editor into it drops the HTML the browser put on the drag
# (only what was selected) and then removes the selection from where it was,
# with selection.remove. With the element now removed whole, a drag of part of
# a merge tag or a signature would drop that part and lose the rest. When the
# dragged selection starts or ends inside such an element, it is widened the
# same way first, and what is dropped is the widened selection's HTML: the
# element moves whole.
#
# Upstream pattern (variable names change each release):
#   else if(""!==b){v.keys.forceUndo(),…,v.selection.restore(),v.selection.isCollapsed()||(S=!0,T=v.html.getSelected()),v.selection.remove(),
#
# Fixed pattern:
#   …,v.selection.restore(),v.selection.isCollapsed()||(function(){v.selection.save();for(…markers…)…;
#     v.selection.restore();frDx&&(b=v.html.getSelected())}(),S=!0,T=v.html.getSelected()),v.selection.remove(),

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a drag from inside a fr-deletable element moves it whole",
        re.compile(
            r'(else if\(""!==([\w$]+)\)\{([\w$]+)\.keys\.forceUndo\(\),[^{}]*?\3\.selection\.restore\(\),\3\.selection\.isCollapsed\(\)\|\|\()'
            r'([\w$]+=!0,[\w$]+=\3\.html\.getSelected\(\)\),\3\.selection\.remove\(\),)'
        ),
        lambda m: (
            f'{m[1]}function(){{{m[3]}.selection.save();'
            f'for(var frDm={m[3]}.$el.find(".fr-marker"),frDi=0,frDx=!1;frDi<frDm.length;frDi++){{'
            f'var frDw={m[3]}.$(frDm[frDi]).parentsUntil(\'.fr-element, [contenteditable="true"]\',\'[contenteditable="false"]\')'
            f'.last().get(0);frDw&&{m[3]}.node.isDeletable(frDw)&&(frDx=!0,"true"===frDm[frDi].getAttribute("data-type")'
            f'?{m[3]}.$(frDw).before(frDm[frDi]):{m[3]}.$(frDw).after(frDm[frDi]))}}'
            f'{m[3]}.selection.restore();frDx&&({m[2]}={m[3]}.html.getSelected())}}(),{m[4]}'
        ),
        lambda c: "frDx&&(" in c,
    )


# ── Fix 60: core bundles — a layout table's cells keep their width attribute ──
#
# The cleaner turns every cell's width attribute into an inline width, so that
# Froala's table resizer has a style to change. In an email that undoes what a
# layout table (role="presentation") says on purpose: classic Outlook sizes a
# cell by its width attribute, which stays put at Windows' 125% and 150%
# display scaling, while an inline px width grows with it (images, sized by
# their attributes, don't). A press release pasted into a pitch centres its
# 600px card in such a cell, because Outlook ignores max-width: as an inline
# width the card grows past its header image on a scaled display. Cells of a
# role="presentation" table keep the attribute; tables people build in the
# editor carry no role and still get inline widths, as before.
#
# Upstream pattern (variable names change each release):
#   for(var u=w.$el.find("td[width]"),h=0;h<u.length;h++){var g=k(u[h]),m=g.attr("width");m&&(g.css("width",m),g.removeAttr("width"))}
#
# Fixed pattern:
#   …m=g.attr("width");m&&!u[h].closest('table[role="presentation"]')&&(g.css("width",m),g.removeAttr("width"))}

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a layout table's cells keep their width attribute",
        re.compile(
            r'(for\(var ([\w$]+)=[\w$]+\.\$el\.find\("td\[width\]"\),([\w$]+)=0;\3<\2\.length;\3\+\+\)\{var ([\w$]+)=[\w$]+\(\2\[\3\]\),'
            r'([\w$]+)=\4\.attr\("width"\);\5&&)(\(\4\.css\("width",\5\),\4\.removeAttr\("width"\)\)\})'
        ),
        lambda m: f'{m[1]}!{m[2]}[{m[3]}].closest(\'table[role="presentation"]\')&&{m[6]}',
        lambda c: 'closest(\'table[role="presentation"]\')&&(' in c,
    )


# ── Fix 61: core bundles — Office's clipboard is read as its document ──────
#
# Before its clean-up, the paste takes Word for the web's paragraph end marks
# (span.EOP) out of the clipboard. Word for the web copies its document as it
# draws it, not as the document is, and the end marks were the only sign of
# its blank lines, so those went with them. The same copy has:
# - each list item as a one-item list in a div.ListContainerWrapper, its level
#   only in data-aria-level: the Word clean-up joined items of one level, but a
#   deeper one stood apart as a list of its own, not indented;
# - a heading as <p role="heading" aria-level="1">, its size on its runs: it
#   pasted as a paragraph, the toolbar saying "Normal";
# - each Shift+Enter line break as a span holding a space for Word's caret
#   beside the <br>: an &nbsp; before every break;
# - a table at width: 0px (its real width is on its cells), so it shrank to its
#   text, and its cells' classes (FirstRow, SCXW…), kept as fr-original-class;
# - layout divs (OutlineElement, TableContainer, TableCellContent) set in Word's
#   interface font, Segoe UI 12px, which reached the email around a table;
# - a phrase copied out of a paragraph as runs carrying the colour Chrome copied
#   them in (the page's black) where Word's is automatic (data-contrast="auto").
# Desktop Word (and Outlook) write a link's colour only in their stylesheet's
# a:link rule, which no element takes, so a pasted link lost Word's colour.
# Word's line spacing ("Multiple 1.15") is written as line-height:115%, but
# Word means 1.15 times the font's own single line (its hhea ascent, descent
# and gap: 1.2207 em for Aptos and Calibri), where CSS reads 1.15 times the
# text's size: pasted text sat about 17% tighter than in Word (Word's own PDF:
# 12pt Aptos lines 17pt apart; CSS gave 13.8pt). Word for the web writes each
# run's line height in px, which the paste dropped.
# Read the copy as its document instead: Word for the web's blank lines, real
# headings at their runs' size, one list with each deeper level inside the item
# before it (numbering start and markers kept), line breaks, a table as wide as
# its cells, no layout divs or table classes, automatic colour left to the
# editor, each paragraph's line pitch as a multiple of its text; desktop Word's
# links in its Hyperlink colour and its line spacing as Word sets it (the
# multiple times the font's single line, from Office's and the Mac's common
# fonts' metrics, else the font as the browser measures it; Exactly and At
# least stay). Any other copy with end marks loses them, as before.
#
# Upstream pattern (variable names change each release):
#   t=(/<span[^>]+class=["']?EOP\b/i.test(b)&&(b=b.replace(/<span\b[^>]*class=…EOP…<\/span>/gi,"")),null)
#
# Fixed pattern:
#   t=(b=function frOfficeClipboard(frHtml){…}(b),null)

FR_OFFICE_CLIPBOARD = r"""
function frOfficeClipboard(frHtml){
function frWordLineSpacing(frWordHtml){
var frSingle={"aptos":1.2207,"aptos narrow":1.2207,"aptos light":1.2207,"aptos semibold":1.2207,"aptos display":1.2158,"calibri":1.2207,"calibri light":1.2207,"cambria":1.1724,"candara":1.2207,"corbel":1.2075,"century gothic":1.2261,"book antiqua":1.2056,"garamond":1.125,"arial":1.1499,"times new roman":1.1499,"georgia":1.1362,"verdana":1.2153,"tahoma":1.207,"trebuchet ms":1.1611,"courier new":1.1328,"consolas":1.1709,"segoe ui":1.3301};
var frFamily=function(frDecls){var frMatch=/(?:^|;)\s*font-family\s*:\s*([^;]+)/i.exec(frDecls||"");return frMatch?frMatch[1].split(",")[0].replace(/&quot;|["']/g,"").trim().toLowerCase():null};
var frSingleOf=function(frName){
if(!frName)return null;
if(frSingle[frName])return frSingle[frName];
var frProbe=document.createElement("div");
frProbe.style.cssText="position:absolute;visibility:hidden;left:-9999px;font-size:100px;line-height:normal;white-space:nowrap";
frProbe.style.fontFamily='"'+frName+'"';
frProbe.textContent="Hg";
document.body.appendChild(frProbe);
var frHeight=frProbe.getBoundingClientRect().height;
frProbe.parentNode.removeChild(frProbe);
return frHeight>0?(frSingle[frName]=frHeight/100):null;
};
var frStyleText=(/<style[^>]*>([\s\S]*?)<\/style>/i.exec(frWordHtml)||[])[1]||"";
var frRules=[];
frStyleText.replace(/([^{}]+)\{([^}]*)\}/g,function(frAll,frSelectors,frDecls){frRules.push({selectors:frSelectors.replace(/\/\*[\s\S]*?\*\/|<!--|-->/g,"").split(",").map(function(frSel){return frSel.trim().toLowerCase()}),family:frFamily(frDecls)});return frAll});
var frFamilyOf=function(frSelector){for(var frIndex=0;frIndex<frRules.length;frIndex++)if(frRules[frIndex].family&&frRules[frIndex].selectors.indexOf(frSelector)>=0)return frRules[frIndex].family;return null};
var frNormal=frFamilyOf("p.msonormal");
var frSpaced=function(frDecls,frName){
if(/mso-line-height-rule\s*:\s*(exactly|at-least)/i.test(frDecls))return frDecls;
return frDecls.replace(/(^|;)(\s*)line-height\s*:\s*(\d+(?:\.\d+)?%|normal)/i,function(frAll,frLead,frSpace,frValue){
var frOne=frSingleOf(frName||frNormal);
if(!frOne)return frAll;
var frMultiple="normal"===frValue.toLowerCase()?1:parseFloat(frValue)/100;
return frLead+frSpace+"line-height:"+Math.round(100*frMultiple*frOne)/100;
});
};
frWordHtml=frWordHtml.replace(/(<style[^>]*>)([\s\S]*?)(<\/style>)/i,function(frAll,frOpen,frText,frClose){
return frOpen+frText.replace(/([^{}]+)\{([^}]*)\}/g,function(frRuleText,frSelectors,frDecls){return frSelectors+"{"+frSpaced(frDecls,frFamily(frDecls)||frFamilyOf(frSelectors.replace(/\/\*[\s\S]*?\*\/|<!--|-->/g,"").split(",")[0].trim().toLowerCase()))+"}"})+frClose;
});
return frWordHtml.replace(/<([a-z][a-z0-9]*)(\s[^>]*?)style=(?:'([^']*)'|"([^"]*)")/gi,function(frAll,frTag,frBetween,frSingleQuoted,frDoubleQuoted){
var frDecls=void 0!==frSingleQuoted?frSingleQuoted:frDoubleQuoted;
if(!/line-height/i.test(frDecls))return frAll;
var frClass=(/class=["']?([\w-]+)/i.exec(frAll)||[])[1];
var frName=frFamily(frDecls)||(frClass?frFamilyOf(frTag.toLowerCase()+"."+frClass.toLowerCase()):null)||frFamilyOf(frTag.toLowerCase());
var frQuote=void 0!==frSingleQuoted?"'":'"';
return "<"+frTag+frBetween+"style="+frQuote+frSpaced(frDecls,frName)+frQuote;
});
}
var frWeb=/class="?[^">]*\b(?:OutlineElement|TextRun)\b[^">]*\bSCXW\d+/i.test(frHtml);
if(!frWeb){
if(/urn:schemas-microsoft-com:office:word/i.test(frHtml))frHtml=frWordLineSpacing(frHtml);
var frRule=/urn:schemas-microsoft-com:office:word/i.test(frHtml)&&/a:link[^{]*\{([^}]*)\}/i.exec(frHtml);
var frColor=frRule&&/(?:^|;)\s*color\s*:\s*([^;]+?)\s*(?:;|$)/i.exec(frRule[1]);
if(frColor){frHtml=frHtml.replace(/<a(\s[^>]*)>/gi,function(frTag,frAttrs){
if(!/\shref\s*=/i.test(frAttrs))return frTag;
var frStyle=/\sstyle\s*=\s*(["'])([\s\S]*?)\1/i.exec(frAttrs);
if(!frStyle)return "<a"+frAttrs+' style="color:'+frColor[1]+'">';
return /(?:^|;)\s*color\s*:/i.test(frStyle[2])?frTag:frTag.replace(frStyle[0]," style="+frStyle[1]+"color:"+frColor[1]+";"+frStyle[2]+frStyle[1]);
});}
return /<span[^>]+class=["']?EOP\b/i.test(frHtml)?frHtml.replace(/<span\b[^>]*class=["'][^"']*\bEOP\b[^"']*["'][^>]*>[\s\S]*?<\/span>/gi,""):frHtml;
}
var frDoc=(new DOMParser).parseFromString(frHtml,"text/html"),frBody=frDoc.body;
var frPx=function(frValue){var frMatch=/^([\d.]+)(px|pt)$/.exec(frValue||"");return frMatch?parseFloat(frMatch[1])*("pt"===frMatch[2]?4/3:1):0};
var frAll=function(frSel,frRoot){return Array.prototype.slice.call((frRoot||frBody).querySelectorAll(frSel))};
var frRemove=function(frEl){frEl.parentNode.removeChild(frEl)};
var frUnwrap=function(frEl){while(frEl.firstChild)frEl.parentNode.insertBefore(frEl.firstChild,frEl);frRemove(frEl)};
frAll(".WACAltTextDescribedBy").forEach(frRemove);
frAll("span.EOP").forEach(frRemove);
frAll("span.LineBreakBlob").forEach(function(frEl){frEl.parentNode.replaceChild(frDoc.createElement("br"),frEl)});
frAll('[data-contrast="auto"]').forEach(function(frEl){frEl.style.removeProperty("color")});
frAll("p.Paragraph").forEach(function(frP){
if(!frP.textContent.trim()&&!frP.querySelector("img, br"))frP.appendChild(frDoc.createElement("br"));
var frSizes=[];
frAll("span.TextRun",frP).forEach(function(frRun){var frSize=frRun.style.fontSize;if(frSize&&frSizes.indexOf(frSize)<0)frSizes.push(frSize)});
if(1===frSizes.length&&!frP.style.fontSize)frP.style.fontSize=frSizes[0];
var frPitch=null,frLargest=0;
frAll("span.TextRun",frP).forEach(function(frRun){var frSize=frPx(frRun.style.fontSize),frLine=frPx(frRun.style.lineHeight);if(frSize&&frLine&&frSize>=frLargest){frLargest=frSize;frPitch=frLine/frSize}frRun.style.removeProperty("line-height")});
if(frPitch&&!frP.style.lineHeight)frP.style.lineHeight=String(Math.round(100*frPitch)/100);
});
frAll('p[role="heading"]').forEach(function(frP){
var frLevel=frP.getAttribute("aria-level");
if(!/^[1-6]$/.test(frLevel))return;
var frHeading=frDoc.createElement("h"+frLevel),frStyle=frP.getAttribute("style");
if(frStyle)frHeading.setAttribute("style",frStyle);
while(frP.firstChild)frHeading.appendChild(frP.firstChild);
frP.parentNode.replaceChild(frHeading,frP);
});
var frIsWrapper=function(frNode){return!!frNode&&1===frNode.nodeType&&frNode.classList.contains("ListContainerWrapper")};
var frSkipSpace=function(frNode,frWay){while(frNode&&3===frNode.nodeType&&!frNode.data.trim())frNode=frNode[frWay];return frNode};
frAll(".ListContainerWrapper").forEach(function(frFirst){
if(!frFirst.parentNode||frIsWrapper(frSkipSpace(frFirst.previousSibling,"previousSibling")))return;
var frRun=[frFirst],frNext=frSkipSpace(frFirst.nextSibling,"nextSibling");
while(frIsWrapper(frNext)){frRun.push(frNext);frNext=frSkipSpace(frNext.nextSibling,"nextSibling")}
var frTop=frDoc.createDocumentFragment(),frOpen=[];
frRun.forEach(function(frWrapper){frAll(":scope > ul, :scope > ol",frWrapper).forEach(function(frList){
Array.prototype.slice.call(frList.children).forEach(function(frItem){
if("LI"!==frItem.tagName)return;
var frLevel=parseInt(frItem.getAttribute("data-aria-level"),10)||1;
while(frOpen.length&&frOpen[frOpen.length-1].level>frLevel)frOpen.pop();
var frCurrent=frOpen[frOpen.length-1];
if(frCurrent&&frCurrent.level===frLevel&&frCurrent.list.tagName!==frList.tagName){frOpen.pop();frCurrent=frOpen[frOpen.length-1]}
if(!frCurrent||frCurrent.level<frLevel){
var frNew=frDoc.createElement(frList.tagName.toLowerCase()),frStart=frList.getAttribute("start");
if(frList.style.listStyleType)frNew.style.listStyleType=frList.style.listStyleType;
if("OL"===frList.tagName&&frStart&&"1"!==frStart)frNew.setAttribute("start",frStart);
(frCurrent&&frCurrent.list.lastElementChild||frTop).appendChild(frNew);
frCurrent={level:frLevel,list:frNew};
frOpen.push(frCurrent);
}
var frLi=frDoc.createElement("li"),frPara=frItem.querySelector(":scope > p")||frItem;
if(frPara.style.textAlign&&!/^(left|start)$/.test(frPara.style.textAlign))frLi.style.textAlign=frPara.style.textAlign;
if(frPara.style.fontSize)frLi.style.fontSize=frPara.style.fontSize;
while(frPara.firstChild)frLi.appendChild(frPara.firstChild);
frCurrent.list.appendChild(frLi);
});
});});
frFirst.parentNode.insertBefore(frTop,frFirst);
frRun.forEach(frRemove);
});
frAll("table").forEach(function(frTable){
if(frTable.hasAttribute("width")||parseFloat(frTable.style.width)>0)return;
var frRow=frTable.querySelector("tr"),frWidth=0;
if(frRow)Array.prototype.forEach.call(frRow.children,function(frCell){if(/px$/.test(frCell.style.width))frWidth+=parseFloat(frCell.style.width)});
if(frWidth>0){frTable.style.removeProperty("width");frTable.setAttribute("width",String(Math.round(frWidth)))}
});
frAll("table, tbody, thead, tr, td, th").forEach(function(frEl){frEl.removeAttribute("class")});
frAll(".TableCellContent").forEach(function(frEl){var frCell=frEl.closest("td, th");if(frCell&&frEl.style.padding)frCell.style.padding=frEl.style.padding;frUnwrap(frEl)});
frAll("div.OutlineElement, div.TableContainer").forEach(frUnwrap);
return frBody.innerHTML;
}
"""
FR_OFFICE_CLIPBOARD = "".join(line.strip() for line in FR_OFFICE_CLIPBOARD.strip().splitlines())

FR_EOP_TEST = r'''=(/<span[^>]+class=["']?EOP\b/i.test('''
FR_EOP_STRIP = r'''.replace(/<span\b[^>]*class=["'][^"']*\bEOP\b[^"']*["'][^>]*>[\s\S]*?<\/span>/gi,"")),null)'''

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: Office's clipboard is read as its document",
        re.compile(
            r'([\w$]+)' + re.escape(FR_EOP_TEST) + r'([\w$]+)' + re.escape(')&&(') + r'\2=\2' + re.escape(FR_EOP_STRIP)
        ),
        lambda m: m[1] + '=(' + m[2] + '=' + FR_OFFICE_CLIPBOARD + '(' + m[2] + '),null)',
        lambda c: "function frOfficeClipboard(frHtml){" in c,
    )

# ── Fix 62: core bundles — a paste continues the paragraph at the caret ────
#
# Pasting copied paragraphs in the middle of a paragraph, Froala ends that
# paragraph at the caret and puts the first pasted paragraph after it, on a
# line of its own. Word, Google Docs and the browser itself continue the
# paragraph with the first pasted one's text, and the rest follow as
# paragraphs. Do the same: as a paste starts, note the text before the caret
# in its paragraph; once the HTML is in, the first pasted paragraph's text
# joins the paragraph that still ends with that text (in its own font, size,
# colour, weight, style and highlight, which go on a run around it).
#
# Upstream patterns (variable names change each release):
#   function f(e,t){var n=t||e&&e.clipboardData;if(!1===v.events.trigger("paste.before",[e,t]))
#   v.html.insert(e,!0)}v.events.trigger("paste.after")
#
# Fixed patterns:
#   …clipboardData;v.frPasteTextBefore=function frTextBeforeCaret(frEditor){…}(v);if(!1===…
#   v.html.insert(e,!0)}(function frContinuePastedParagraph(frEditor){…})(v),v.events.trigger("paste.after")

FR_TEXT_BEFORE_CARET = r"""
function frTextBeforeCaret(frEditor){
var frSelection=frEditor.o_doc.getSelection();
if(!frSelection||!frSelection.rangeCount)return "";
var frCaret=frSelection.getRangeAt(0),frAnchor=frCaret.startContainer;
var frParagraph=(1===frAnchor.nodeType?frAnchor:frAnchor.parentElement);
frParagraph=frParagraph&&frParagraph.closest("p");
if(!frParagraph||!frEditor.el.contains(frParagraph))return "";
var frBefore=frEditor.o_doc.createRange();
frBefore.selectNodeContents(frParagraph);
frBefore.setEnd(frCaret.startContainer,frCaret.startOffset);
return frBefore.toString().replace(/[​﻿]/g,"").trim();
}
"""
FR_CONTINUE_PASTED = r"""
function frContinuePastedParagraph(frEditor){
var frBefore=frEditor.frPasteTextBefore;
frEditor.frPasteTextBefore="";
if(!frBefore)return;
var frPasted=frEditor.el.querySelector("[data-pasted]"),frParagraph=frPasted&&frPasted.previousElementSibling;
if(!frPasted||"P"!==frPasted.tagName||!frParagraph||"P"!==frParagraph.tagName)return;
if(frParagraph.textContent.replace(/[​﻿]/g,"").trim()!==frBefore)return;
var frRun=null;
["font-family","font-size","color","font-weight","font-style","background-color"].forEach(function(frProperty){
var frValue=frPasted.style.getPropertyValue(frProperty);
if(frValue){frRun=frRun||frEditor.o_doc.createElement("span");frRun.style.setProperty(frProperty,frValue)}
});
var frInto=frRun||frParagraph;
while(frPasted.firstChild)frInto.appendChild(frPasted.firstChild);
if(frRun)frParagraph.appendChild(frRun);
frPasted.parentNode.removeChild(frPasted);
}
"""
FR_TEXT_BEFORE_CARET = "".join(line.strip() for line in FR_TEXT_BEFORE_CARET.strip().splitlines())
FR_CONTINUE_PASTED = "".join(line.strip() for line in FR_CONTINUE_PASTED.strip().splitlines())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a paste notes the text before the caret in its paragraph",
        re.compile(
            r'(function [\w$]+\(([\w$]+),([\w$]+)\)\{var [\w$]+=\3\|\|\2&&\2\.clipboardData;)'
            r'(if\(!1===([\w$]+)\.events\.trigger\("paste\.before",\[\2,\3\]\)\))'
        ),
        lambda m: f'{m[1]}{m[5]}.frPasteTextBefore={FR_TEXT_BEFORE_CARET}({m[5]});{m[4]}',
        lambda c: "function frTextBeforeCaret(frEditor){" in c,
    )
    apply_fix(
        core_bundle,
        f"{core_bundle}: a paste continues the paragraph at the caret",
        re.compile(r'(([\w$]+)\.html\.insert\(([\w$]+),!0\)\})(\2\.events\.trigger\("paste\.after"\))'),
        lambda m: f'{m[1]}({FR_CONTINUE_PASTED})({m[2]}),{m[4]}',
        lambda c: "function frContinuePastedParagraph(frEditor){" in c,
    )

# ── Fix 63: core bundles — a table keeps its column widths when they go ────
#
# Google Docs and Excel give a table's column widths only in its column group
# (<colgroup><col width="297"><col width="296">), and the table itself none.
# The paste denies colgroup and col (pasteDeniedTags), so the widths went with
# them and the table shrank to its text, where Google Docs spans the page.
# When the clean-up is about to drop column groups, a table without a width of
# its own takes their sum as its width attribute, and each cell of its first
# row its column's, as desktop Word writes them.
#
# Upstream pattern (variable names change each release):
#   html:function(e,t,n,o){void 0===t&&(t=[]),void 0===n&&(n=[]),
#
# Fixed pattern:
#   html:function(e,t,n,o){void 0===t&&(t=[]),void 0===n&&(n=[]),e=function frColumnWidths(frHtml,frDenied){…}(e,t),

FR_COLUMN_WIDTHS = r"""
function frColumnWidths(frHtml,frDenied){
if(frDenied.indexOf("col")<0||!/<col\b/i.test(frHtml))return frHtml;
return frHtml.replace(/<table\b[^>]*>[\s\S]*?<\/table>/gi,function(frTableHtml){
if(!/<col\b/i.test(frTableHtml)||/<table\b/i.test(frTableHtml.slice(6)))return frTableHtml;
var frBox=document.createElement("template");
frBox.innerHTML=frTableHtml;
var frTable=frBox.content.querySelector("table");
if(!frTable)return frTableHtml;
var frWidths=Array.prototype.map.call(frTable.querySelectorAll(":scope > colgroup > col, :scope > col"),function(frCol){return parseFloat(frCol.getAttribute("width")||frCol.style.width)});
if(!frWidths.length||frWidths.some(function(frWidth){return!(frWidth>0)}))return frTableHtml;
if(!frTable.hasAttribute("width")&&!frTable.style.width)frTable.setAttribute("width",String(Math.round(frWidths.reduce(function(frSum,frWidth){return frSum+frWidth},0))));
var frRow=frTable.querySelector("tr"),frCells=frRow?Array.prototype.slice.call(frRow.children):[];
if(frCells.length===frWidths.length&&!frCells.some(function(frCell){return frCell.hasAttribute("colspan")})){
frCells.forEach(function(frCell,frIndex){if(!frCell.hasAttribute("width")&&!frCell.style.width)frCell.setAttribute("width",String(Math.round(frWidths[frIndex])))});
}
return frBox.innerHTML;
});
}
"""
FR_COLUMN_WIDTHS = "".join(line.strip() for line in FR_COLUMN_WIDTHS.strip().splitlines())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a table keeps its column widths when its column group goes",
        re.compile(
            r'(html:function\(([\w$]+),([\w$]+),[\w$]+,[\w$]+\)\{void 0===\3&&\(\3=\[\]\),void 0===([\w$]+)&&\(\4=\[\]\),)'
        ),
        lambda m: f'{m[1]}{m[2]}={FR_COLUMN_WIDTHS}({m[2]},{m[3]}),',
        lambda c: "function frColumnWidths(frHtml,frDenied){" in c,
    )

# ── Fix 64: core bundles — an editor keeps showing its content as it starts ─
#
# Started on an element that already shows its text (an inline editor opened
# on a paragraph), the editor notes the element's HTML, then empties the
# element at once to put its own wrapper in, and only sets the HTML back after
# a timeout, once its modules are in. In between the element is empty: for a
# frame or two the text vanishes, the element collapses and everything below
# it jumps up and back (and a scroll position the collapse no longer allows is
# lost). The wrapper's inner element now takes the element's own nodes as it
# is made, so the text stays where it is until the editor sets it again.
#
# Upstream pattern (variable names change each release):
#   :(this.$el=C(this.o_doc.createElement("DIV")),this.el=this.$el.get(0),this.$wp=
#
# Fixed pattern:
#   …this.el=this.$el.get(0),"TEXTAREA"!==this.$oel.get(0).tagName&&function frKeepContentWhileStarting(frFrom,frInto){…}(this.$box.get(0),this.el),this.$wp=

FR_KEEP_CONTENT = (
    'function frKeepContentWhileStarting(frFrom,frInto){'
    'if(frFrom&&frFrom!==frInto)while(frFrom.firstChild)frInto.appendChild(frFrom.firstChild)}'
)

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: an editor keeps showing its content as it starts",
        re.compile(
            r'(:\(this\.\$el=[\w$]+\(this\.o_doc\.createElement\("DIV"\)\),this\.el=this\.\$el\.get\(0\),)(this\.\$wp=)'
        ),
        lambda m: f'{m[1]}"TEXTAREA"!==this.$oel.get(0).tagName&&{FR_KEEP_CONTENT}(this.$box.get(0),this.el),{m[2]}',
        lambda c: "function frKeepContentWhileStarting(frFrom,frInto){" in c,
    )

# ── Fix 65: core bundles — one pasted paragraph joins a line with text ──────
#
# In paragraph mode the paste unwraps a lone pasted <p> into the caret's
# paragraph only when the <p> has no attributes at all. One with a style (a
# paragraph copied from a page with its spacing, a Word paragraph, or the
# selection's own HTML when words are dragged within the editor: Froala's
# html.getSelected() wraps them in their paragraph whenever it has a style)
# went in as a block: the line was split around it, and words dragged within a
# styled paragraph ended up as a paragraph of their own between the two halves
# of the line they were dropped in ("Drop them" / "these words" / "here.").
# A lone paragraph pasted or dropped into a line that has text now joins it;
# what the paragraph's text looked like (font, size, colour, weight, style,
# highlight) goes on a run around it, as Fix 62 does for the first of several
# paragraphs. Into an empty line it still goes in as the paragraph it is.
#
# Since 5.6.1 the unwrap takes the lone block of the default tag, so in DIV
# mode a lone <div> with no attributes is unwrapped too; that is left as it is.
#
# Upstream pattern (variable names change each release):
#   n=v.html.defaultTag();if(n&&1===s.childNodes.length&&s.childNodes[0].tagName===n.toUpperCase()&&
#     0===s.childNodes[0].attributes.length&&(s.childNodes[0].outerHTML=s.childNodes[0].innerHTML),…
#   (5.6.0 and before: v.opts.enter===U.ENTER_P&&1===s.childNodes.length&&"P"===s.childNodes[0].tagName&&0===…)
#
# Fixed pattern:
#   …s.childNodes[0].tagName===n.toUpperCase()&&("P"===s.childNodes[0].tagName?
#     function frJoinPastedParagraph(frEditor,frParagraph){…}(v,s.childNodes[0]):0===s.childNodes[0].attributes.length&&(…)),…

FR_JOIN_PASTED_PARAGRAPH = r"""
function frJoinPastedParagraph(frEditor,frParagraph){
if(0!==frParagraph.attributes.length){
var frAt=frEditor.selection.element(),frLine=frAt&&frAt.closest?frAt.closest("p, li, h1, h2, h3, h4, h5, h6, pre, td, th"):null;
if(!frLine||!frEditor.el.contains(frLine)||""===frLine.textContent.replace(/[​﻿]/g,"").trim())return;
}
var frRun=null;
["font-family","font-size","color","font-weight","font-style","background-color"].forEach(function(frProperty){
var frValue=frParagraph.style.getPropertyValue(frProperty);
if(frValue){frRun=frRun||frEditor.o_doc.createElement("span");frRun.style.setProperty(frProperty,frValue)}
});
if(frRun){frRun.innerHTML=frParagraph.innerHTML;frParagraph.outerHTML=frRun.outerHTML}else frParagraph.outerHTML=frParagraph.innerHTML;
}
"""
FR_JOIN_PASTED_PARAGRAPH = "".join(line.strip() for line in FR_JOIN_PASTED_PARAGRAPH.strip().splitlines())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: one pasted paragraph joins a line with text",
        re.compile(
            r'(([\w$]+)=([\w$]+)\.html\.defaultTag\(\);if\(\2&&1===([\w$]+)\.childNodes\.length&&'
            r'\4\.childNodes\[0\]\.tagName===\2\.toUpperCase\(\)&&)'
            r'(0===\4\.childNodes\[0\]\.attributes\.length&&\(\4\.childNodes\[0\]\.outerHTML=\4\.childNodes\[0\]\.innerHTML\))'
        ),
        lambda m: f'{m[1]}("P"==={m[4]}.childNodes[0].tagName?{FR_JOIN_PASTED_PARAGRAPH}({m[3]},{m[4]}.childNodes[0]):{m[5]})',
        lambda c: "function frJoinPastedParagraph(frEditor,frParagraph){" in c,
    )


# ── Fix 66: core bundles — paragraphs pasted into a list item are items ─────
#
# Pasting paragraphs into a list item, Froala splits the item at the caret and
# puts the paste in a new item: the first paragraph's text, then the others as
# <p>s inside that same item ("First item" / "Pasted A<p>Pasted B</p>"), each
# with its own paragraph spacing. Word and Google Docs continue the item at the
# caret with the first paragraph and make each further paragraph an item, as
# Fix 62 does with paragraphs. Do the same: as the paste starts, note the list
# the caret is in and the item's text before the caret; once the HTML is in,
# the item holding paragraphs that follows the item ending at the caret (the
# split keeps either half in the original element, depending on where the
# caret was) gives its leading text to that item and becomes one item per
# paragraph.
#
# Since 5.6.1 html.insert makes the items itself when the paste is only
# paragraphs: one new item per paragraph, between the two halves of the item,
# so the first paragraph no longer continues the item at the caret. During a
# paste that noted a list item, the items it makes are marked; once the HTML
# is in, the first marked item joins the item ending at the caret, and the
# marks go.
#
# Upstream pattern (variable names change each release):
#   …o.map(function(e){for(var t=w.doc.createElement("li"),n=0;n<r.attributes.length;n++)"id"!==…;
#     return t.innerHTML=e.innerHTML,t.outerHTML}).join("")
#
# Fixed patterns (the last two are the fork's own Fix 62 code):
#   …t.setAttribute(r.attributes[n].name,r.attributes[n].value);w.frPasteItem&&t.setAttribute("data-fr-pasted-item","true");return …
#   …v.frPasteTextBefore=function frTextBeforeCaret(frEditor){…}(v);v.frPasteItem=function frItemAtCaret(frEditor){…}(v);
#   …(function frContinuePastedParagraph(frEditor){…})(v),(function frPastedParagraphsAsItems(frEditor){…})(v),

FR_ITEM_AT_CARET = r"""
function frItemAtCaret(frEditor){
var frSelection=frEditor.o_doc.getSelection();
if(!frSelection||!frSelection.rangeCount)return null;
var frCaret=frSelection.getRangeAt(0),frAnchor=frCaret.startContainer;
var frElement=1===frAnchor.nodeType?frAnchor:frAnchor.parentElement;
var frBlock=frElement&&frElement.closest("p, li");
if(!frBlock||"LI"!==frBlock.tagName||!frEditor.el.contains(frBlock))return null;
var frBefore=frEditor.o_doc.createRange();
frBefore.selectNodeContents(frBlock);
frBefore.setEnd(frCaret.startContainer,frCaret.startOffset);
return{list:frBlock.parentNode,before:frBefore.toString().replace(/[​﻿]/g,"").trim()};
}
"""
FR_PASTED_AS_ITEMS = r"""
function frPastedParagraphsAsItems(frEditor){
var frAt=frEditor.frPasteItem;
frEditor.frPasteItem=null;
var frMade=frEditor.el.querySelectorAll("li[data-fr-pasted-item]"),frFirst=frMade[0];
for(var frM=0;frM<frMade.length;frM++)frMade[frM].removeAttribute("data-fr-pasted-item");
if(!frAt||!frAt.list.isConnected)return;
if(frFirst){
var frCaretItem=frFirst.previousElementSibling;
if(frCaretItem&&"LI"===frCaretItem.tagName&&frCaretItem.textContent.replace(/[​﻿]/g,"").trim()===frAt.before){
while(frFirst.firstChild)frCaretItem.appendChild(frFirst.firstChild);
frFirst.parentNode.removeChild(frFirst);
}
return;
}
var frPasted=Array.prototype.find.call(frAt.list.children,function(frItem){
var frPrevious=frItem.previousElementSibling;
return"LI"===frItem.tagName&&frItem.querySelector(":scope > p")&&frPrevious&&"LI"===frPrevious.tagName&&frPrevious.textContent.replace(/[​﻿]/g,"").trim()===frAt.before;
});
if(!frPasted)return;
var frInto=frPasted.previousElementSibling;
Array.prototype.slice.call(frPasted.childNodes).forEach(function(frNode){
if(1===frNode.nodeType&&"P"===frNode.tagName){
frInto=frEditor.o_doc.createElement("li");
while(frNode.firstChild)frInto.appendChild(frNode.firstChild);
frPasted.parentNode.insertBefore(frInto,frPasted);
frNode.parentNode.removeChild(frNode);
}else frInto.appendChild(frNode);
});
if(!frPasted.firstChild)frPasted.parentNode.removeChild(frPasted);
}
"""
FR_ITEM_AT_CARET = "".join(line.strip() for line in FR_ITEM_AT_CARET.strip().splitlines())
FR_PASTED_AS_ITEMS = "".join(line.strip() for line in FR_PASTED_AS_ITEMS.strip().splitlines())

for core_bundle in (
    "js/froala_editor.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        core_bundle,
        f"{core_bundle}: a paste notes the list item at the caret",
        re.compile(r'(([\w$]+)\.frPasteTextBefore=function frTextBeforeCaret\(frEditor\)\{.*?\}\(\2\);)'),
        lambda m: f'{m[1]}{m[2]}.frPasteItem={FR_ITEM_AT_CARET}({m[2]});',
        lambda c: "function frItemAtCaret(frEditor){" in c,
    )
    apply_fix(
        core_bundle,
        f"{core_bundle}: the items a paste makes in a list are marked",
        re.compile(
            r'(\.map\(function\(([\w$]+)\)\{for\(var ([\w$]+)=([\w$]+)\.doc\.createElement\("li"\),([\w$]+)=0;'
            r'\5<([\w$]+)\.attributes\.length;\5\+\+\)"id"!==\6\.attributes\[\5\]\.name&&'
            r'\3\.setAttribute\(\6\.attributes\[\5\]\.name,\6\.attributes\[\5\]\.value\);)'
            r'(return \3\.innerHTML=\2\.innerHTML,\3\.outerHTML\})'
        ),
        lambda m: f'{m[1]}{m[4]}.frPasteItem&&{m[3]}.setAttribute("data-fr-pasted-item","true");{m[7]}',
        lambda c: '.setAttribute("data-fr-pasted-item","true");' in c,
    )
    apply_fix(
        core_bundle,
        f"{core_bundle}: paragraphs pasted into a list item are items",
        re.compile(r'(\(function frContinuePastedParagraph\(frEditor\)\{.*?\}\)\(([\w$]+)\),)'),
        lambda m: f'{m[1]}({FR_PASTED_AS_ITEMS})({m[2]}),',
        lambda c: "function frPastedParagraphsAsItems(frEditor){" in c,
    )

# ── Fix 67: word_paste bundles — Clean keeps a paragraph's space before and after ─
#
# The Word paste question's Clean keeps only list-style-type and margin-left
# (a list's markers and its nesting), so each paragraph loses the space Word
# gives it before and after (Format → Paragraph → Spacing). The editor around
# the paste then has nothing to go by: a paragraph without spacing of its own
# takes the browser's 1em, and a table whose cells Word spaces at 0 arrived as
# tall rows. Keep the space before and after as well; fonts, sizes, colours,
# shading and the rest still go.
#
# Upstream pattern (variable names change each release):
#   t||(M.opts.wordAllowedStyleProps=["list-style-type","margin-left"])
#
# Fixed pattern:
#   t||(M.opts.wordAllowedStyleProps=["list-style-type","margin-left","margin","margin-top","margin-bottom"])

for word_paste_bundle in (
    "js/plugins/word_paste.min.js",
    "js/plugins.pkgd.min.js",
    "js/froala_editor.pkgd.min.js",
):
    apply_fix(
        word_paste_bundle,
        f"{word_paste_bundle}: Clean keeps a paragraph's space before and after",
        re.compile(r'(\.opts\.wordAllowedStyleProps=\["list-style-type","margin-left")\]'),
        lambda m: f'{m[1]},"margin","margin-top","margin-bottom"]',
        lambda c: '.opts.wordAllowedStyleProps=["list-style-type","margin-left","margin","margin-top","margin-bottom"]' in c,
    )

# ── Print results ──────────────────────────────────────────────────────────
for status, desc, detail in results:
    suffix = f" ({detail})" if detail else ""
    print(f"  {status:4s}  {desc}{suffix}")

ok = sum(1 for s, _, _ in results if s == "OK")
skip = sum(1 for s, _, _ in results if s == "SKIP")
fail = sum(1 for s, _, _ in results if s == "FAIL")
print(f"\nDone: {ok} applied, {skip} skipped, {fail} failed")

sys.exit(1 if fail > 0 else 0)
PYEOF
