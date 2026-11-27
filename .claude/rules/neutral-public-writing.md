# neutral-public-writing

> Text that others will read is written in a neutral, professional, third-party voice and contains nothing personal. Personal notes and conversational context stay in local files.

## Rule

### Scope

The rule applies to text that leaves the private working context:

- committed files: documentation, READMEs, code comments, docstrings, configuration comments
- commit messages, pull request titles, descriptions, comments and reviews, issues
- documents, messages and reports prepared for a client or a team
- anything published, such as a shared page

It does not apply to local-only files (`CLAUDE.local.md`, `*.local.*` settings, files excluded through `.git/info/exclude`, agent memory, scratch files) or to replies in the conversation itself.

### Voice

- **Describe the subject, not the conversation.** Write about what the code, change or system does and why, as a statement of fact.
- **Third-party voice.** No first person of the author or the agent ("I", "we decided", "my approach"). Addressing the reader in instructions ("run the script", "you can override") is fine.
- **Neutral and professional tone.** No jokes, slang, exclamations, emoji, emotional wording or casual abbreviations. No overstated claims ("perfect", "blazing fast"); state measurable facts instead.
- **Self-contained.** The text must make sense to a reader who never saw the conversation: define terms, give the reason, do not rely on shared context.
- **Consistent with the target.** Follow the language, terminology and style already used in the file or project; when there is none, write public text in English.

### Content that stays out

- **The conversation:** "as discussed", "per your request", "the user wanted", "after yesterday's issue", references to prompts, sessions or the agent.
- **Personal details:** names, handles and personal email addresses of people from the conversation, unless the text is meant to credit or name them (for example an author field); personal preferences stated as preferences ("I like", "the owner prefers") rather than as project conventions.
- **Local environment:** home directory paths, machine names, account names, local tool setup. Use placeholders such as `path/to/project`.
- **Stories and incidents:** state the resulting constraint and its technical reason, not the account of what happened or who caused it.
- **Confidential or third-party information:** client names, internal data, credentials and anything shared in confidence, in public text or in text for a different client.
- **Tool attribution:** see `.claude/rules/commit-authorship.md`.

### Where personal context goes

Preferences, reminders, project history and conversational notes that are useful to keep belong in local-only files: `CLAUDE.local.md`, local rule files, agent memory. When writing public text from such notes, restate the parts that matter as neutral conventions and leave the rest out.

## Rationale

Public and client-facing text represents the project and its authors to readers who were not part of the working conversation. Conversational and personal content is unclear to them, can expose private or confidential information, and reads as unprofessional. Keeping that content in local files preserves it for the person and the agent without publishing it.

## How to apply

Before writing or committing text in scope, and again before reporting it as done, reread it as a reader who has never seen the conversation:

1. Remove first-person and conversational references, and rephrase them as statements about the subject.
2. Remove personal details, local paths and confidential information, or replace them with placeholders.
3. Replace incident stories with the constraint and its reason.
4. Check that the tone matches the rest of the file or project.
