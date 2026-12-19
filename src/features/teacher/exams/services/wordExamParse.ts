// Tự tách câu hỏi từ tệp Word soạn theo mẫu — không dùng AI, hoàn toàn miễn phí.
// Mẫu (xem public/templates/mau-de-thi-word.txt):
//   PHẦN I ...                → câu trắc nghiệm 4 phương án
//   Câu 1. <nội dung>
//   A. ...  B. ...  C. ...  D. ...   (mỗi phương án 1 dòng hoặc chung 1 dòng; "*B." = đáp án đúng)
//   PHẦN II ...               → câu Đúng/Sai
//   (dòng tiêu đề "Khoa học máy tính" / "Tin học ứng dụng" để chuyển nhánh, hoặc ghi [KHMT]/[THUD] sau "Câu n.")
//   Câu 1. <nội dung>
//   a) ...  b) ...  c) ...  d) ...
//   Đáp án: B  /  Đáp án: Đ S Đ S  (tùy chọn, ngay trong câu)
//   Lời giải: ... (tùy chọn)
//   ĐÁP ÁN                     → bảng đáp án cuối đề: "1-A 2-B ..." và "1a-Đ 1b-S ..." hoặc "Câu 1: Đ S Đ S"
import type { CognitiveLevel } from '@/types/domain';
import type { ExamSection } from '@/features/exams/services/examService';
import type { AiParsedQuestion, AiParseResult } from './aiExamParse';

type Part2Section = Exclude<ExamSection, 'part1_mcq'>;

interface Building {
  section: ExamSection;
  docNumber: number;
  content: string[];
  options: string[];
  starred: string;
  inlineMcq: string;
  inlineTf: (boolean | null)[] | null;
  explanation: string[];
  mode: 'content' | 'options' | 'explanation';
}

const TF_TOKEN = '(Đúng|Sai|ĐÚNG|SAI|Đ|S|đúng|sai)';
const BOUNDARY = '(?=$|[\\s,;.|/)\\]])';

function toBool(token: string): boolean {
  return token.toLowerCase().startsWith('đ');
}

function parseTfSequence(text: string): (boolean | null)[] | null {
  const lettered = [...text.matchAll(new RegExp(`([a-d])\\s*[).:\\-]?\\s*${TF_TOKEN}${BOUNDARY}`, 'g'))];
  if (lettered.length > 0) {
    const out: (boolean | null)[] = [null, null, null, null];
    for (const m of lettered) out['abcd'.indexOf(m[1])] = toBool(m[2]);
    return out;
  }
  const plain = [...text.matchAll(new RegExp(`(?:^|[\\s,;|])${TF_TOKEN}${BOUNDARY}`, 'g'))].map((m) => toBool(m[1]));
  return plain.length === 4 ? plain : null;
}

function headingSection(line: string, inPart2: boolean): ExamSection | null {
  if (/^\s*PH[ẦẨA]N\s+(I|1)(?![IVX\d])/i.test(line)) return 'part1_mcq';
  if (/^\s*PH[ẦẨA]N\s+(II|2)(?![IVX\d])/i.test(line)) return 'part2_common';
  if (!inPart2 || line.length > 140 || /^\s*Câu\s+\d+/i.test(line)) return null;
  if (/khoa học máy tính|\bKHMT\b/i.test(line)) return 'part2_cs';
  if (/tin học ứng dụng|\bTH[ƯU]D\b/i.test(line)) return 'part2_ict';
  if (/phần chung|chung cho|tất cả thí sinh/i.test(line)) return 'part2_common';
  return null;
}

