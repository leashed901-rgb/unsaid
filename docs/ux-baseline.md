# UX Baseline — the common-sense rules for the Unsaid admin

The admin's owner is a smart, non-technical person running her business. She
will never read a manual before using a screen, and she should never have to.
**If a screen needs a manual, the screen is wrong — fix the screen.** The Help
Center (`/admin/help`) exists to orient, not to excuse a confusing interface.

Every change to the admin — every page, button, form, and message — is measured
against this checklist before it ships. These rules come from the owner's
standing directives. They are not style preferences; they are acceptance
criteria. A change that breaks one is not done, however well it works
technically.

## The checklist

### 1. Plain language everywhere
- [ ] Every visible word would make sense to a smart person who has never run
      an online shop: no unexplained abbreviations, no developer terms, no
      accounting or logistics jargon standing alone.
- [ ] When a technical term is unavoidable (DPI, SLA, CRM, API), the same
      sentence or the element's tooltip gives its plain meaning immediately —
      e.g. “DPI — how sharp the picture is”.
- [ ] Labels say what the thing *is for the owner* (“Money you owe suppliers”),
      not what the database calls it.

### 2. Every action explains itself
- [ ] Every button, link, icon-button, and interactive control carries a
      `data-tip` tooltip (or is one of the shared components that already adds
      one) saying what happens when you use it — in one or two short sentences.
- [ ] Tooltips state consequences, not just names: not “Delete”, but
      “Delete this saved view. The tickets themselves are not affected.”
- [ ] Disabled controls still explain themselves: wrap them in a tipped
      element (disabled buttons don't fire hover events) and say *why* they
      are disabled and what would unlock them.
- [ ] No control relies on a native `title` attribute alone, and no element
      carries both `title` and `data-tip` (double tooltips).
- [ ] Status badges/pills that use coded words (draft, breached, on_hold…)
      carry a tooltip translating the code into a sentence.

### 3. One obvious next step per screen
- [ ] On any screen, the primary next action is visually obvious — one primary
      button, not three competing ones.
- [ ] Detail pages (an order, a ticket, an invoice) state or show the next
      step for that item's current state (“Push to supplier”, “Answer this
      ticket”), rather than leaving the owner to guess the workflow.
- [ ] Multi-step flows name their steps and show where you are (draft →
      review → approved → published), using the owner's words.

### 4. Never lose the user's work
- [ ] Navigation opens pages as workspace tabs; switching tabs never reloads
      a page or discards a half-typed form.
- [ ] Forms either save drafts automatically, or warn before anything can
      discard typed input. There is no silent data loss anywhere.
- [ ] Save states are visible (“All changes saved” / “Unsaved changes”) and
      truthful.

### 5. Destructive actions confirm and say what will happen
- [ ] Anything that deletes, voids, refunds, unpublishes, revokes, or archives
      asks for confirmation first — and the confirmation states the concrete
      consequence (“The money really goes back. This cannot be undone.”).
- [ ] Nothing irreversible is one careless click away from a common action.
- [ ] Archiving is preferred over deleting where the data has history value;
      if something is deleted, say what happens to the things attached to it.

### 6. Empty states say what to do next
- [ ] No screen ever shows a bare “No data”, “No results”, or an empty table
      with no guidance.
- [ ] Every empty state answers two questions: why is this empty, and what is
      the first action that fills it — with a link or button to that action
      where one exists.

### 7. Errors speak human
- [ ] Every error message says what happened and what to do next, in plain
      words — never a raw status code, exception name, or database message.
- [ ] Errors appear where the action happened (by the button or field), not
      in a distant corner, and they persist until addressed or dismissed.
- [ ] A failed action leaves the screen in a state the owner can retry from —
      typed input is kept, selections are kept.

### 8. Keys and secrets are write-only
- [ ] A saved secret is never displayed again — at most its last four
      characters, so the owner can tell which key is which.
- [ ] Secret inputs are password fields; the UI says, in plain words, that
      the value won't be shown again and what to do if it's lost (create a
      new one at the provider and paste it here).
- [ ] Copy that mentions storage says what actually happens (“stored locked
      away — encrypted”), not vague reassurance.

### 9. Money and risk are never ambiguous
- [ ] Amounts always show currency, and totals distinguish “what came in”
      from “what's left” (revenue ≠ profit) wherever both could be confused.
- [ ] Anything that charges, prints, sends, or publishes for real says so
      before it happens — drafts and previews are labelled as drafts.

### 10. Consistency is a feature
- [ ] New pages reuse the shared components (`ui.tsx` Kpi/StatusBadge, the
      accounting `PageHead`/`Card`, `erp-actions`, `crm/*`, `trust/*`) so
      behaviour, wording, and tooltips stay identical everywhere.
- [ ] New shared actions get their tooltip in the shared component, so every
      page inherits it — never re-implement a common button per page.
- [ ] One word per concept across the whole admin: if it's “Archive” in one
      place, it is not “Remove” or “Hide” elsewhere for the same act.

## How to verify a change against this baseline

1. Open the changed screen. Hover or keyboard-focus every control: does each
   one explain itself (rule 2)?
2. Read every word on the screen aloud. Would each sentence survive being
   read to the owner over the phone (rule 1)?
3. Empty the data (or find a naturally empty state). Does the screen tell
   you what to do next (rule 6)?
4. Break something on purpose — bad input, a failed save. Is the message
   human, local, and recoverable (rule 7)?
5. Start typing in a form, switch tabs, come back. Is your typing intact
   (rule 4)?
6. Find the most destructive control on the screen. Does it confirm, with
   consequences, before acting (rule 5)?

If any answer is no, the work is not finished. File the gap where the work is
tracked — do not ship around it.
