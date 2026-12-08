## Configuration What's New Dialog

### Context
- After an upgrade, Twake Mail shows a "What's new in Twake Mail" dialog once per device, the first time the user reaches the mailbox, on web, Android and iOS.
- The notes ship inside the build, so they always describe the running version and also show offline on mobile.
- A build with no notes shows no dialog.

### How to write the notes
In `assets/release-notes/`:
- `en.md` holds the notes of the release. Leave it empty to show nothing.
- `fr.md`, `vi.md`, `ru.md`, … translate it, one file per language code. A language without its file shows the English notes.
- A line starting with `- ` is a bullet, any other line is a paragraph.
- `whats-new.png` (optional) is a screenshot of the release, drawn in a banner above the title. Use a PNG of about 1088×354 px (3:1, 2x of the 544 px dialog) and keep the important part in its top half: only the top shows, about 130 px high on tablets and web, 100 px on phones. Without it the dialog starts with the title.

**On every release**: when you change `en.md`, also replace `whats-new.png` with a screenshot of this release, or remove it. Otherwise the dialog shows the previous release's screenshot. The "Release notes check" workflow warns on a pull request that changes `en.md` but not `whats-new.png`.

A device shows the notes again only when `en.md` changes, so a fixed translation or a rebuild with the same notes is not shown twice.

### How to config the link
In [env.file]:
- To add a "See everything that's new" link under the notes:
```RELEASE_NOTES_URL=https://example.com/twake-mail/releases```
- To show no link:
```RELEASE_NOTES_URL=```
    or remove the key.

Only an absolute `http` or `https` URL is used, anything else shows no link.