function splitInline(line: string, letters: string): string[] | null {
  // "A. x   B. y   C. z   D. w" → 4 phần; trả null nếu không đủ.
  const first = letters[0];
  const re = new RegExp(`^\\s*\\*?${first}\\s*[.)]\\s*`);
  if (!re.test(line)) return null;
  const parts: string[] = [];
  let rest = line;
  for (let i = 1; i < letters.length; i++) {
    const m = new RegExp(`(\\s|\\t)\\*?${letters[i]}\\s*[.)]\\s`).exec(rest);
    if (!m) break;
    parts.push(rest.slice(0, m.index));
    rest = rest.slice(m.index + 1);
  }
  parts.push(rest);
  return parts.length > 1 ? parts : null;
}

const CODE_LINE =
  /^(\s{2,}|\t)\S|^(for|while|if|elif|else:|def|print|import|from|return|try:|except|with|class|break|continue)\b|^[A-Za-z_]\w*(\[[^\]]*\])?\s*(=|\+=|-=|\*=)\s*\S|^(SELECT|FROM|WHERE|GROUP BY|ORDER BY|HAVING|INSERT|UPDATE|DELETE|CREATE|ALTER|DROP|JOIN|INNER|LEFT)\b|^<\/?[a-z][\w-]*[\s>]|^[.#]?[a-z][\w-]*\s*\{|^\}/;

/** Gom các dòng giống mã chương trình (≥ 2 dòng liền nhau) vào khối ``` để giữ định dạng. */
function fenceCode(lines: string[]): string {
  const out: string[] = [];
  let i = 0;
  while (i < lines.length) {
    if (!CODE_LINE.test(lines[i])) {
      out.push(lines[i]);
      i++;
      continue;
    }
    const block: string[] = [];
    let j = i;
    while (j < lines.length && (CODE_LINE.test(lines[j]) || (lines[j] === '' && j + 1 < lines.length && CODE_LINE.test(lines[j + 1])))) {
      if (lines[j] !== '') block.push(lines[j]);
      j++;
    }
    if (block.length >= 2) {
      const first = block.join('\n');
      const lang = /^\s*(SELECT|INSERT|UPDATE|DELETE|CREATE|ALTER)\b/im.test(first)
        ? 'sql'
        : /^\s*</.test(first)
          ? 'html'
          : /\{\s*$/.test(block[0])
            ? 'css'
            : 'python';
      out.push('', '```' + lang, ...block, '```', '');
    } else {
      out.push(...block);
    }
    i = j;
  }
  return out.join('\n').replace(/\n{3,}/g, '\n\n').trim();
}

export function parseWordExamText(raw: string, defaultTopic: string): AiParseResult {
  const lines = raw.replace(/\r/g, '').split('\n').map((l) => l.replace(/\s+$/, ''));
  const warnings: string[] = [];
  const built: Building[] = [];
  let section: ExamSection = 'part1_mcq';
  let cur: Building | null = null;
  let answerStart = -1;
  let title = '';

  const flush = () => {
    if (cur) built.push(cur);
    cur = null;
  };

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const t = line.trim();
    if (!t) {
      if (cur?.mode === 'content') cur.content.push('');
      continue;
    }
    if (/^(BẢNG\s+)?ĐÁP\s*ÁN(\s+(VÀ|&)\s+.*)?\s*:?\s*$/i.test(t) || /^(BẢNG\s+)?ĐÁP\s*ÁN\s+(ĐỀ|PHẦN|THAM)/i.test(t)) {
      flush();
      answerStart = i + 1;
      break;
    }
    const sec = headingSection(t, section !== 'part1_mcq');
    if (sec) {
      flush();
      section = sec;
      continue;
    }
    const q = /^Câu\s+(\d+)\s*[.:)]?\s*(.*)$/i.exec(t);
    if (q) {
      flush();
      let rest = q[2];
      let qSection: ExamSection = section;
      const tag = /^\[(KHMT|THUD|THƯD|CHUNG)\]\s*/i.exec(rest);
      if (tag && section !== 'part1_mcq') {
        const k = tag[1].toUpperCase();
        qSection = k === 'KHMT' ? 'part2_cs' : k === 'CHUNG' ? 'part2_common' : 'part2_ict';
        rest = rest.slice(tag[0].length);
      }
      cur = {
        section: qSection,
        docNumber: Number(q[1]),
        content: rest ? [rest] : [],
        options: [],
        starred: '',
        inlineMcq: '',
        inlineTf: null,
        explanation: [],
        mode: 'content',
      };
      continue;
    }
    if (!cur) {
      if (!title && built.length === 0 && t.length < 160 && /đề|kỳ thi|kiểm tra/i.test(t)) title = t;
      continue;
    }
    const c: Building = cur;
    const ans = /^Đáp\s*án\s*[:：]\s*(.+)$/i.exec(t);
    if (ans) {
      if (c.section === 'part1_mcq') {
        const m = /([A-D])/.exec(ans[1]);
        if (m) c.inlineMcq = m[1];
      } else {
        c.inlineTf = parseTfSequence(ans[1]);
      }
      c.mode = 'explanation';
      continue;
    }
    const expl = /^(Lời\s*giải|Hướng\s*dẫn(\s*giải)?|Giải\s*thích)\s*[:：]\s*(.*)$/i.exec(t);
    if (expl) {
      c.mode = 'explanation';
      if (expl[3]) c.explanation.push(expl[3]);
      continue;
    }
    if (c.mode === 'explanation') {
      c.explanation.push(t);
      continue;
    }
    const letters = c.section === 'part1_mcq' ? 'ABCD' : 'abcd';
    const optRe = new RegExp(`^\\s*(\\*)?([${letters}])\\s*[.)]\\s*(.*)$`);
    const om = optRe.exec(line);
    const expectedLetter = letters[c.options.length];
    if (om && om[2] === expectedLetter) {
      const inline = c.options.length === 0 ? splitInline(line, letters) : null;
      const pieces = inline ?? [line];
      for (const piece of pieces) {
        const pm = optRe.exec(piece);
        if (!pm) continue;
        if (pm[1]) c.starred = pm[2].toUpperCase();
        c.options.push(pm[3].trim());
      }
      c.mode = 'options';
      continue;
    }
    if (c.mode === 'options' && c.options.length > 0) {
      c.options[c.options.length - 1] += ` ${t}`;
    } else {
      c.content.push(line);
    }
  }
  flush();

  // ---- Bảng đáp án cuối đề ----
  const mcqKey = new Map<number, string>();
  const tfKey = new Map<string, (boolean | null)[]>();
  if (answerStart >= 0) {
    let part: 'p1' | Part2Section = 'p1';
    let sawPart = false;
    const p1Buffer: string[] = [];
    const p2Lines: { section: Part2Section; text: string }[] = [];
    for (const l of lines.slice(answerStart)) {
      const t = l.trim();
      if (!t) continue;
      if (/^PH[ẦẨA]N\s+(I|1)(?![IVX\d])/i.test(t)) { part = 'p1'; sawPart = true; continue; }
      if (/^PH[ẦẨA]N\s+(II|2)(?![IVX\d])/i.test(t)) { part = 'part2_common'; sawPart = true; continue; }
      if (part !== 'p1' && t.length < 140 && !/\d/.test(t)) {
        if (/khoa học máy tính|KHMT/i.test(t)) { part = 'part2_cs'; continue; }
        if (/tin học ứng dụng|TH[ƯU]D/i.test(t)) { part = 'part2_ict'; continue; }
      }
      if (part === 'p1') p1Buffer.push(t);
      else p2Lines.push({ section: part, text: t });
    }
    const p1Text = p1Buffer.join(' ');
    for (const m of p1Text.matchAll(/(\d{1,2})\s*[-.:)]?\s*([A-D])(?![A-Za-zÀ-ỹ])/g)) {
      mcqKey.set(Number(m[1]), m[2]);
    }
    // Phần II: "1a Đ", "1a) Đúng", hoặc "Câu 1: Đ S Đ S"
    const p2Joined = p2Lines.map((x) => `${x.section}§${x.text}`);
    for (const entry of p2Joined) {
      const [sec, text] = entry.split('§') as [Part2Section, string];
      const numbered = [...text.matchAll(new RegExp(`(\\d{1,2})\\s*([a-d])\\s*[).:\\-]?\\s*${TF_TOKEN}${BOUNDARY}`, 'g'))];
      if (numbered.length > 0) {
        for (const m of numbered) {
          const key = `${sec}:${m[1]}`;
          const arr = tfKey.get(key) ?? [null, null, null, null];
          arr['abcd'.indexOf(m[2])] = toBool(m[3]);
          tfKey.set(key, arr);
        }
        continue;
      }
      const num = /(\d{1,2})/.exec(text);
      const seq = num ? parseTfSequence(text.slice(num.index + num[0].length)) : null;
      if (num && seq) tfKey.set(`${sec}:${num[1]}`, seq);
    }
    if (!sawPart && mcqKey.size === 0 && tfKey.size === 0) warnings.push('Không đọc được bảng đáp án ở cuối đề.');
  }

  const lookupTf = (sec: ExamSection, n: number): (boolean | null)[] | null =>
    tfKey.get(`${sec}:${n}`) ?? tfKey.get(`part2_common:${n}`) ?? null;

  // ---- Ghép thành câu hỏi ----
  let p1Order = 0;
  let p2Order = 0;
  const questions: AiParsedQuestion[] = built.map((b) => {
    const isMcq = b.section === 'part1_mcq';
    const notes: string[] = [];
    if (b.options.length !== 4) notes.push(`Đọc được ${b.options.length}/4 phương án — kiểm tra lại định dạng.`);
    let mcq: AiParsedQuestion['mcq_answer'] = '';
    let tf: (boolean | null)[] = [];
    if (isMcq) {
      const a = b.inlineMcq || b.starred || mcqKey.get(b.docNumber) || '';
      mcq = (['A', 'B', 'C', 'D'].includes(a) ? a : '') as AiParsedQuestion['mcq_answer'];
    } else {
      tf = b.inlineTf ?? lookupTf(b.section, b.docNumber) ?? [null, null, null, null];
    }
    const hasAnswer = isMcq ? mcq !== '' : tf.every((v) => v !== null);
    if (!hasAnswer) notes.push('Không tìm thấy đáp án trong tệp.');
    return {
      section: b.section,
      order_index: isMcq ? ++p1Order : ++p2Order,
      topic_code: defaultTopic,
      cognitive_level: 'hieu' as CognitiveLevel,
      content_md: fenceCode(b.content),
      options: [0, 1, 2, 3].map((k) => b.options[k] ?? ''),
      mcq_answer: mcq,
      tf_answers: tf,
      answer_source: hasAnswer ? 'document' : 'missing',
      explanation_md: b.explanation.join('\n').trim(),
      note: [`Câu ${b.docNumber} trong tệp.`, ...notes].join(' '),
    };
  });

  if (questions.length === 0) {
    warnings.push('Không tìm thấy câu hỏi nào. Mỗi câu cần bắt đầu bằng "Câu 1.", "Câu 2."… ở đầu dòng.');
  }
  return { exam: { title, year: null, source: '' }, questions, warnings };
}

export async function parseWordExamFile(file: File, defaultTopic: string): Promise<AiParseResult> {
  if (!file.name.toLowerCase().endsWith('.docx')) {
    throw new Error('Cách này chỉ đọc tệp Word .docx. Tệp .doc cũ hãy lưu lại thành .docx; tệp PDF hãy dùng AI.');
  }
  const mammoth = await import('mammoth');
  const { value } = await mammoth.extractRawText({ arrayBuffer: await file.arrayBuffer() });
  return parseWordExamText(value, defaultTopic);
}
