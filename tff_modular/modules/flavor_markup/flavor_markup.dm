/*
 * FLUFFY FRONTIER - FLAVOR TEXT MARKUP
 *
 * Lets players format flavor text (and other OOC descriptions such as the
 * examine panel, character directory and silicon flavor text) with simple markup:
 *
 *   +bold+
 *   _underline_
 *   %RRGGBB colored text&/      (color tag; if &/ is missing, the color applies
 *                                until the end of the line. No <> characters,
 *                                since flavor text input strips them)
 *   (centered line)             (a line fully wrapped in parentheses is centered)
 *   #Heading                    (a line starting with # becomes a big heading, like <h1>)
 *   \marker                     (backslash escape: \+ \_ \~ \% \& \# \( produce
 *                                a literal marker instead of starting a tag)
 *
 * NOTE: ~strikethrough~ was dropped on purpose: DOMPurify's default allow-list
 * in tgui/sanitize.ts does not carry the <s> tag, so strikethrough was either
 * rendered as literal markup or stripped in the browser. \~ still unescapes,
 * so old text keeps its literal tildes.
 *
 * IMPLEMENTATION: pass-based parser.
 *
 * Each tag type has its own pass that runs over the text left by the previous
 * pass. Because every pass only rewrites complete +marker+ pairs (non-greedy,
 * same-marker), nesting falls out naturally: an inner tag simply becomes part
 * of the outer tag's content and gets processed by a later pass. This is the
 * same technique say.dm uses for message emphasis (|bold|, _italic_).
 *
 * Pass order (HTML mode):
 *   0. html-escape  < >            -> &lt; &gt;   (user content, once, see below)
 *   1. color      %RRGGBB ... &/   -> <span style='color:#RRGGBB'> ... </span>
 *   2. bold       +...+            -> <b>...</b>
 *   3. underline  _..._            -> <u>...</u>
 *   4. linkify    http...          -> <a href=...>...</a> (URL is escaped)
 *   5. unescape   \marker          -> marker
 *
 * SECURITY: the tgui interfaces render the parser output with
 * dangerouslySetInnerHTML, and the to_chat record branches render it into
 * the BYOND output window. The flavor/notes input fields strip < > on the
 * client, but that is not server-side validation, so the parser must not
 * trust its input:
 *   - parse_flavor_markup_line() escapes < and > in user content once, before
 *     any pass runs, so content can never close a generated tag or open a new
 *     one. Only < and > are escaped (not & or the markers), which keeps &/ color
 *     closes and \escapes working. Escaping deliberately does NOT happen in
 *     flavor_markup_inline(): the recursive calls there receive HTML the outer
 *     passes already generated, and escaping it again would print those tags as
 *     visible text (~+bold+~ used to come out as &lt;b&gt;bold&lt;/b&gt;).
 *   - flavor_markup_linkify() escapes the URL (' " &) before inserting it
 *     into href='...' and the link text, so a quote inside the URL cannot
 *     close the href attribute and inject extra attributes (e.g.
 *     http://x.com/'onmouseover='alert(1)).
 *   - on the tgui side every render site runs the result through
 *     sanitizeText() (tgui/sanitize.ts, DOMPurify) with an explicit allow-list,
 *     so anything the parser let through is stripped in the browser.
 *
 * Pass order (plain mode, used for the examine preview):
 *   1. color      %RRGGBB ... &/   -> content only
 *   2. bold/underline              -> content only
 *   3. unescape   \marker          -> marker
 *   (no linkify - the preview is plain text)
 *
 * Line-level markup (# heading, (centered)) is handled per line before the
 * inline passes run.
 *
 * Pass plain = TRUE to strip the markup instead of converting it to HTML
 * (used for the examine preview, which should look like unformatted text).
 *
 * NOTE: all position math uses findtext_char()/copytext_char()/length_char(),
 * because findtext()/copytext() are BYTE-based and flavor text is full of
 * multibyte characters (Cyrillic etc). Mixing the two shifts indices and
 * eats characters.
 */

/// Maximum nesting depth for inline markup, guards against runaway recursion
#define FLAVOR_MARKUP_MAX_DEPTH 5

/// Converts flavor text markup into HTML. Safe to call on any string.
/// plain = TRUE strips the markup instead (returns plain text).
/proc/parse_flavor_markup(text, plain = FALSE)
	if(!text)
		return ""
	var/list/lines = splittext(text, "\n")
	var/output = ""
	for(var/line as anything in lines)
		output += "[parse_flavor_markup_line(line, plain)]<br>"
	// strip the trailing <br>
	if(length(output) > 4)
		output = copytext(output, 1, length(output) - 4)
	return output

