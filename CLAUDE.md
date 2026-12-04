# Karpathy Guidelines

Behavioral guidelines to reduce common LLM coding mistakes (from [Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876)). Bias toward caution over speed; use judgment for trivial tasks.

## 1. Think Before Coding
**Don't assume. Don't hide confusion. Surface tradeoffs.**
- State assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First
**Minimum code that solves the problem. Nothing speculative.**
- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes
**Touch only what you must. Clean up only your own mess.**
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.
- Remove imports/variables/functions that YOUR changes made unused; don't remove pre-existing dead code unless asked.

Test: every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution
**Define success criteria. Loop until verified.**
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```
Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

## 5. Comment hàm bằng tiếng Việt
**Mỗi hàm mới viết phải có comment nêu mục đích của hàm, bằng tiếng Việt.**
- Chỉ áp dụng cho hàm mình viết mới; không thêm comment vào hàm có sẵn nếu không được yêu cầu.
- Comment ngắn gọn (một đến hai dòng), nói hàm làm gì và vì sao cần, không lặp lại tên hàm.

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->

Prefer calling `codegraph_explore` directly yourself over delegating exploration to an Explore/general-purpose subagent that would grep and Read files manually — direct CodeGraph calls are cheaper in tokens than a subagent re-deriving the same structure via file reads.

## Giải thích cho junior
**User là junior developer; khi giải thích phải chi tiết và dễ hiểu.**
- Định nghĩa thuật ngữ (thread, buffer, GC, multicast...) ngay lần đầu dùng.
- Dùng ví dụ đời thường hoặc đoạn code ngắn; đi từng bước, mỗi câu một ý.
- Không giả định user đã biết khái niệm nền; trả lời bằng tiếng Việt.

## Chạy test/build tiết kiệm token
**Khi chạy test hoặc build (mvn, gradle, npm...), chỉ đọc kết quả tổng kết, không in cả log.**
- Ghi output ra file trong scratchpad, rồi grep các dòng `Tests run`, `BUILD`, `ERROR`.
- Chỉ đọc sâu hơn khi test fail.

## Vòng lặp sửa lỗi và phạm vi
**Mục tiêu đã thống nhất với user thì tự sửa và test lặp lại tới khi đạt, tối đa 3 vòng.**
- Quá 3 vòng chưa đạt: dừng và báo user.
- Lỗi phát sinh hoặc phát hiện ngoài phạm vi đã thống nhất: báo lại, không tự sửa.

## Không tự push
**Chỉ commit, push, tạo MR khi user yêu cầu rõ; chỉ đúng phạm vi được yêu cầu.**
- Câu hỏi, log hay mẫu dữ liệu không phải lệnh push. Câu hỏi "có muốn không?" chưa được trả lời không phải đồng ý.

## Hỏi nguyên nhân thì chỉ giải thích
**User hỏi "tại sao", "nguyên do" hoặc chỉ gửi ảnh lỗi: phân tích nguyên nhân rồi hỏi có muốn sửa không, không tự sửa code.**

## Fetch trước khi tìm trên nhánh
**Trước khi kết luận "nhánh X không có Y": `git fetch origin --tags` và tìm trên `origin/<nhánh>`.**
- Không fetch được thì nói rõ chỉ mới kiểm tra bản local.
