# custom-resume

A spec-driven resume builder. You maintain **one master resume spec** with all of
your experience, and generate a **tailored resume per job description**.

## How it works

```
resume/master.yaml  ─┐
                     ├─▶  tailor  ─▶  selection  ─▶  render  ─▶  output/<job>.pdf
jobs/<job>.md       ─┘
```

1. **Master spec** (`resume/master.yaml`): the superset of everything you could
   put on a resume: multiple summary variants, more bullets per role than will
   fit, projects, and skills. Each item has a unique `id` and `tags`.
2. **Job description** (`jobs/<job>.md`): paste the posting as plain text.
3. **Tailor**: picks the summary, bullets, and skills that best match the job,
   and orders them. Output is a selection of ids from the master spec, so the
   result stays traceable to your own words.
4. **Render**: compiles a [Typst](https://typst.app/docs) template in
   `templates/` with the selection to produce the final PDF.

## Layout

| Path | Purpose |
| --- | --- |
| `resume/master.example.yaml` | Example master spec; copy to `resume/master.yaml` |
| `jobs/` | Job descriptions, one file per posting |
| `templates/<name>/` | Typst templates: `resume.typ` plus `mock.yaml` sample content |
| `fonts/` | Vendored fonts (SIL OFL) used by the templates |
| `src/custom_resume/schema.py` | Pydantic schema for the master spec |
| `src/custom_resume/context.py` | Maps a master spec to the data a template renders |
| `src/custom_resume/render.py` | Compiles a template to PDF with Typst |
| `src/custom_resume/cli.py` | `resume` CLI entry point |
| `output/` | Generated resumes (gitignored) |

## Setup

```sh
uv venv && source .venv/bin/activate
uv pip install -e '.[dev]'
cp resume/master.example.yaml resume/master.yaml
```

Personal resumes live in `resume/` as `<role>-<date>.resume.yaml`, for example
`software-engineer-2026-09.resume.yaml`. They use the master spec schema and are
gitignored, so your contact details stay local:

```sh
resume validate resume/software-engineer-2026-09.resume.yaml
```

Their experience and personal projects come from `resume/work-experience.yaml`,
a bank of every role, project and bullet worth keeping, alternative wordings
included. It holds no contact details, so it is committed. A personalized resume
copies in the roles and projects it needs and only the bullets that fit the
posting; new or reworded bullets go into the bank first.

## Usage

```sh
resume validate resume/master.yaml   # check the spec against the schema
resume preview templates/two-column  # render a template with its mock data -> output/two-column.pdf
resume preview --data resume/software-engineer-2026-09.resume.yaml  # render a master spec -> output/software-engineer-2026-09.pdf
```

## Templates

Templates are written in Typst and compiled to PDF through the `typst` Python
package, which bundles the compiler, so nothing else needs installing. A
template gets its data as JSON in `sys.inputs.data`. Compiled on its own, it
falls back to its `mock.yaml`, which is handy while editing the design. This
needs the [Typst CLI](https://github.com/typst/typst):

```sh
typst watch templates/two-column/resume.typ --font-path fonts --ignore-system-fonts
```

- **two-column**: blue 25% sidebar (contact, keyword groups, education) and a
  main column with any number of sections. Flows onto extra pages as needed.
- **personalized-three-column**: single page on one cream background, for a
  resume tailored to one application. A full-width top section holds the name,
  headline and summary. Below it, three columns: skills and education; a gold
  experience timeline with a bullet or so per role; and contact and interests.
  Under the columns, full-width rows show the spec's `projects` (as "Personal
  project(s)") and its `personalized` note (as a blue-bordered "Why I'm a fit"
  panel, a paragraph or a list of points), when present. Any company from the
  experience list mentioned in the summary or the points is set in bold blue.
  An optional `disclaimer` sits on one line in the bottom margin.

  ```sh
  resume preview templates/personalized-three-column --data resume/<role>-<date>.resume.yaml
  ```

- **red-white-blue**: single page in red, white and blue, for Hong Kong, with
  blue leading and red as an accent only. A full-bleed split header holds the
  name, headline and subheadline on royal blue and the contact details on red,
  over the rail. Under the summary, two columns: the experience timeline (red
  rings on a blue line) and personal projects, and a right rail with skills,
  education and interests. The `personalized` note follows as a plain "Why I'm
  a fit" section. Section titles are blue with a red bar on their left, and
  companies mentioned in the summary or the points are set in bold blue. Red is
  never used for text.

  | Colour | Hex | Role |
  | --- | --- | --- |
  | Blue | `#3063ba` | Name block, section titles, timeline line, companies |
  | Red | `#b63831` | Contact block, title bars, timeline rings |
  | White | `#ffffff` | Page, text on the header |
  | Near-black | `#252525` | Body text |
  | Grey | `#5c5c5c` | Dates, labels, subheadings (`#999999` darkened for contrast) |

  ```sh
  resume preview templates/red-white-blue --data resume/<role>-<date>.resume.yaml
  ```

All three are built to stay ATS-parseable: name first in reading order, plain-text
contact labels, no icons, skill bars or images, tight letter-spacing, and
ligatures, hyphenation and kerning off.

## Roadmap

- [x] Master spec schema + validation
- [ ] `resume tailor jobs/<job>.md`: select and order items per job description
- [x] Two-column Typst template + `resume preview` (PDF)
- [ ] `resume render`: fill a template from a tailored selection
