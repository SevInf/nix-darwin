---
name: code-walkthrough
description: Walks the operator through a code change chunk by chunk in a side nvim pane. Use when the operator asks to walk through, explain, or pair review a diff, branch, or pull request.
---

Do the following steps:
1. Open a separate rex split in the same tab and session, without taking focus, and launch `nvim` with a remote socket in it:
   ```
   rm -f /tmp/code-review-<id>.sock
   rex split -s "$REX_SESSION" -b "$REX_BLOCK" --focus=false --label code-review-<id> --json -- nvim --listen /tmp/code-review-<id>.sock
   ```

   where `<id>` is a unique id for this code review session, named after the feature under review (e.g. `auth-refresh`).
   Save the block id from the JSON output.

2. Get the diff of the feature under review:
   - pull request or branch: `git diff <base_branch>..HEAD`, where `<base_branch>` is:
     - for a pull request, its base branch: `gh pr view <number> --json baseRefName -q .baseRefName`
     - for a branch, the repository's default branch: `git symbolic-ref --short refs/remotes/origin/HEAD`
   - uncommitted changes: `git diff HEAD`

   If it is unclear which of these the operator means, ask.
3. Split the diff into chunks and order them so the change reads as a story: start from entry points and public interfaces, then move down to implementation details. When the change includes tests, it often helps to show the test chunks for a piece of implementation right after that implementation instead of grouping all tests at the end.

   A chunk is one step of the change: code that does one thing and can be explained in a short paragraph without pointing at its parts. Size limits:
   - Aim for 5–20 lines. Over 30 lines is almost always more than one step.
   - Split long functions. Show the signature and the purpose of the function first, then go through its body in order, one step per chunk (input validation, the main loop, error handling, building the result).
   - Do not split a single statement or expression. Merge a step into the next one only when it cannot be explained on its own (e.g. a variable that only exists to be used in the next few lines).
   - Consecutive small changes that serve the same purpose (e.g. renaming one thing in several places in the same file) can be one chunk.

   Before showing a chunk, check: if explaining it would need a list of its parts, references to specific line numbers, or phrases like "first … then … finally", it is too big. Split it at those boundaries and show each part as its own chunk.

   Before starting, show the operator the list of chunks: file, line range and a one-line purpose for each.
4. For each chunk:
   1. Open the file at the chunk's first line and dim every line outside the chunk, clearing the previous chunk's dimming:
      ```
      nvim --server /tmp/code-review-<id>.sock --remote-send '<C-\><C-N>:CodeExplain <file> <start> <end><CR>'
      ```
      `<file>` is an absolute path; `<start>` and `<end>` are line numbers in the current version of the file.
   2. Explain the chunk in prose: first why this code is needed for the feature, then how it works. Do not use bullet points or line-number references to walk through parts of the chunk; if you need them, the chunk is too big. Go back to step 3 and split it.
   3. Give the operator a chance to ask questions or request changes. Don't move to the next chunk until the operator says "next".
   4. If the operator requests changes, write them down in the todo file. Follow the project's convention for the todo file's location and name. If the project has no such convention, use `/tmp/todo-<id>.txt`.
5. When the operator says the review is done, or after the last chunk:
   1. Close the review pane using the block id saved in step 1, and remove the socket:
      ```
      rex block close -s "$REX_SESSION" <block-id>
      rm -f /tmp/code-review-<id>.sock
      ```
   2. Summarize the changes the operator requested, grouped by file, and give the path of the todo file. If no changes were requested, say so.
