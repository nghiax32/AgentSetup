# AgentSetup

**English** | [Tiếng Việt](#tiếng-việt)

A reusable [Claude Code](https://claude.com/claude-code) setup: project rules, hooks and a status line that make the agent predictable to work with. Copy it into a project to get the same behaviour everywhere.

## Why

Out of the box, a coding agent tends to act on questions, commit and push without being asked, stage unrelated files, make improvements nobody requested, and report what it believes happened rather than what did. This setup turns those preferences into explicit rules that the agent reads before it acts, and adds hooks so that rule changes take effect in a running session without a restart.

## Layout

| Path | Contents | Use for |
|---|---|---|
| `CLAUDE.md`, `.claude/` | The common setup: rules, context hook and status line | Every project, including personal ones |
| `user/` | User-level Claude Code settings that everyone should apply, and the script that applies them | Once per machine |
| `optional/` | Add-ons you install only when needed, each with its own installer and README stating its scope | See below |

## What's included

### Rules (`.claude/rules/`)

One rule per file, listed in `CLAUDE.md` so the agent knows which to read for a given task.

| Rule | Summary |
|---|---|
| `answer-questions-dont-act.md` | A question gets an answer, not a change. Act only on an explicit instruction, and only as far as requested |
| `commit-pr-only-when-asked.md` | Commit, push and PR operations only on a specific request, one step at a time. Stage files by path; never commit `.gitignore` unless asked |
| `commit-authorship.md` | Commits are authored by the person accountable for the change; commit messages and PR text carry no tool-generated trailers or footers |
| `commit-pr-report-table.md` | Verify the real git and GitHub state before reporting a commit or PR, and report it as a fixed table |
| `minimal-change.md` | Change only what the request needs and review the diff before reporting; report defects and improvements found outside the request instead of fixing them |
| `neutral-public-writing.md` | Text that others will read (committed docs, comments, commit and PR text, client documents) uses a neutral, professional third-party voice with nothing personal; personal context stays in local files |
| `confirm-phase-and-cost.md` | Before costly or hard-to-reverse work, confirm the instruction asks for it; a short reply such as "continue" at a phase boundary is not approval to start the next phase |

### Hooks (`.claude/hooks/`)

- `inject-changed-context.sh` (`UserPromptSubmit`): when `CLAUDE.md`, a rule or a skill changes during a session, injects the new content into the next prompt so the agent follows the current version.

### Status line (`.claude/statusline.sh`)

Shows the model, its effort level and the Claude.ai plan usage:

```
Opus 4.8 (medium) · Session 42% (resets in 1h23m, 15:10) · Week 18% (resets in 3d4h, Mon 09:00)
```

### User-level settings (`user/`)

Some settings belong in `~/.claude/settings.json`, so that they apply to every project on the machine, including repositories without this setup. They are kept in `user/settings.json`:

| Setting | Effect |
|---|---|
| `"attribution": {"commit": "", "pr": ""}` | Claude Code stops adding its default attribution to commit messages and pull request descriptions, so the agent no longer receives instructions that contradict `commit-authorship.md` |
| `hooks.PreToolUse` → `user/hooks/guard-destructive.sh` | Blocks Bash commands that can destroy data outside the intended scope (recursive `rm` on root, home, parent, wildcard or variable targets; disk overwrites; force push without `--force-with-lease`) and asks for confirmation on other destructive commands (`git reset --hard`, `git clean`, database drops and deletes, `kubectl delete`, `find -delete`). Regex-based: it catches common accidents, not deliberate evasion |
| `permissions.deny` | Stops the Read tool from opening SSH and GPG keys, `.env` files and the Notion MCP session file |

Apply them once per machine, and again after changing `user/settings.json`:

```bash
user/apply.sh
```

The script deep-merges `user/settings.json` into `~/.claude/settings.json`, keeps every other setting, and writes a timestamped backup before changing anything. It also copies the hooks in `user/hooks/` to `~/.claude/hooks/`. It takes effect in running sessions.

## Optional add-ons (`optional/`)

| Add-on | Scope | What it does |
|---|---|---|
| [`client-context/`](optional/client-context/README.md) | One project | Records client messages verbatim in dated logs, keeps a cited summary of the current project state, and makes the agent re-check it before any client-facing output |
| [`notion-mcp/`](optional/notion-mcp/README.md) | The whole machine | Installs a Notion MCP server from its zip and registers it at user scope, so every project can read Notion pages |

## Usage

Requirements: `bash`, `jq` and `sha256sum`.

### As a standalone project

Clone the repository and open it with Claude Code. The settings in `.claude/settings.json` register the hooks and status line.

### In another repository

Copy the files. To keep them out of that repository's history, use the local variants that Claude Code also reads:

```bash
SRC=path/to/AgentSetup
DST=path/to/project

mkdir -p "$DST/.claude"
cp -a "$SRC/.claude/rules" "$SRC/.claude/hooks" "$SRC/.claude/statusline.sh" "$DST/.claude/"
cp -a "$SRC/.claude/settings.json" "$DST/.claude/settings.local.json"
cp -a "$SRC/CLAUDE.md" "$DST/CLAUDE.local.md"
```

Then make sure the copied files are ignored, for example in `.git/info/exclude`:

```
.claude/rules/
.claude/hooks/
.claude/statusline.sh
.claude/settings.local.json
.claude/.context-cache/
CLAUDE.local.md
```

If the project already has its own `CLAUDE.md` or `.claude/settings.json`, keep them; the local files are merged with them.

For a client project, also install client context tracking:

```bash
"$SRC/optional/client-context/install.sh" "$DST"
```

## Customising

- **Add a rule:** create `.claude/rules/<name>.md` with a one-line summary, the rule, its rationale and how to apply it, then add it to the list in `CLAUDE.md`.
- **Report language:** the commit and PR report table uses Vietnamese column headers (`Mục | Kết quả`); edit `commit-pr-report-table.md` to change them.

---

# Tiếng Việt

Bộ setup [Claude Code](https://claude.com/claude-code) dùng lại được: các rule cho dự án, hook và status line giúp agent làm việc một cách dễ đoán. Copy vào một dự án để có cùng hành vi ở mọi nơi.

## Vì sao

Mặc định, coding agent hay hành động khi chỉ được hỏi, tự commit và push khi chưa được yêu cầu, stage cả những file không liên quan, tự ý "cải tiến" những thứ không ai yêu cầu, và báo cáo những gì nó tin là đã xảy ra thay vì những gì thực sự xảy ra. Bộ setup này biến các mong muốn đó thành rule rõ ràng mà agent đọc trước khi hành động, kèm hook để thay đổi rule có hiệu lực ngay trong phiên đang chạy mà không cần khởi động lại.

## Cấu trúc

| Đường dẫn | Nội dung | Dùng cho |
|---|---|---|
| `CLAUDE.md`, `.claude/` | Phần setup chung: rule, hook context và status line | Mọi dự án, kể cả dự án cá nhân |
| `user/` | Các setting cấp user của Claude Code mà ai cũng nên áp dụng, và script để áp dụng chúng | Một lần cho mỗi máy |
| `optional/` | Các add-on chỉ cài khi cần, mỗi add-on có installer và README riêng ghi rõ phạm vi | Xem bên dưới |

## Thành phần

### Rule (`.claude/rules/`)

Mỗi rule một file, được liệt kê trong `CLAUDE.md` để agent biết cần đọc rule nào cho từng việc.

| Rule | Tóm tắt |
|---|---|
| `answer-questions-dont-act.md` | Câu hỏi nhận câu trả lời, không nhận thay đổi. Chỉ hành động khi có chỉ dẫn rõ ràng, và chỉ trong phạm vi được yêu cầu |
| `commit-pr-only-when-asked.md` | Commit, push và thao tác PR chỉ khi được yêu cầu cụ thể, từng bước một. Stage file theo đường dẫn; không bao giờ commit `.gitignore` nếu không được yêu cầu |
| `commit-authorship.md` | Tác giả commit là người chịu trách nhiệm cho thay đổi; commit message và nội dung PR không có trailer hay footer do tool sinh ra |
| `commit-pr-report-table.md` | Kiểm tra trạng thái thật của git và GitHub trước khi báo cáo một commit hay PR, và báo cáo bằng một bảng cố định |
| `minimal-change.md` | Chỉ thay đổi những gì yêu cầu cần, xem lại diff trước khi báo cáo; báo lỗi và đề xuất cải tiến tìm thấy ngoài phạm vi thay vì tự sửa |
| `neutral-public-writing.md` | Văn bản người khác sẽ đọc (tài liệu được commit, comment, nội dung commit và PR, tài liệu gửi khách hàng) dùng giọng văn trung lập, chuyên nghiệp, ở ngôi thứ ba, không có yếu tố cá nhân; thông tin cá nhân nằm trong các file local |
| `confirm-phase-and-cost.md` | Trước việc tốn kém hoặc khó đảo ngược, xác nhận chỉ dẫn thực sự yêu cầu việc đó; một câu trả lời ngắn như "continue" ở ranh giới giữa hai giai đoạn không phải là lệnh bắt đầu giai đoạn tiếp theo |

### Hook (`.claude/hooks/`)

- `inject-changed-context.sh` (`UserPromptSubmit`): khi `CLAUDE.md`, một rule hay một skill thay đổi giữa phiên, đưa nội dung mới vào prompt tiếp theo để agent làm theo bản hiện tại.

### Status line (`.claude/statusline.sh`)

Hiển thị model, mức effort và mức sử dụng gói Claude.ai:

```
Opus 4.8 (medium) · Session 42% (resets in 1h23m, 15:10) · Week 18% (resets in 3d4h, Mon 09:00)
```

### Setting cấp user (`user/`)

Một số setting thuộc về `~/.claude/settings.json`, để áp dụng cho mọi dự án trên máy, kể cả các repository không có bộ setup này. Chúng được giữ trong `user/settings.json`:

| Setting | Tác dụng |
|---|---|
| `"attribution": {"commit": "", "pr": ""}` | Claude Code không còn tự thêm attribution mặc định vào commit message và mô tả pull request, nên agent không còn nhận chỉ dẫn trái với `commit-authorship.md` |
| `hooks.PreToolUse` → `user/hooks/guard-destructive.sh` | Chặn các lệnh Bash có thể phá huỷ dữ liệu ngoài phạm vi dự định (`rm` đệ quy vào thư mục gốc, home, thư mục cha, wildcard hoặc đích là biến; ghi đè ổ đĩa; force push không có `--force-with-lease`) và hỏi xác nhận với các lệnh phá huỷ khác (`git reset --hard`, `git clean`, xoá hoặc drop database, `kubectl delete`, `find -delete`). Dựa trên regex: bắt được các tai nạn thường gặp, không chặn được việc cố tình lách |
| `permissions.deny` | Không cho tool Read mở SSH key, GPG key, file `.env` và file session của Notion MCP |

Áp dụng một lần cho mỗi máy, và chạy lại sau khi sửa `user/settings.json`:

```bash
user/apply.sh
```

Script deep-merge `user/settings.json` vào `~/.claude/settings.json`, giữ nguyên mọi setting khác, và ghi một bản backup có timestamp trước khi thay đổi. Script cũng copy các hook trong `user/hooks/` vào `~/.claude/hooks/`. Thay đổi có hiệu lực ngay trong các phiên đang chạy.

## Add-on tuỳ chọn (`optional/`)

| Add-on | Phạm vi | Chức năng |
|---|---|---|
| [`client-context/`](optional/client-context/README.md) | Một dự án | Ghi nguyên văn tin nhắn của khách hàng vào log theo ngày, giữ một bản tóm tắt có dẫn nguồn về trạng thái hiện tại của dự án, và bắt agent kiểm tra lại trước mọi nội dung gửi khách hàng |
| [`notion-mcp/`](optional/notion-mcp/README.md) | Toàn bộ máy | Cài một Notion MCP server từ file zip và đăng ký ở cấp user, để mọi dự án đều đọc được trang Notion |

## Cách dùng

Yêu cầu: `bash`, `jq` và `sha256sum`.

### Như một dự án độc lập

Clone repository và mở bằng Claude Code. Các setting trong `.claude/settings.json` sẽ đăng ký hook và status line.

### Trong một repository khác

Copy các file. Để chúng không đi vào lịch sử của repository đó, dùng các bản local mà Claude Code cũng đọc:

```bash
SRC=path/to/AgentSetup
DST=path/to/project

mkdir -p "$DST/.claude"
cp -a "$SRC/.claude/rules" "$SRC/.claude/hooks" "$SRC/.claude/statusline.sh" "$DST/.claude/"
cp -a "$SRC/.claude/settings.json" "$DST/.claude/settings.local.json"
cp -a "$SRC/CLAUDE.md" "$DST/CLAUDE.local.md"
```

Sau đó đảm bảo các file vừa copy được bỏ qua, ví dụ trong `.git/info/exclude`:

```
.claude/rules/
.claude/hooks/
.claude/statusline.sh
.claude/settings.local.json
.claude/.context-cache/
CLAUDE.local.md
```

Nếu dự án đã có `CLAUDE.md` hoặc `.claude/settings.json` riêng, giữ nguyên chúng; các file local sẽ được merge cùng.

Với dự án của khách hàng, cài thêm phần theo dõi client context:

```bash
"$SRC/optional/client-context/install.sh" "$DST"
```

## Tuỳ chỉnh

- **Thêm rule:** tạo `.claude/rules/<name>.md` gồm một dòng tóm tắt, nội dung rule, lý do và cách áp dụng, rồi thêm vào danh sách trong `CLAUDE.md`.
- **Ngôn ngữ báo cáo:** bảng báo cáo commit và PR dùng tiêu đề cột tiếng Việt (`Mục | Kết quả`); sửa `commit-pr-report-table.md` để đổi.
