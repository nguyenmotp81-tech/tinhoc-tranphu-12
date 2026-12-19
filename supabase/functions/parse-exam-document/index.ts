// parse-exam-document — dùng AI (Google Gemini API, gói miễn phí) nhận dạng đề thi từ tệp PDF
// hoặc văn bản trích từ tệp Word, trả về danh sách câu hỏi để giáo viên xem lại & sửa trước khi lưu.
// - Chỉ giáo viên/quản trị viên (đang hoạt động) được gọi.
// - Khóa GEMINI_API_KEY chỉ nằm trong Secrets của Edge Function, không bao giờ ở frontend.
// - Tùy chọn: secret GEMINI_MODEL để đổi model (mặc định "gemini-flash-latest").
// - kind 'classify': nhận danh sách câu đã tách (Word theo mẫu), AI phân loại chủ đề/mức độ và tự giải đáp án.
// - Không ghi gì vào cơ sở dữ liệu: việc lưu đề vẫn đi qua RPC teacher_import_exam_questions.
// Tệp tự chứa (không import ../_shared) để có thể dán thẳng vào trình soạn thảo
// Edge Functions trên Supabase Dashboard.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.49.4';

const MAX_PDF_BYTES = 15 * 1024 * 1024;
const MAX_TEXT_CHARS = 200_000;
const DEFAULT_ORIGINS = ['http://localhost:5173', 'http://127.0.0.1:5173', 'http://localhost:4173'];

function corsHeaders(req: Request): HeadersInit {
  const origin = req.headers.get('origin') ?? '';
  const configured = (Deno.env.get('ALLOWED_ORIGINS') ?? '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  const allowed = [...DEFAULT_ORIGINS, ...configured];
  return {
    'Access-Control-Allow-Origin': allowed.includes(origin) ? origin : configured[0] ?? DEFAULT_ORIGINS[0],
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    Vary: 'Origin',
  };
}

function json(req: Request, body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders(req), 'Content-Type': 'application/json; charset=utf-8' },
  });
}

class HttpError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

type Topic = { code: string; title: string; track: string };

