# Human Legibility

These rules make this code easy to read, so that everything works for humans. People read code many more times than they
write it. When two versions do the same work, use the version that a new person understands sooner. The rules apply to
each change, from a person or from an agent.

## 1. Names

- A name tells what the thing is or does: `next_group_button`, not `btn2`.
- Do not use cryptic abbreviations. Use a single letter only in a very short scope or for the established names of this
  repository: `s` is the state, `v` is the view, `i` is a position.
- The name of a function comes from its result or its action: `similar_pairs`, `store_groups`.
- Do not use magic values. A number or a text with a meaning is a constant with a name. If it has a unit, the name
  includes the unit: `SETTLE_MS`, `MAX_DIRECTORIES`.

## 2. Structure and flow

- A function does one thing. If section titles are necessary in a function, make each section a function.
- A function has a maximum of 60 lines. The only exceptions are flat lists with one entry in each line. Two examples are
  the messages in `src/ui/update/update.blood` and the workers in `src/main.blood`.
- Unusual cases leave early (`let .Some(x) = … else { return }`). Thus the normal path is not nested.
- The main function gives the sequence, and the details are in the functions below it. Some SQL statements change data
  and are part of a longer operation. Each of these statements has its own function, with a name that tells its purpose:

  ```
  fn write_state(…) {
      let previous = get_state(mut db, target.photo_id)?
      update_photo_edits(mut db, target)?
      if sidecar_is_outdated(previous, target) { queue_sidecar_write(mut db, target.photo_id)? }
      verify_written_state(mut db, target)?
  }
  ```
- If a condition must be calculated, make it a function or a variable that asks the question: `sidecar_is_outdated`,
  `rating_changed`.
- A rule is in one place. Do not write it once in the code and again in the SQL.
- Values that travel together are a `struct`. A state is never a set of loose variables in a loop.
- Write nothing two times. Before you write a helper, look for it with `blood map --sig`.
- Do not make an abstraction for a single use, unless it gives a name to a step.

## 3. Format

- The indentation is four spaces. The target width of a line is 120 columns, and the maximum is 140.
- If a signature fits, write it on one line. If it does not fit, write each parameter on its own line.
- Write SQL in more than one line, with one column in each line in long updates.
- A blank line separates steps, not all the statements.
- Blood 0.0.29 has no formatter. Thus `tests/architecture_tests.blood` does a check of the maximum length of lines and
  functions, and `blood lint` does a check of the other rules.

## 4. The language as intended

- Use the functions that Blood has: `match` for enums, `?` and `fails` for errors, `defer` to close, comprehensions for
  simple lists.
- Use an `enum` with names, not a number or a text with a hidden meaning.
- Types are explicit in each signature, and `needs` shows what a function asks of the system.
- Handle an error or send it to the caller. If you ignore it intentionally, write the reason in a comment.

## 5. Comments

- Write all comments with the rules of [`docs/language.md`](language.md).
- A comment gives the **why**: a decision, a limit of the system, a case that is easy to miss.
- It does not repeat **what** the code tells. If the code is not clear without that, improve the names.
- Each file starts with one or two sentences about its responsibility.
- Change comments and documentation together with the code that they describe.

## Before you finish

1. Can a new person tell what each function does from its name and signature?
2. Is there a function to divide, a value to name or a repetition to remove?
3. Do `blood check`, `blood lint` and `blood test --release` pass?
