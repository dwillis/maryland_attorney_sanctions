# Data Dictionary

This document describes the data structure and fields used in the Maryland Attorney Sanctions dataset.

## File Structure

### Individual Year Files
- **Location**: `data/processed/sanctionsfyXX.json`
- **Naming**: `sanctionsfy17.json` through `sanctionsfy26.json`
- **Coverage**: Fiscal year data (e.g., FY2017 = July 2016 - June 2017)

### Combined File
- **Location**: `data/processed/all_sanctions_combined.json`
- **Content**: All sanctions from FY2017 onward combined; each record gains a `fiscal_year` field derived from its source file, and missing optional fields are normalized to empty strings

## JSON Structure

Each file contains an `items` array with individual sanction records:

```json
{
  "items": [
    {
      "name": "string",
      "action": "string",
      "date": "YYYY-MM-DD",
      "effective_date": "YYYY-MM-DD or empty string",
      "reciprocal": "string or empty string",
      "reason": "string"
    }
  ]
}
```

Records in the combined file additionally include `"fiscal_year": number` (e.g. `2017`).

## Field Definitions

### `name` (string, required)
The full legal name of the attorney receiving the sanction.

**Format**: Last name, First name Middle name/initial
- Example: `"ANDERSON, Gary Michael"`
- Example: `"BYRD, Charles Grant, Jr."`

**Notes**: 
- May include suffixes (Jr., III, etc.)
- May include "aka" for alternate names

### `action` (string, required)
The type of disciplinary action imposed.

**Canonical Form**: `<Base>[ by Consent][ (duration/detail)][ (reciprocal)]`

**Base Values**:
- `"Disbarred"` - Permanent removal from practice
- `"Indefinite Suspension"` - Suspension with no specific end date
- `"Suspension"` - Fixed-term suspension; duration in parentheses
- `"Interim Suspension"` - Temporary emergency suspension
- `"Temporary Suspension"` - Temporary suspension
- `"Reprimand"` - Formal censure by the court
- `"Commission Reprimand"` - Reprimand by the Grievance Commission
- `"Reprimand by the Court"` - Court-issued reprimand
- `"Inactive Status"` - Transfer to inactive status
- `"Resignation"` - Resignation from the bar

**Qualifiers**:
- `" by Consent"` follows the base when the action was consensual, e.g. `"Disbarred by Consent"`
- Duration and stay details go in parentheses with numeric units, e.g. `"Suspension by Consent (60 days)"`, `"Suspension (6 months)"`, `"Suspension (30 days, stayed in favor of one year probation)"`
- `"(reciprocal)"` may appear as a trailing qualifier; the originating jurisdiction is in the `reciprocal` field

### `date` (string, required)
The date the sanction was imposed or announced.

**Format**: `YYYY-MM-DD` (ISO 8601 date format)
- Example: `"2017-04-03"`

**Notes**: 
- Always required
- Must be a valid date
- Represents official action date

### `effective_date` (string, required)
The date when the sanction takes effect, if different from the action date.

**Format**: `YYYY-MM-DD` or empty string `""`
- Example: `"2017-03-18"` (when specified)
- Example: `""` (when not specified or same as date)

**Notes**: 
- Often empty if effective immediately
- May be a future date allowing time to wind down practice

### `reciprocal` (string, required)
The jurisdiction that originally imposed the sanction, if this is a reciprocal action.

**Format**: Free text string or empty string `""`

**Common Values**:
- `"District of Columbia"`
- `"Virginia"`
- `"New Jersey"`
- `"United States Court of Appeals (Fourth Circuit)"`
- `"United States Patent and Trademark Office"`
- `""` (empty for Maryland-originated actions)

**Notes**: 
- Empty string indicates Maryland action
- May list multiple jurisdictions
- Indicates Maryland is recognizing another jurisdiction's discipline

### `reason` (string, required)
Description of the misconduct that led to the sanction.

**Format**: Free text paragraph describing violations

**Common Themes**:
- Client fund misappropriation
- Trust account violations
- Failure to communicate with clients
- Failure to represent clients competently/diligently
- Criminal convictions
- Dishonesty/fraud/misrepresentation
- Failure to respond to Bar Counsel
- Unauthorized practice of law

**Example**:
```
"Failing to represent client competently and diligently; failing to 
communicate; charging unreasonable fee; failing to safe-keep client 
funds in trust; failing to maintain accurate trust records; commingling 
and improper use of trust account."
```

**Notes**: 
- May be quite detailed
- Often lists multiple violations
- Uses legal terminology

### `fiscal_year` (number, combined file only)
The Maryland fiscal year of the source report the record came from.

**Format**: Four-digit number
- Example: `2017` (covers July 2016 - June 2017)

**Notes**:
- Added by `scripts/combine_json.sh` from the source filename
- Occasionally differs from the fiscal year implied by `date`, because the Commission sometimes includes an action in an adjacent year's report

## Data Quality Notes

1. **Empty Fields**: Empty strings (`""`) are used instead of `null` for missing optional data
2. **Date Consistency**: All dates follow YYYY-MM-DD format
3. **Name Variations**: Some attorneys appear multiple times (e.g., continuation of previous suspensions)
4. **Reciprocal Actions**: Check the `reciprocal` field to distinguish Maryland-originated vs. reciprocal actions

## Usage Examples

### Count sanctions by type
```bash
jq '[.items[].action] | group_by(.) | map({action: .[0], count: length})' \
  data/processed/all_sanctions_combined.json
```

### Find all disbarments
```bash
jq '.items[] | select(.action | contains("Disbarred"))' \
  data/processed/all_sanctions_combined.json
```

### List reciprocal actions
```bash
jq '.items[] | select(.reciprocal != "") | {name, reciprocal}' \
  data/processed/all_sanctions_combined.json
```

### Count sanctions by fiscal year
```bash
jq '[.items[].fiscal_year] | group_by(.) | map({fiscal_year: .[0], count: length})' \
  data/processed/all_sanctions_combined.json
```
