# Rubric Normalization Audit

Compute weighted rubric results while keeping ungraded assignments distinct from scores of zero.

![Sample run from Rubric Normalization Audit](docs/demo.webp)

## Run

Install PowerShell 7 or newer. Run these commands from the repository root.

```sh
pwsh -NoProfile -File app.ps1 sample.json
```

Replace `sample.json` with a JSON file following the same structure. The app prints a JSON report to standard output.

List each score as [earned points, possible points]. Use null for an ungraded score. Earned points are divided by graded possible points within each category. Only categories with graded work contribute to the reported current percentage.

## Verify

Run `python check.py` with Python 3.11 or newer after the build step when applicable. The check verifies the bundled scenario and confirms that an invalid input returns an error.

## Report field `pendingAssignments`

Count of assignments with null earned points. Zero scores remain graded. Weights and point values must be JSON numbers.

Supply a single JSON object. A surrounding array is rejected even if it contains just one object.
