# JSX / HTML Intrinsic Elements (`.upx`)

Reference guide for built-in HTML and SVG intrinsic elements used in `.upx` components.

## Layout & Container Elements

- `<div>`: Generic block-level container (`className`, `id`, `style`, `role`, `onClick`, `children`).
- `<span>`: Generic inline container (`className`, `style`, `children`).
- `<section>`: Standalone thematic document section (`aria-label`, `className`, `children`).
- `<main>`: Dominant primary content region of the document (`className`, `children`).
- `<nav>`: Navigation links container (`aria-label`, `className`, `children`).
- `<header>`: Introductory or navigational header group (`className`, `children`).
- `<footer>`: Footer section for its nearest sectioning root (`className`, `children`).
- `<article>`: Self-contained composition (`className`, `children`).
- `<aside>`: Tangentially related sidebar or callout region (`className`, `children`).

## Interactive & Form Elements

- `<button>`: Clickable action control (`type`: `"button" | "submit" | "reset"`, `disabled`, `onClick`, `aria-label`).
- `<input>`: Interactive input field (`type`, `value`, `checked`, `placeholder`, `disabled`, `onChange`, `onKeyDown`).
- `<textarea>`: Multi-line plain-text editing control (`value`, `rows`, `placeholder`, `onChange`, `onKeyDown`).
- `<select>`: Drop-down option selector (`value`, `disabled`, `onChange`, `children`).
- `<option>`: Selectable item inside `<select>` (`value`, `disabled`, `children`).
- `<form>`: Interactive form container (`onSubmit`, `className`, `children`).
- `<label>`: Caption associated with a form control (`htmlFor`, `className`, `children`).
- `<a>`: Hyperlink anchor (`href`, `target`, `rel`, `download`, `onClick`, `children`).
- `<dialog>`: Modal or non-modal dialog box (`open`, `onClose`, `className`, `children`).

## Typography & Lists

- `<p>`: Paragraph of text (`className`, `children`).
- `<h1>` to `<h6>`: Section headings levels 1 through 6 (`className`, `children`).
- `<ul>`: Unordered bulleted list (`className`, `children`).
- `<ol>`: Ordered numbered list (`className`, `children`).
- `<li>`: List item inside `<ul>` or `<ol>` (`className`, `children`).
- `<pre>`: Preformatted text block preserving whitespace (`className`, `children`).
- `<code>`: Inline code fragment (`className`, `children`).
- `<i>`: Icon or idiomatic inline element (e.g. Remix Icon `className="ri-..."`, `aria-hidden`).
- `<strong>`, `<em>`, `<small>`, `<hr>`, `<br>`: Inline emphasis and thematic breaks.

## Media & Graphics

- `<img>`: Embedded image (`src`, `alt`, `width`, `height`, `loading`, `className`).
- `<svg>`: Scalable Vector Graphics container (`viewBox`, `width`, `height`, `fill`, `stroke`, `children`).
- `<audio>`: Embedded audio player (`src`, `controls`, `preload`, `onTimeUpdate`).
- `<video>`: Embedded video player (`src`, `controls`, `playsInline`, `poster`).
- `<canvas>`: Scriptable 2D/WebGL bitmap drawing surface (`width`, `height`, `ref`).

## Tables

- `<table>`, `<thead>`, `<tbody>`, `<tr>`, `<th>`, `<td>`: Tabular data layout elements.
