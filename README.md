# Test Project — Pandoc + Eisvogel => PDF Documentation

This repository demonstrates building PDF documentation from Markdown using Pandoc and the `eisvogel` LaTeX template.

**Project Structure**

- **Docs**: [docs/](docs/) — Markdown source files (e.g., [docs/01-introduction.md](docs/01-introduction.md)).
- **Templates**: [templates/eisvogel.latex](templates/eisvogel.latex) — LaTeX template used by Pandoc.
- **Scripts**: [scripts/build-documentation.ps1](scripts/build-documentation.ps1) — Build script to produce PDF output.
- **Output**: [output/](output/) — Generated PDFs and build artifacts.

**Prerequisites**

- Install `pandoc` (recommended latest stable release).
- Install a TeX distribution (e.g., TeX Live, MiKTeX) with required packages.

**Build**
Run the included PowerShell script from the repository root to generate the PDF:

```powershell
.\scripts\build-documentation.ps1
```

**Notes**

- Edit Markdown files in [docs/](docs/) and adjust metadata in `metadata.yaml` as needed.
- The `templates/eisvogel.latex` file contains the styling for the produced PDF.
