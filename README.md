# Story SFX Spec

A single-page tool for planning sound effects and background music for Wrapped-style stories.

- **Tool:** open `index.html` (or the GitHub Pages link). Projects are saved in your own browser; share them with Export → Bundle / Import.
- **Mobile preview:** each person has their own phone link, `?preview=preview/<name>.json`. It plays that file full screen. Tap the left third to go back, the right two-thirds for the next story, press and hold to pause. Plain `?preview` plays the demo in `preview/project.json`.

## Live preview on your phone (recommended)

1. In the tool, **Mobile preview → Live preview on phone → Turn on**.
2. Scan the QR code with your phone camera and keep that page open.
3. Every edit on the desktop shows on the phone in a couple of seconds.

Each browser gets its own private link. Previews are stored in Supabase (setup: `supabase/setup.sql`).

## Publishing a fixed mobile preview file

1. In the tool, Mobile preview → **Copy link** (the first time it asks for your name, e.g. `anna`).
2. Export → **Publish mobile preview** downloads `anna.json`.
3. Upload it to this repo's `preview/` folder (*Add file → Upload files*). Upload again with the same name to update it.
4. Open your link on the phone about a minute later.