/// Handles line-level markup: # headings and (centered) lines.
/// `line` is raw user content, so < and > are escaped here, once, before any
/// inline pass sees it (see the SECURITY note above).
/proc/parse_flavor_markup_line(line, plain = FALSE)
	if(!length(line))
		return ""
	line = flavor_markup_escape_content(line)
	// Heading: a line starting with # (but not \#)
	if(copytext_char(line, 1, 2) == "#" && copytext_char(line, 2, 3) != "\\")
		var/header_text = copytext_char(line, 2)
		if(plain)
			return flavor_markup_inline(header_text, 0, TRUE)
		return "<span style='font-size:1.35em; font-weight:bold; display:block'>[flavor_markup_inline(header_text)]</span>"
	// Centered: a line fully wrapped in parentheses (but not \( ... \))
	if(length_char(line) >= 2 && copytext_char(line, 1, 2) == "(" && copytext_char(line, length_char(line)) == ")")
		var/centered_text = copytext_char(line, 2, length_char(line))
		if(plain)
			return flavor_markup_inline(centered_text, 0, TRUE)
		return "<div style='text-align:center'>[flavor_markup_inline(centered_text)]</div>"
	return flavor_markup_inline(line, 0, plain)

/// Escapes the raw HTML-significant characters of user content.
///
/// FLUFFY FRONTIER EDIT - FLAVOR MARKUP: security fix. Called exactly once per line, from
/// parse_flavor_markup_line(). Deliberately NOT called from
/// flavor_markup_inline(): nested calls operate on HTML the outer passes have
/// already generated, and escaping it again turns those tags into visible
/// text instead of markup.
///
/// Only < and > are escaped: markers, & and backslashes are left alone so
/// &/ color closes and \escapes keep working.
/proc/flavor_markup_escape_content(text)
	if(!findtext_char(text, "<") && !findtext_char(text, ">"))
		return text
	var/output = replacetext(text, "<", "&lt;")
	output = replacetext(output, ">", "&gt;")
	return output

/// Runs every inline pass over one line of text.
/// `text` is expected to be ALREADY HTML-escaped (see
/// flavor_markup_escape_content()): the recursive calls below feed it generated
/// HTML on purpose, so escaping here again would break nested tags.
/// depth guards against runaway recursion (each pass recurses into content).
/proc/flavor_markup_inline(text, depth = 0, plain = FALSE)
	if(!length(text) || depth > FLAVOR_MARKUP_MAX_DEPTH)
		return text
	var/output = text

	// Pass 1: color tags %RRGGBB ... &/ (or to end of line if &/ is missing)
	output = flavor_markup_color_pass(output, plain, depth)
	// Pass 2: bold +...+
	output = flavor_markup_pair_pass(output, "+", "b", plain, depth)
	// Pass 3: underline _..._
	output = flavor_markup_pair_pass(output, "_", "u", plain, depth)
	// Pass 4: linkify plain URLs (HTML mode only).
	// Only at the top level (depth 0): nested calls already linkified their
	// content, and running linkify again on generated HTML would corrupt it.
	if(!plain && !depth)
		output = flavor_markup_linkify(output)
	// Pass 5: unescape \marker -> marker
	output = flavor_markup_unescape(output)

	return output

/// Color pass: %RRGGBB ... &/ -> <span style='color:#RRGGBB'> ... </span>
/// (or content only in plain mode). If &/ is missing, the color runs to the
/// end of the line. Recurses into the content so nested tags still get parsed.
///
/// The closing &/ is found with a nesting-aware scan: we walk forward tracking
/// a stack of open color tags. A &/ pops the most recent open color, so a &/
/// belonging to an inner color does not close the outer one early.
/proc/flavor_markup_color_pass(text, plain, depth)
	var/output = ""
	var/i = 1
	var/text_length = length_char(text)
	while(i <= text_length)
		var/current_char = copytext_char(text, i, i + 1)
		// Look for a color tag start: %RRGGBB (but not \%)
		if(current_char == "%" && copytext_char(text, i - 1, i) != "\\" && i + 6 <= text_length)
			var/hex_part = copytext_char(text, i + 1, i + 7)
			if(length_char(hex_part) == 6 && is_flavor_markup_hex(hex_part))
				// Find the closing &/ with nesting awareness
				var/close_pos = flavor_markup_find_color_close(text, i + 7)
				var/inner_end = text_length + 1
				if(close_pos)
					inner_end = close_pos
				var/inner = flavor_markup_inline(copytext_char(text, i + 7, inner_end), depth + 1, plain)
				output += plain ? inner : "<span style='color:#[hex_part]'>[inner]</span>"
				i = close_pos ? close_pos + 2 : text_length + 1
				continue
		output += current_char
		i++
	return output

/// Finds the &/ that closes a color tag whose content starts at `from`.
///
/// Walks forward with a stack of open color tags (%RRGGBB). Every time we see
/// a new color tag we push it; every time we see &/ we pop. The &/ that closes
/// OUR tag is the one that pops the first pushed entry (i.e. the first &/ that
/// appears when the stack has exactly one entry — ours).
///
/// Simpler equivalent: the first &/ whose depth (number of open colors before
/// it) is exactly 1. Returns null if there is none.
/proc/flavor_markup_find_color_close(text, from)
	var/pos = from
	var/text_length = length_char(text)
	var/depth = 1 // we are inside one color tag (the one we are closing)
	while(pos <= text_length)
		var/current_char = copytext_char(text, pos, pos + 1)
		// Skip escaped characters
		if(copytext_char(text, pos - 1, pos) == "\\")
			pos += 2
			continue
		// New color tag opens?
		if(current_char == "%" && pos + 6 <= text_length && is_flavor_markup_hex(copytext_char(text, pos + 1, pos + 7)))
			depth++
			pos += 7
			continue
		// &/ closes one level
		if(current_char == "&" && copytext_char(text, pos + 1, pos + 2) == "/")
			depth--
			if(depth <= 0)
				return pos
			pos += 2
			continue
		pos++
	return null

