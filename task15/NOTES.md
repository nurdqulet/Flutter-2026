# Practice 15 — Interview Day: notes

Lines marked **TODO (you)** need you, a timer or another person. Fill them
in as you go and commit each one; don't save it all for one final push.

## Level 1 — ninety seconds on GitHub

Done in the repositories:
- `reading-tracker` (Lab 2): a descriptive name, the starter README (two
  screenshots, run lines with USE_FAKES, five-line architecture, test count,
  team table), Decisions, and no keystore in history.
- Releases v1.0.0 and v1.0.1 with the arm64 APK, signed with my upload key:
  https://github.com/nurdqulet/reading-tracker/releases
- Topics `flutter`, `dart`, `provider`, `rest-api`; the repo is public.

**TODO (you):**
- Profile: real name, photo, the bio "Flutter developer · KBTU · 2026".
- Pin `reading-tracker` and `Flutter-2026`.
- Repo description: "Flutter reading tracker: Open Library + MockAPI, offline cache, tests, signed APK".
- Topics: `flutter`, `dart`, `provider`. Make the repo public.
- Contribution graph: the commits are spread over Oct–Dec (practices 7–15),
  not one final push. If a reviewer sees one green square, they conclude
  "did it all the night before".

The 90-second check of my profile (private window, timer): **TODO (you)**
- What I saw:
- What I did not see:

The 90-second check of a classmate's profile, and the three sentences I told them: **TODO (you)**

## Level 2 — CV

Done: `docs/cv.pdf` (one page, built from `docs/cv.html`; text also in
`docs/cv.md`). KBTU, B.Sc. Information Systems, expected 2028. No email on
purpose: the CV is public, contact goes through GitHub.

"What would you ask me first?" **TODO (you)**
- A person who hires developers:
- A person who does not:

## Level 3 — twenty questions

Answers in `INTERVIEW.md`. Pair practice, 10 rounds each, 40 s limit.
Starred: **TODO (you)**, after the practice.

The recording of five answers. Two things to change: **TODO (you)**
1.
2.

## Level 4 — three warm-ups (`warmups/`)

| Warm-up | Run | How far in 20 min | Where I stalled |
|---|---|---|---|
| 1 Counter + ChangeNotifier, two screens | `flutter run -t lib/warmup1/main.dart` | TODO | TODO |
| 2 Fake repo, four states in one switch | `flutter run -t lib/warmup2/main.dart` | TODO | TODO |
| 3 Form, two fields, validator test | `flutter run -t lib/warmup3/main.dart` | TODO | TODO |

The reference solutions are in `warmups/`. Do each warm-up yourself from an
empty `flutter create`, timer on, and commit at minute 20 in whatever state
it is.

What I say at minute eighteen: "The list works with the fake. Next I would
extract the state into a ChangeNotifier and write a test for the failing
case. Want me to start with the test?"

Warm-up 2 timings: first attempt **TODO** min, second attempt (two days
later) **TODO** min, difference **TODO** min.

## Level 5 — stories

In `INTERVIEW.md`: the bug (`604.0` vs `as int?`), the design decision
(repository interface + optional `http.Client`), and what I would change
(check every API with curl before writing Dart). Telling one to the group,
under 90 s: **TODO (you)**.