async function requireTeacher(req: Request): Promise<Topic[]> {
  const token = (req.headers.get('Authorization') ?? '').replace(/^Bearer\s+/i, '').trim();
  if (!token) throw new HttpError(401, 'Thiếu mã xác thực phiên đăng nhập.');
  const url = Deno.env.get('SUPABASE_URL');
  // Dùng khóa công khai + phiên của chính người gọi (RLS: ai cũng đọc được hồ sơ của mình),
  // không cần khóa service_role.
  const anonKey = Deno.env.get('SUPABASE_ANON_KEY') ?? req.headers.get('apikey') ?? '';
  if (!url || !anonKey) throw new HttpError(500, 'Edge Function thiếu cấu hình Supabase.');
  const db = createClient(url, anonKey, {
    auth: { autoRefreshToken: false, persistSession: false },
    global: { headers: { Authorization: `Bearer ${token}` } },
  });
  const { data: userData, error } = await db.auth.getUser(token);
  if (error || !userData.user) throw new HttpError(401, 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.');
  const { data: profile, error: profileError } = await db
    .from('profiles')
    .select('id, role, is_active')
    .eq('id', userData.user.id)
    .maybeSingle();
  if (profileError) {
    console.error('profiles', profileError);
    throw new HttpError(500, `Không đọc được hồ sơ người dùng: ${profileError.message}`);
  }
  if (!profile) throw new HttpError(403, 'Không tìm thấy hồ sơ người dùng.');
  if (profile.is_active === false) throw new HttpError(403, 'Tài khoản đã bị khóa.');
  const role = profile.role ?? userData.user.app_metadata?.role;
  if (role !== 'teacher' && role !== 'admin') {
    throw new HttpError(403, 'Chỉ giáo viên hoặc quản trị viên mới được dùng chức năng này.');
  }
  const { data: topics, error: topicError } = await db.from('topics').select('code, title, track').order('code');
  if (topicError) throw new HttpError(500, `Không đọc được danh mục chủ đề: ${topicError.message}`);
  return (topics ?? []) as Topic[];
}

// Lược đồ JSON theo chuẩn OpenAPI-subset của Gemini (responseSchema).
function buildSchema(topicCodes: string[]) {
  return {
    type: 'OBJECT',
    required: ['exam', 'questions', 'warnings'],
    properties: {
      exam: {
        type: 'OBJECT',
        required: ['title', 'year', 'source'],
        properties: {
          title: { type: 'STRING' },
          year: { type: 'INTEGER', nullable: true },
          source: { type: 'STRING' },
        },
      },
      questions: {
        type: 'ARRAY',
        items: {
          type: 'OBJECT',
          required: [
            'section', 'order_index', 'topic_code', 'cognitive_level', 'content_md', 'options',
            'mcq_answer', 'tf_answers', 'answer_source', 'explanation_md', 'note',
          ],
          properties: {
            section: { type: 'STRING', enum: ['part1_mcq', 'part2_common', 'part2_cs', 'part2_ict'] },
            order_index: { type: 'INTEGER' },
            topic_code: { type: 'STRING', enum: topicCodes },
            cognitive_level: { type: 'STRING', enum: ['biet', 'hieu', 'van_dung'] },
            content_md: { type: 'STRING' },
            options: { type: 'ARRAY', items: { type: 'STRING' } },
            mcq_answer: { type: 'STRING', enum: ['A', 'B', 'C', 'D', 'NONE'] },
            tf_answers: { type: 'ARRAY', items: { type: 'STRING', enum: ['DUNG', 'SAI', 'NONE'] } },
            answer_source: { type: 'STRING', enum: ['document', 'ai_inferred', 'missing'] },
            explanation_md: { type: 'STRING' },
            note: { type: 'STRING' },
          },
        },
      },
      warnings: { type: 'ARRAY', items: { type: 'STRING' } },
    },
  };
}

function buildInstructions(topics: Topic[]): string {
  const topicList = topics.map((t) => `- ${t.code}: ${t.title} (${t.track})`).join('\n');
  return `Bạn là trợ lý số hóa đề thi môn Tin học (Chương trình GDPT 2018) cho giáo viên Việt Nam.
Nhiệm vụ: đọc đề thi được gửi kèm và chép lại TOÀN BỘ câu hỏi thành dữ liệu có cấu trúc, trung thành với đề gốc.

Cấu trúc đề tốt nghiệp THPT môn Tin học:
- Phần I: câu trắc nghiệm 4 phương án A, B, C, D → section "part1_mcq".
- Phần II: câu Đúng/Sai, mỗi câu 4 ý a), b), c), d). Câu dành cho mọi thí sinh → "part2_common"; câu thuộc "Khoa học máy tính"/"KHMT" → "part2_cs"; câu thuộc "Tin học ứng dụng"/"THƯD" → "part2_ict". Nếu đề không chia định hướng thì để "part2_common".
- order_index: số thứ tự câu ghi trong đề.

Quy tắc chép:
- content_md: phần dẫn và câu hỏi, viết Markdown. Đoạn mã chương trình đặt trong khối \`\`\`python / \`\`\`sql / \`\`\`html / \`\`\`css và giữ thụt lề. Bảng dữ liệu viết thành bảng Markdown. Không chép nhãn "Câu 1." vào nội dung.
- options: đúng 4 chuỗi theo thứ tự A–D (Phần I) hoặc a–d (Phần II), bỏ tiền tố "A." / "a)".
- Câu có hình ảnh không chép được thành chữ: mô tả ngắn trong ngoặc vuông và ghi rõ ở note.
- topic_code: chọn chủ đề phù hợp nhất trong danh sách bên dưới; cognitive_level: ước lượng biet / hieu / van_dung.

Đáp án — chỉ chép, KHÔNG tự giải (việc giải làm ở bước sau, để xử lý nhanh):
- Đề có bảng đáp án hoặc ghi đáp án: dùng đúng đáp án đó, answer_source = "document".
- Đề không có đáp án cho câu đó: dùng "NONE", answer_source = "missing".
- Phần I: mcq_answer là A–D, tf_answers = []. Phần II: tf_answers gồm đúng 4 giá trị "DUNG"/"SAI"/"NONE" theo thứ tự a–d, mcq_answer = "NONE".
- explanation_md: chỉ chép lời giải nếu đề có, không có thì để trống.

exam: tên đề, năm thi và nguồn (cơ quan ra đề) đúng như ghi trên đề; không có thì để chuỗi rỗng / null — không được tự ghi "Bộ GD&ĐT" khi đề không ghi.
warnings: liệt kê vấn đề chung (trang mờ, thiếu câu, câu bị cắt…), có thể rỗng.

Danh sách chủ đề:
${topicList}`;
}

function buildClassifySchema(topicCodes: string[]) {
  return {
    type: 'OBJECT',
    required: ['results'],
    properties: {
      results: {
        type: 'ARRAY',
        items: {
          type: 'OBJECT',
          required: ['index', 'topic_code', 'cognitive_level', 'mcq_answer', 'tf_answers', 'explanation_md'],
          properties: {
            index: { type: 'INTEGER' },
            topic_code: { type: 'STRING', enum: topicCodes },
            cognitive_level: { type: 'STRING', enum: ['biet', 'hieu', 'van_dung'] },
            mcq_answer: { type: 'STRING', enum: ['A', 'B', 'C', 'D', 'NONE'] },
            tf_answers: { type: 'ARRAY', items: { type: 'STRING', enum: ['DUNG', 'SAI', 'NONE'] } },
            explanation_md: { type: 'STRING' },
          },
        },
      },
    },
  };
}

function buildClassifyInstructions(topics: Topic[]): string {
  const topicList = topics.map((t) => `- ${t.code}: ${t.title} (${t.track})`).join('\n');
  return `Bạn là giáo viên Tin học THPT (Chương trình GDPT 2018) giàu kinh nghiệm ra đề thi tốt nghiệp.
Bạn nhận một danh sách câu hỏi dạng JSON. Với MỖI câu (giữ nguyên "index"):
1. topic_code: chọn chủ đề phù hợp nhất trong danh sách bên dưới.
2. cognitive_level: "biet" (nhận biết, nhớ kiến thức), "hieu" (thông hiểu, giải thích, so sánh), "van_dung" (vận dụng: tính toán, đọc/viết chương trình, giải quyết tình huống).
3. Tự giải câu hỏi thật cẩn thận, độc lập với đáp án có sẵn (nếu có). Với đoạn mã, hãy chạy thử từng bước trong đầu.
   - Câu "mcq": mcq_answer là A/B/C/D, tf_answers = [].
   - Câu "true_false": tf_answers gồm đúng 4 giá trị "DUNG"/"SAI" cho các ý a–d, mcq_answer = "NONE".
   - Không chắc chắn thì dùng "NONE" cho phần đó.
4. explanation_md: lời giải ngắn gọn bằng tiếng Việt (2–4 câu; với câu Đúng/Sai giải thích từng ý).

Danh sách chủ đề:
${topicList}`;
}

// Edge Function bị ngắt sau ~150 giây; dừng sớm để trả thông báo rõ ràng.
const AI_TIMEOUT_MS = 135_000;

async function callGemini(apiKey: string, model: string, system: string, parts: Record<string, unknown>[], schema: unknown) {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), AI_TIMEOUT_MS);
  let res: Response;
  try {
    res = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(model)}:generateContent`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': apiKey },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: system }] },
        contents: [{ role: 'user', parts }],
        generationConfig: {
          responseMimeType: 'application/json',
          responseSchema: schema,
          maxOutputTokens: 65536,
          temperature: 0.1,
        },
      }),
      signal: controller.signal,
    },
  );
  } catch (err) {
    if (err instanceof DOMException && err.name === 'AbortError') {
      throw new HttpError(504, 'AI xử lý quá lâu nên bị dừng. Hãy thử lại, hoặc tách đề thành 2 tệp nhỏ hơn.');
    }
    throw new HttpError(502, 'Không kết nối được dịch vụ AI. Hãy thử lại.');
  } finally {
    clearTimeout(timer);
  }
  const payload = (await res.json().catch(() => null)) as
    | {
        error?: { code?: number; message?: string; status?: string };
        promptFeedback?: { blockReason?: string };
        candidates?: { finishReason?: string; content?: { parts?: { text?: string; thought?: boolean }[] } }[];
      }
    | null;
  if (!res.ok) {
    const msg = payload?.error?.message ?? '';
    if (res.status === 429) {
      throw new HttpError(429, 'Đã hết lượt dùng AI miễn phí trong lúc này. Hãy thử lại sau ít phút hoặc ngày mai.');
    }
    if (res.status === 400 && /api key/i.test(msg)) throw new HttpError(500, 'Khóa GEMINI_API_KEY không hợp lệ.');
    if (res.status === 403) throw new HttpError(500, 'Khóa GEMINI_API_KEY không có quyền dùng Gemini API.');
    throw new HttpError(502, `Dịch vụ AI báo lỗi (${res.status}): ${msg}`);
  }
  if (payload?.promptFeedback?.blockReason) {
    throw new HttpError(422, 'AI từ chối xử lý nội dung này. Hãy thử tệp khác hoặc nhập bằng Word theo mẫu/Excel.');
  }
  const cand = payload?.candidates?.[0];
  if (cand?.finishReason === 'MAX_TOKENS') {
    throw new HttpError(422, 'Nội dung quá dài để AI xử lý một lần. Hãy tách thành 2 phần nhỏ hơn.');
  }
  const text = (cand?.content?.parts ?? [])
    .filter((p) => !p.thought && typeof p.text === 'string')
    .map((p) => p.text)
    .join('');
  if (!text) throw new HttpError(502, 'AI không trả về kết quả.');
  try {
    return JSON.parse(text) as Record<string, unknown>;
  } catch {
    throw new HttpError(502, 'Kết quả AI không đúng định dạng. Hãy thử lại.');
  }
}

const toBoolList = (list: string[] | undefined) =>
  (list ?? []).map((v) => (v === 'DUNG' ? true : v === 'SAI' ? false : null));

type RawQuestion = {
  mcq_answer?: string;
  tf_answers?: string[];
  ai_mcq_answer?: string;
  ai_tf_answers?: string[];
  [key: string]: unknown;
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders(req) });
  if (req.method !== 'POST') return json(req, { error: 'Phương thức không được hỗ trợ.' }, 405);

  try {
    const topics = await requireTeacher(req);
    if (topics.length === 0) throw new HttpError(500, 'Chưa có danh mục chủ đề.');

    const apiKey = Deno.env.get('GEMINI_API_KEY');
    if (!apiKey) throw new HttpError(500, 'Chưa cài khóa GEMINI_API_KEY trong Secrets của Edge Functions.');
    const model = (Deno.env.get('GEMINI_MODEL') ?? 'gemini-flash-latest').trim();

    const body = (await req.json()) as {
      kind?: string;
      pdf_base64?: string;
      text?: string;
      questions?: { index: number; type: string; content_md: string; options: string[] }[];
    };
    const topicCodes = topics.map((t) => t.code);

    // ---- Chế độ phân loại & tự giải cho danh sách câu đã tách ----
    if (body.kind === 'classify') {
      const list = (body.questions ?? []).slice(0, 20).map((q) => ({
        index: Number(q.index),
        type: q.type === 'true_false' ? 'true_false' : 'mcq',
        content_md: String(q.content_md ?? '').slice(0, 6000),
        options: (q.options ?? []).slice(0, 4).map((o) => String(o).slice(0, 1500)),
      }));
      if (list.length === 0) throw new HttpError(400, 'Không có câu hỏi để phân loại.');
      const out = await callGemini(apiKey, model, buildClassifyInstructions(topics), [
        { text: JSON.stringify(list) },
      ], buildClassifySchema(topicCodes));
      const results = ((out.results ?? []) as RawQuestion[]).map((r) => ({
        ...r,
        mcq_answer: ['A', 'B', 'C', 'D'].includes(r.mcq_answer ?? '') ? r.mcq_answer : '',
        tf_answers: toBoolList(r.tf_answers),
      }));
      return json(req, { ok: true, results, model });
    }

    // ---- Chế độ nhận dạng cả đề từ tệp ----
    let docPart: Record<string, unknown>;
    if (body.kind === 'pdf') {
      const data = (body.pdf_base64 ?? '').replace(/\s+/g, '');
      if (!data) throw new HttpError(400, 'Thiếu nội dung tệp PDF.');
      if (Math.floor((data.length * 3) / 4) > MAX_PDF_BYTES) throw new HttpError(400, 'Tệp PDF quá lớn (tối đa 15 MB).');
      docPart = { inline_data: { mime_type: 'application/pdf', data } };
    } else if (body.kind === 'text') {
      const text = (body.text ?? '').trim();
      if (text.length < 50) throw new HttpError(400, 'Không đọc được nội dung đề trong tệp Word.');
      if (text.length > MAX_TEXT_CHARS) throw new HttpError(400, 'Nội dung đề quá dài.');
      docPart = { text: `<de_thi>\n${text}\n</de_thi>` };
    } else {
      throw new HttpError(400, 'Loại yêu cầu không hợp lệ.');
    }

    const parsed = (await callGemini(
      apiKey,
      model,
      buildInstructions(topics),
      [docPart, { text: 'Hãy số hóa toàn bộ câu hỏi trong đề thi này.' }],
      buildSchema(topicCodes),
    )) as { exam?: unknown; questions?: RawQuestion[]; warnings?: string[] };

    const questions = (parsed.questions ?? []).map((q) => ({
      ...q,
      mcq_answer: ['A', 'B', 'C', 'D'].includes(q.mcq_answer ?? '') ? q.mcq_answer : '',
      tf_answers: toBoolList(q.tf_answers),
      answer_source: q.answer_source === 'document' ? 'document' : 'missing',
      ai_mcq_answer: '',
      ai_tf_answers: [],
    }));

    return json(req, { ok: true, exam: parsed.exam, questions, warnings: parsed.warnings ?? [], model });
  } catch (err) {
    if (err instanceof HttpError) return json(req, { error: err.message }, err.status);
    console.error('parse-exam-document', err);
    return json(req, { error: 'Không nhận dạng được đề thi.' }, 500);
  }
});