/// Pair pass: MARKER content MARKER -> <tag>content</tag> (non-greedy, same
/// marker). Recurses into the content so nested tags still get parsed.
/// Used for +bold+ and _underline_.
/proc/flavor_markup_pair_pass(text, marker, html_tag, plain, depth)
	var/output = ""
	var/i = 1
	var/text_length = length_char(text)
	while(i <= text_length)
		var/current_char = copytext_char(text, i, i + 1)
		// Skip escaped markers
		if(current_char == marker && copytext_char(text, i - 1, i) != "\\")
			var/close_pos = flavor_markup_find_pair_close(text, marker, i + 1)
			if(close_pos)
				var/inner = flavor_markup_inline(copytext_char(text, i + 1, close_pos), depth + 1, plain)
				output += plain ? inner : "<[html_tag]>[inner]</[html_tag]>"
				i = close_pos + 1
				continue
		output += current_char
		i++
	return output

/// Finds the closing marker for an inline tag, skipping escaped markers.
/proc/flavor_markup_find_pair_close(text, marker, from)
	var/pos = from
	var/text_length = length_char(text)
	while(pos <= text_length)
		var/current_char = copytext_char(text, pos, pos + 1)
		if(current_char == marker && copytext_char(text, pos - 1, pos) != "\\")
			return pos
		pos++
	return null

/// Unescapes \marker -> marker for all escapable characters (+ _ ~ % & # ().
/proc/flavor_markup_unescape(text)
	if(!findtext_char(text, "\\"))
		return text
	var/output = ""
	var/i = 1
	var/text_length = length_char(text)
	while(i <= text_length)
		var/current_char = copytext_char(text, i, i + 1)
		if(current_char == "\\" && i < text_length)
			var/next_char = copytext_char(text, i + 1, i + 2)
			if(next_char in list("+", "_", "~", "%", "&", "#", "(", ")", "\\"))
				output += next_char
				i += 2
				continue
		output += current_char
		i++
	return output

/// Checks whether a string consists only of hex color characters.
/proc/is_flavor_markup_hex(hex_string)
	var/static/list/hex_characters = list("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f")
	for(var/i = 1 to length(hex_string))
		if(!(LOWER_TEXT(copytext(hex_string, i, i + 1)) in hex_characters))
			return FALSE
	return TRUE

/// Escapes HTML-significant characters in a URL so it is safe to insert into
/// href='...' and as link text. A quote inside the URL would otherwise close
/// the href attribute and inject extra attributes (e.g. onmouseover).
/// & must be escaped first.
/proc/flavor_markup_escape_url(url)
	var/output = replacetext(url, "&", "&amp;")
	output = replacetext(output, "'", "&#39;")
	output = replacetext(output, "\"", "&#34;")
	return output

/// Wraps plain URLs in the text with anchor tags. Runs on already-parsed HTML,
/// so we must skip "http" occurrences that sit inside a generated tag (e.g.
/// inside <span style='...'> or <a href='...'>). We track whether we are
/// inside a <...> tag and only linkify URLs that appear outside of tags.
/proc/flavor_markup_linkify(text)
	if(!findtext_char(text, "http"))
		return text
	var/output = ""
	var/pos = 1
	var/text_length = length_char(text)
	var/inside_tag = FALSE
	while(pos <= text_length)
		var/current_char = copytext_char(text, pos, pos + 1)
		if(current_char == "<")
			inside_tag = TRUE
			output += current_char
			pos++
			continue
		if(current_char == ">")
			inside_tag = FALSE
			output += current_char
			pos++
			continue
		if(!inside_tag && current_char == "h" && copytext_char(text, pos, pos + 4) == "http")
			// A URL ends at the first whitespace, HTML tag start, or end of text
			var/url_end = text_length + 1
			var/space_pos = findtext_char(text, " ", pos)
			var/newline_pos = findtext_char(text, "\n", pos)
			var/tag_pos = findtext_char(text, "<", pos)
			if(space_pos && space_pos < url_end)
				url_end = space_pos
			if(newline_pos && newline_pos < url_end)
				url_end = newline_pos
			if(tag_pos && tag_pos < url_end)
				url_end = tag_pos
			// FLUFFY FRONTIER EDIT - SECURITY: escape the URL before it goes
			// into href='...' and the link text (quote injection fix).
			var/url = copytext_char(text, pos, url_end)
			var/escaped_url = flavor_markup_escape_url(url)
			output += "<a href='[escaped_url]' style='color:#0591e3'>[escaped_url]</a>"
			pos = url_end
			continue
		output += current_char
		pos++
	return output

#undef FLAVOR_MARKUP_MAX_DEPTH
