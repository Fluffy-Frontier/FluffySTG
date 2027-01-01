// FLUFFY FRONTIER ADDITION START - FLAVOR MARKUP: shared renderer for flavor text markup. All tgui interfaces that display flavor text (ExaminePanel, Character Directory, medical and security records) render it through this helper instead of raw dangerouslySetInnerHTML.
import { sanitizeText } from '../sanitize';

/**
 * HTML tags that the flavor markup parser
 * (tff_modular/modules/flavor_markup/flavor_markup.dm) is allowed to generate.
 *
 * sanitizeText()'s default allow-list does not carry `a`, so the linkify output
 * would be dropped; the list is passed explicitly to keep the links.
 */
const FLAVOR_MARKUP_TAGS = ['a', 'b', 'br', 'div', 'span', 'u'];

/**
 * Attributes DOMPurify is told to strip on top of its own defaults.
 *
 * Note that sanitizeText()'s `forbidAttr` argument is DOMPurify's FORBID_ATTR,
 * i.e. an exclusion list, not an allow-list: the default `['class', 'style',
 * 'background']` therefore removes `style` as well, which would kill every
 * color tag, heading and centered line the parser generates. Passing an empty
 * list keeps DOMPurify's default attribute allow-list (style, href, title,
 * dir, ...) and drops event handlers and everything else not on it.
 */
const FLAVOR_MARKUP_FORBID_ATTR: string[] = [];

/**
 * Renders flavor text markup (ExaminePanel, Character Directory, medical and
 * security records) as HTML.
 *
 * The parser escapes < and > in user content and quotes the generated href, but
 * its output still reaches dangerouslySetInnerHTML and the DM side is not a
 * server-side validation of the input fields, so the result is sanitized here
 * as well. Anything outside the allow-list is stripped in the browser.
 *
 * @param text - parser output, or null/undefined/empty
 */
export function renderFlavorText(text: string) {
  if (!text) return null;
  return (
    <div
      dangerouslySetInnerHTML={{
        __html: sanitizeText(text, false, FLAVOR_MARKUP_TAGS, FLAVOR_MARKUP_FORBID_ATTR),
      }}
    />
  );
}
// FLUFFY FRONTIER ADDITION END