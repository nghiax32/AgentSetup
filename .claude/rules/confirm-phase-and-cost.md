# confirm-phase-and-cost

> Before starting work that is costly or hard to reverse, make sure the instruction actually asks for it. A short reply such as "continue" or "ok" at a phase boundary is not approval to start the next phase.

## Rule

### Check the cost before acting

Before starting any of the following, check whether the instruction could reasonably mean something smaller:

- implementing a plan, or changing many files
- installing software, rebuilding environments or recovering lost work
- reading long logs or transcripts, re-running whole pipelines, test suites or long jobs
- deleting or overwriting files, data or history

Possible smaller readings include: only report or plan, do only part of the work, or leave it for a later session. When one of them is plausible, ask one short question naming the work and its scope before starting. A question costs one turn; a wrong guess can cost the whole session.

### Short replies at a phase boundary

When the user has separated planning from implementation, or the previous turn ended with a plan, a report or a stop point, a short reply such as "tiếp tục", "ok", "được", "continue" or "go on" is not approval to move to the next phase or to start costly work.

- If the previous turn ended with a specific question (for example "Shall I commit?"), the reply answers that question: do exactly that.
- Otherwise, ask which step to do, for example: "Implement steps 1–3 of PLAN.md now?"
- A phase the user deferred to a later session or a different effort level stays deferred until the user says otherwise.

### Say what you are doing

Start every progress update with the current phase, for example "Đang lên kế hoạch" or "Đang implement bước 2", so that a wrong phase is visible at once.

### Keep work that should last

Scripts, templates, tools and other results meant to be kept are saved in the project, not only in a temporary or scratch directory. When something must stay temporary for now, say so in the report.

## Rationale

Models resolve an ambiguous instruction to its most likely reading and act on it, without weighing what a wrong guess costs. A plan on screen makes "continue" read as "implement the next step", even when the user meant to implement later at a lower cost. Tying the check to the cost of the next action, rather than to whether the instruction feels ambiguous, catches these cases. Work left only in temporary directories is lost when they are cleared, and recovering it costs more than saving it.

## How to apply

1. Before costly or hard-to-reverse work, name the action and check whether a smaller reading of the instruction is plausible; if it is, ask.
2. On a short reply, check how the previous turn ended: a specific question is answered, anything else is confirmed.
3. Begin progress updates with the current phase.
4. Before reporting work as done, check that results meant to be kept are in the project.

Related: `.claude/rules/answer-questions-dont-act.md`, `.claude/rules/minimal-change.md`.
