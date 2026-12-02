# sql_csc343_a3
# Recording Studio Database

A relational database for a recording company that owns studios across North America, built as a university database course project (CSC343, University of Toronto). It covers the full workflow: ER modelling, a PostgreSQL schema, synthetic data and analytical queries.

**Authors:** Charlotte Wong, Angeline How

## The domain

- Studios are booked for recording **sessions**. No two sessions at one studio can start at the same date and time.
- Each session has **1 to 3 sound engineers** and **at least one performer**, who can be an individual, a member of a featured band, or both.
- A session can produce **recording segments**, which are used on **tracks**, which appear on **albums**. An album has at least two tracks, and a track is on at least one album.
- Each studio has a **manager history**, recorded by start dates. Engineers can hold **certifications**.

## Files

| File | Description |
|---|---|
| `ER.pdf` | Entity-relationship diagram (9 entity sets, 11 relationship sets) |
| `schema.ddl` | PostgreSQL schema (`recording`), with comments on unenforced rules |
| `data.sql` | Synthetic data, generated with `generate_series` |
| `q1.sql` | Revenue and recorded audio per studio |
| `q2.sql` | Well-travelled bands and their average session fee |
| `q3.sql` | Performers who often land above-average-fee sessions |
| `slides.pdf` | Presentation slides |

## Running it

Requires PostgreSQL.

```bash
psql -d <your_database> -f schema.ddl -f data.sql
psql -d <your_database> -f q1.sql
psql -d <your_database> -f q2.sql
psql -d <your_database> -f q3.sql
```

`schema.ddl` drops and recreates the `recording` schema, so it's safe to re-import.

## Sample data

12 studios (2 with no sessions), 80 people, 60 sessions that run past midnight, 20 bands, about 118 recording segments, 30 tracks and 10 albums.

## Queries

1. **Studio output:** for each studio, the number of sessions, total fees and total recorded seconds, including studios with no sessions (outer join, view). Returns 12 rows.
2. **Well-travelled bands:** bands with at least 3 sessions across at least 2 studios, with their average fee (`HAVING`). Returns 12 rows.
3. **Above-average performers:** for each individually booked performer, the number of sessions with a fee above that studio's average, and their highest such fee (subquery). Returns 54 rows.

## Design decisions

- **Management terms are entities.** A "manages" relationship with a start date can't record someone returning to manage the same studio, so each term has its own ID (`Management`), with `unique (studioID, startDate)`. No end date is stored, since a term ends when the next one starts, which avoids redundancy and gaps.
- **One `Person` table for all roles.** Performers, engineers and managers are shown through relationships (`Perform`, `AssignedTo`, `Management`), so contact details are stored once.
- **Derived data is not stored.** Who played on each segment follows from `Perform`, `Features`, `MemberOf` and `RecordingSegment`, so there is no `PlaysOn` table.
- **Single integer keys** everywhere, with `not null` on every column.

## Rules the schema can't enforce

These are documented as comments in `schema.ddl`, because enforcing them needs triggers, assertions or circular foreign keys:

- Each session has 1 to 3 engineers.
- Only engineers hold certifications.
- Each session has at least one performer (individual or via a band).
- Every band has a member; every studio has a manager.
- Every track is on an album, and every album has at least two tracks.

## What I learned

A diagram and a schema can't enforce every domain rule. Good design means enforcing what you can with keys, foreign keys and constraints, and clearly documenting the rest.
