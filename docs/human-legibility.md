# Human Legibility

These are the rules that keep this code easy to read, so that everything works for humans. Code is read
many more times than it is written: when two versions do the same, the one a new person understands
sooner wins. The rules apply to every change, whether a person or an agent writes it.

## 1. Names

- A name says what the thing is or does: `next_group_button`, not `btn2`.
- No cryptic abbreviations. A single letter is fine only in a very short scope or for the established
  names of this repository: `s` is the state, `v` is the view, `i` is a position.
- A function is named after its result or its action: `similar_pairs`, `store_groups`.
- No magic values. A number or text with a meaning is a constant with a name, and with its unit when it
  has one: `SETTLE_MS`, `MAX_DIRECTORIES`.

## 2. Structure and flow

- A function does one thing. If it needs section titles inside, each section is a function.
- A function has 60 lines at most. The only exceptions are flat lists with one entry per line, such as
  the messages in `src/ui/update/update.blood` or the workers in `src/main.blood`.
- Unusual cases leave early (`let .Some(x) = … else { return }`), so the normal path is not nested.
- The main function tells the story and the details are in the functions below it. Each SQL statement that
  changes data and belongs to a longer operation has its own function, named after its purpose:

  ```
  fn write_state(…) {
      let previous = get_state(mut db, target.photo_id)?
      update_photo_edits(mut db, target)?
      if sidecar_is_outdated(previous, target) { queue_sidecar_write(mut db, target.photo_id)? }
      verify_written_state(mut db, target)?
  }
  ```
- A condition that has to be worked out becomes a function or a variable that asks the question:
  `sidecar_is_outdated`, `rating_changed`.
- A rule lives in one place. It is not written once in the code and again in the SQL.
- Values that travel together are a `struct`. A state is never a set of loose variables in a loop.
- Nothing is written twice. Before writing a helper, look for it with `blood map --sig`.
- No abstraction for a single use, unless it gives a name to a step.

## 3. Format

- Four spaces of indentation. Lines are 120 columns wide as a goal and 140 at most.
- A signature stays on one line when it fits; otherwise each parameter has its own line.
- SQL is written in several lines, with one column per line in long updates.
- A blank line separates steps, not every statement.
- Blood 0.0.26 has no formatter, so `tests/architecture_tests.blood` checks the maximum line and function
  length, and `blood lint` checks the rest.

## 4. The language as intended

- Use what Blood already has: `match` over enums, `?` and `fails` for errors, `defer` for closing,
  comprehensions for simple lists.
- An `enum` with names, not a number or a text with a hidden meaning.
- Types are explicit in every signature, and `needs` shows what a function asks of the system.
- An error is handled or passed on. If it is ignored on purpose, a comment says why.

## 5. Comments

- A comment explains the **why**: a decision, a limit of the system, a case that is easy to miss.
- It does not repeat **what** the code says. If the code needs that, improve the names.
- Every file starts with one or two sentences about its responsibility.
- Comments and documentation change together with the code they describe.

## Before you finish

1. Could a new person say what each function does from its name and signature?
2. Is there a function to split, a value to name or a repetition to remove?
3. Do `blood check`, `blood lint` and `blood test --release` pass?
