import type { CompanionKind } from './services/gamificationService';

export interface CompanionInfo {
  name: string;
  species: string;
  /** Một câu giới thiệu tính cách */
  blurb: string;
  /** Câu chào khi em vừa chọn nhân vật */
  hello: string;
  /** Tiếng kêu đặc trưng khi chúc mừng */
  sound: string;
  /** Câu nói vui / động viên, hiện ngẫu nhiên trên trang chủ để giải toả căng thẳng */
  lines: string[];
}

export const COMPANIONS: Record<CompanionKind, CompanionInfo> = {
  panda: {
    name: 'Bông',
    species: 'Gấu trúc',
    blurb: 'Mê ngủ, mê tre, nhưng mê học Tin hơn. Luôn nhắc em nghỉ giải lao đúng lúc.',
    hello: 'Ư… chào em! Bông vừa ngủ dậy. Mình cùng học thật chill nha!',
    sound: 'Ư hư~',
    lines: [
      'Học 25 phút, nghỉ 5 phút. Bông nghỉ 5 tiếng… đùa thôi!',
      'Sai một câu thì sao? Tre gãy còn mọc lại mà.',
      'Uống ngụm nước đi em, não cũng cần tưới đó.',
      'Bông tin em làm được. Bông chỉ không tin là mình dậy sớm được thôi.',
    ],
  },
  capy: {
    name: 'Capy',
    species: 'Chuột lang nước',
    blurb: 'Bình tĩnh nhất vũ trụ, đội quả cam trên đầu. Gặp câu khó vẫn chill.',
    hello: 'Chào em. Capy không vội đâu. Mình đi từng bước nhỏ thôi.',
    sound: 'Chill~',
    lines: [
      'Hít vào… thở ra… Câu khó cũng chỉ là câu hỏi thôi mà.',
      'Capy đội cam để giữ bình tĩnh. Em có thể thử đội… sách.',
      'Không cần nhanh nhất, chỉ cần không bỏ cuộc.',
      'Hôm nay học một chút là đã giỏi hơn hôm qua rồi.',
    ],
  },
  duck: {
    name: 'Quạc',
    species: 'Vịt vàng',
    blurb: 'Lắm mồm, hay pha trò, thuộc lòng mọi lỗi cú pháp Python.',
    hello: 'Quạc quạc! Từ nay Quạc là trợ lý gỡ lỗi riêng của em!',
    sound: 'Quạc quạc!',
    lines: [
      'Lập trình viên hay giải thích code cho vịt nghe. Em kể Quạc nghe đi!',
      'Thiếu dấu hai chấm sau if là Quạc kêu ầm lên đó nha.',
      'Câu này sai à? Quạc… à không, quác kệ, làm lại thôi!',
      'Quạc bơi giỏi, em học giỏi. Mình là cặp đôi hoàn hảo.',
    ],
  },
  bunny: {
    name: 'Mochi',
    species: 'Thỏ bông',
    blurb: 'Mềm như bánh mochi, nhảy tưng tưng mỗi khi em làm đúng.',
    hello: 'Yay! Mochi được chọn rồi! Mình cùng nhảy qua từng chủ đề nhé!',
    sound: 'Tưng tưng!',
    lines: [
      'Mỗi câu đúng là một cú nhảy tưng tưng của Mochi!',
      'Mệt thì ăn miếng cà rốt… à, ăn miếng bánh cũng được.',
      'Mochi ôm em một cái. Cố lên, sắp tới đích rồi!',
      'Không ai sinh ra đã giỏi HTML, kể cả thỏ.',
    ],
  },
  code: {
    name: 'Code',
    species: 'Mèo lập trình',
    blurb: 'Nhanh nhẹn, giỏi Python, hay nằm lên bàn phím đúng lúc em đang gõ.',
    hello: 'Meo! Code sẽ canh bàn phím giúp em. Bắt đầu thôi!',
    sound: 'Meo meo!',
    lines: [
      'Meo… vừa nằm lên bàn phím: asdfghjkl. Xin lỗi em nha.',
      'Mèo có chín mạng, em có vô số lượt luyện tập.',
      'Gặp lỗi thì đọc thông báo lỗi trước, meo khuyên thật đó.',
      'Học xong nhớ vuốt ve Code một cái nhé.',
    ],
  },
  byte: {
    name: 'Byte',
    species: 'Cú mèo',
    blurb: 'Thông thái, đeo kính, thức khuya ôn bài nhưng luôn nhắc em đi ngủ sớm.',
    hello: 'Hú hú! Byte biết nhiều lắm, mình chia sẻ dần cho em nhé.',
    sound: 'Hú hú!',
    lines: [
      'Cú thức khuya được, em thì nên ngủ đủ giấc nha.',
      'Đọc kĩ đề hai lần, Byte thấy đúng hơn hẳn đó.',
      '1 byte = 8 bit. 1 em = vô hạn tiềm năng.',
      'Ôn lại câu sai là cách học thông minh nhất.',
    ],
  },
  bit: {
    name: 'Bít',
    species: 'Rô-bốt',
    blurb: 'Rô-bốt tí hon chạy bằng pin năng lượng tích cực. Nói chuyện bằng mã nhị phân.',
    hello: 'Bíp bíp! Đã kết nối với em. Pin động lực: 100%!',
    sound: 'Bíp bíp!',
    lines: [
      'Bíp! Phát hiện một học sinh chăm chỉ. Đang tăng điểm ngưỡng mộ…',
      'Lỗi 404: Không tìm thấy lý do để bỏ cuộc.',
      'Đang sạc pin… Em cũng nghỉ một chút rồi học tiếp nhé.',
      '01001111 01001011 = OK! Em làm tốt lắm.',
    ],
  },
  pixel: {
    name: 'Pixel',
    species: 'Rồng con',
    blurb: 'Rồng con phun lửa… bằng thẻ HTML. Cực kỳ hào hứng với mọi thử thách.',
    hello: 'Gàoo! Pixel sẵn sàng cùng em chinh phục kì thi rồi!',
    sound: 'Gàoo!',
    lines: [
      'Pixel vừa phun ra một thẻ <p>. Hơi nóng một chút!',
      'Rồng con cũng từng vấp ngã khi tập bay đó.',
      'Mỗi XP em kiếm được là một vảy rồng lấp lánh!',
      'Thử thách càng khó, phần thưởng càng ngầu.',
    ],
  },
  unicorn: {
    name: 'Kẹo',
    species: 'Kỳ lân',
    blurb: 'Kỳ lân bờm cầu vồng, rắc kim tuyến lấp lánh lên mỗi câu trả lời đúng.',
    hello: 'Lấp lánh~ Kẹo đến rồi! Mình biến buổi ôn bài thành phép màu nhé!',
    sound: 'Lấp lánh~',
    lines: [
      'Sừng của Kẹo phát sáng mỗi khi em đọc kĩ đề đó.',
      'Phép màu thật sự là ôn bài đều đặn mỗi ngày.',
      'Kẹo rắc kim tuyến lên câu em vừa làm đúng nè!',
      'Sai thì tô màu lại thôi, cầu vồng có tới bảy màu mà.',
    ],
  },
  axolotl: {
    name: 'Ụt',
    species: 'Kỳ giông hồng',
    blurb: 'Lúc nào cũng cười, mọc lại được cả chân. Sai bao nhiêu lần cũng làm lại được.',
    hello: 'Hihi! Ụt là bạn mới của em. Cười lên nào, mình bắt đầu thôi!',
    sound: 'Ụt ịt~',
    lines: [
      'Ụt mọc lại được chân, em làm lại được bài. Huề nhé!',
      'Mỉm cười một cái trước khi làm câu tiếp theo đi em.',
      'Bơi chậm cũng tới nơi, miễn là đừng dừng lại.',
      'Ụt thấy em hôm nay chăm hơn hôm qua đó!',
    ],
  },
  fox: {
    name: 'Mít',
    species: 'Cáo nhỏ',
    blurb: 'Lanh lợi, tò mò, đánh hơi ra bẫy trong câu hỏi đúng/sai rất nhanh.',
    hello: 'Hế lô! Mít sẽ cùng em đánh hơi mọi cái bẫy trong đề thi!',
    sound: 'Hí hí!',
    lines: [
      'Đề có chữ "không" là Mít dựng tai lên liền.',
      'Loại trừ phương án sai trước, Mít mách nhỏ vậy đó.',
      'Cáo khôn không vội, đọc hết bốn phương án rồi hẵng chọn.',
      'Đuôi Mít vẫy vẫy vì em vừa tiến bộ đó!',
    ],
  },
  penguin: {
    name: 'Đậu',
    species: 'Chim cánh cụt',
    blurb: 'Đi lạch bạch nhưng trượt băng cực nhanh. Thích đứng thành hàng như mảng trong Python.',
    hello: 'Lạch bạch… Đậu đến rồi! Mình trượt qua từng bài học nhé!',
    sound: 'Lạch bạch!',
    lines: [
      'Đậu đứng xếp hàng như list: chỉ số bắt đầu từ 0 nha.',
      'Lạnh tay quá thì nghỉ chút, uống cốc nước ấm đi em.',
      'Trượt ngã trên băng là chuyện thường, đứng dậy là được.',
      'Cả đàn cánh cụt đang cổ vũ em đó!',
    ],
  },
};

/** Tên giai đoạn tiến hoá của nhân vật theo cấp độ (1–6). */
export const COMPANION_STAGES = [
  'Trứng tri thức',
  'Nhóc tò mò',
  'Chiến binh nhỏ',
  'Cao thủ',
  'Bậc thầy',
  'Huyền thoại',
];

/** Một câu nói vui đổi theo ngày (giống nhau trong cả ngày để không nhảy liên tục). */
export function companionLineOfDay(kind: CompanionKind, salt = 0): string {
  const lines = COMPANIONS[kind].lines;
  const day = Math.floor(Date.now() / 86_400_000);
  return lines[(day + salt) % lines.length];
}
