# Feature: WhatsApp-active phone numbers (person forms + preview actions)

Status: **Shipped** (engine + Flutter lane; migration
`20261228224600_phone_whatsapp_flags.sql` applied to prod
`zdsmlejcycllgvhsxnot` on 2026-12-28 after owner review). Owner decision
(2026-12-28): Flutter-only lane — no web/ or server UI, matching the
Flutter-replaces-web direction.

## 1. What it does

Each person (customer, consultant) has two phone numbers — `phone1`
(required) and `phone2` (optional). Every phone field in the person form
carries an **inline WhatsApp toggle** (brand glyph inside the input,
green400 when active, neutral600 when not). Marking a number means
"this number has WhatsApp active".

The person **preview screen** kebab menu gains two actions:

- **WhatsApp `<number>`** — only present when a number is flagged;
  opens `https://wa.me/<digits>` (phone1 when flagged, else flagged
  phone2). Label carries the target number so two-number people are
  unambiguous.
- **Call `<phone1>`** — always present; opens `tel:<phone1>`.

## 2. Data model

- Engine: `phone1HasWhatsapp` / `phone2HasWhatsapp` booleans (default
  false) on `Customer`, `CustomerDraft`, `Consultant`,
  `ConsultantDraft` — additive, so every existing call site compiles
  unchanged (server verified green).
- Validation rule (engine): `phone2HasWhatsapp` requires a non-empty
  `phone2`; the form toggle refuses to flag an empty phone 2 as well.
- Supabase migration `20261228224600_phone_whatsapp_flags.sql`: four
  `boolean not null default false` columns (two tables × two flags).
  Additive, reversible, no data modified. **Applied only after owner
  review** (standing rule).
- App mappers read the columns null-safely (`as bool? ?? false`) so the
  app works before and after the migration.

## 3. UI

- `WhatsappToggle` (`app/lib/widgets/whatsapp_toggle.dart`): suffix icon
  button inside the phone input; `AppFormField`/`darkInputDecoration`
  gained an optional `suffixIcon`.
- `PersonFormController` holds the two flags + `toggleWhatsapp(which)`;
  both form pages pass them into drafts and `loadPerson`.
- `KebabMenu` gained additive `extraItems` / `onExtraSelected` and a
  public `menuItem` builder (labels ellipsize — the test font renders
  every glyph full-width, so fixed Rows overflow).
- `app/lib/utils/contact_actions.dart`: URI builders, target selection,
  menu items, and selection handling shared by both preview pages.

## 4. Dependencies

`url_launcher` (wa.me / tel: links) and `font_awesome_flutter` (brand
glyph). Active tint uses the existing `AppColors.green400` token — no
new hardcoded colors (AGENTS.md Rule 15).
