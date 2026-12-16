const model = process.env.GEMINI_MODEL || 'gemini-3.8-flash';
const fallbackModel = process.env.GEMINI_FALLBACK_MODEL || 'gemini-3.5-flash-lite';

function configured() {
  return Boolean(process.env.GEMINI_API_KEY?.trim());
}

function hasVietnameseDiacritics(value) {
  if (typeof value !== 'string') return false;
  const marks = value.normalize('NFD').match(/[\u0300-\u036f]/g) || [];
  return marks.length >= 2;
}

function outputHasVietnameseDiacritics(value) {
  return hasVietnameseDiacritics(value);
}

function createDiacriticsError() {
  const error = new Error('Gemini vẫn trả nội dung không đủ dấu tiếng Việt sau khi thử sửa; bản nháp chưa được lưu. Hãy thử lại hoặc tự nhập nội dung có dấu.');
  error.code = 'invalid_ai_response';
  return error;
}

async function ensureVietnameseDiacritics(client, output, schema, maxOutputTokens, isValid) {
  if (isValid(output)) return { output, usedModel: null };
  const input = `Hãy biên tập lại JSON sau thành tiếng Việt chuẩn có đầy đủ dấu Unicode. Tuyệt đối không phiên âm tiếng Việt bằng chữ Latin không dấu. Ví dụ, viết “Chào quý phụ huynh” thay vì “Chao quy phu huynh”. Giữ nguyên cấu trúc, mã tham chiếu và ý nghĩa; không thêm dữ kiện hoặc suy luận mới. Chỉ sửa chính tả/dấu tiếng Việt rồi trả JSON đúng schema.\n\nJSON cần sửa:\n${JSON.stringify(output, null, 2)}`;
  const corrected = await createInteractionWithFallback(client, input, schema, maxOutputTokens);
  if (corrected.response.status === 'incomplete') throw createDiacriticsError();
  let parsed;
  try { parsed = JSON.parse(corrected.response.output_text || 'null'); }
  catch { throw createDiacriticsError(); }
  if (!isValid(parsed)) throw createDiacriticsError();
  return { output: parsed, usedModel: corrected.usedModel };
}

async function createFeedbackDraft(context) {
  if (!configured()) {
    const error = new Error('Gemini API key chưa được cấu hình cho backend.');
    error.code = 'gemini_not_configured';
    throw error;
  }

  const { GoogleGenAI } = await import('@google/genai');
  const client = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
  const input = `Bạn là trợ lý soạn nhận xét giáo dục bằng tiếng Việt, ngắn gọn và tôn trọng phụ huynh.

Quy tắc bắt buộc:
- Toàn bộ nội dung phải là tiếng Việt chuẩn với dấu Unicode đầy đủ. Không được viết kiểu Telex, phiên âm tiếng Việt không dấu hoặc bỏ dấu trong bất kỳ trường nào.
- Chỉ dùng dữ kiện trong phần CĂN CỨ bên dưới. Không tự thêm điểm, hành vi, kết quả, tiến bộ hoặc nội dung đã học.
- Đặc điểm được giảng viên chọn là căn cứ đã xác nhận cho nhận xét này. Dùng chúng phù hợp ở mục điểm mạnh hoặc cần cải thiện; không viết rằng chúng vừa xảy ra trong buổi này nếu quan sát không nói vậy.
- Ưu tiên quan sát của buổi hiện tại. Không biến quan sát cũ thành hành vi hiện tại; bỏ qua quan sát cũ nếu không cần thiết.
- Nhận xét đã lưu ở các buổi trước chỉ để hiểu nội dung đã trao đổi và tránh lặp câu chữ. Không coi chúng là bằng chứng hiện tại; chỉ nêu tiến bộ/thay đổi khi quan sát hoặc điểm của buổi này chứng minh được. Tránh dùng lại nguyên cấu trúc/câu chữ của nhận xét trước.
- Không nêu ngày tháng cụ thể trong nhận xét.
- Nội dung giáo trình là chủ đề của chính buổi đang nhận xét, không phải bằng chứng học viên đã học/đạt. Bắt buộc chọn tên/chủ đề cụ thể trong lesson.topics và liên hệ trực tiếp chủ đề đó với căn cứ riêng của học viên; không chỉ nhắc chung “bài học hôm nay”. Ít nhất hai trong ba mục strengths/improvements/advice phải có liên hệ cụ thể như vậy; mục advice bắt buộc nêu một hoạt động/khái niệm của buổi này và một việc luyện tập cụ thể. Nếu chưa có bằng chứng học viên đã làm hoạt động, diễn đạt dưới dạng hướng dẫn (“Khi thực hành ..., con hãy thử ...”), tuyệt đối không khẳng định đã làm/đã nắm.
- Chỉ dùng lesson.homework như bài tập hiện tại; không biến workshop/nội dung buổi này thành việc “các buổi tới”. Không nhắc buổi sau, dự định học sau hoặc ngày cụ thể.
- Không chỉ liệt kê lại các đặc điểm đã tick. Hãy tổng hợp chúng với quan sát hiện tại thành nhận xét riêng cho học viên; ưu tiên hành vi cụ thể thay vì lời khen/chê chung.
- Nếu đã có đặc điểm được chọn hoặc quan sát cụ thể, hãy nhận xét trực tiếp từ căn cứ đó, không viết câu chung chung yêu cầu giảng viên bổ sung. Nếu giáo trình trống hoặc không liên quan đến dữ kiện về học viên, không cố gán kết quả học tập cho chủ đề.
- Mỗi mục strengths, improvements, advice tối đa hai câu ngắn. Lời khuyên cần cụ thể, phù hợp với dữ kiện; ưu tiên hướng dẫn học viên hoặc giảng viên, chỉ nhắc gia đình khi thực sự phù hợp.
- Không đưa chẩn đoán hoặc nhãn y tế/tâm lý.
- Trả về đúng JSON theo lược đồ: strengths, improvements, advice. Mỗi trường là một đoạn văn tiếng Việt.

CĂN CỨ (dữ liệu đã được giảng viên xem trước):
${JSON.stringify(context, null, 2)}`;

  const schema = {
    type: 'object',
    properties: {
      strengths: { type: 'string' },
      improvements: { type: 'string' },
      advice: { type: 'string' },
    },
    required: ['strengths', 'improvements', 'advice'],
  };
  let { response, usedModel } = await createInteractionWithFallback(client, input, schema, 900);

  if (response.status === 'incomplete') {
    const error = new Error('Gemini đã dừng trước khi hoàn tất bản nháp. Hãy thử lại; nếu lặp lại, cần tăng giới hạn phản hồi.');
    error.code = 'ai_response_incomplete';
    throw error;
  }

  let result;
  try {
    result = JSON.parse(response.output_text || 'null');
  } catch {
    const error = new Error('Gemini trả về bản nháp chưa hoàn chỉnh hoặc sai định dạng. Hãy thử lại.');
    error.code = 'invalid_ai_response';
    throw error;
  }
  if (!result || ['strengths', 'improvements', 'advice'].some(key => typeof result[key] !== 'string' || !result[key].trim())) {
    const error = new Error('Gemini không trả về đủ ba phần nhận xét.');
    error.code = 'invalid_ai_response';
    throw error;
  }
  const corrected = await ensureVietnameseDiacritics(client, result, schema, 900,
    value => value && ['strengths', 'improvements', 'advice'].every(key => outputHasVietnameseDiacritics(value[key])));
  result = corrected.output;
  if (corrected.usedModel) usedModel = corrected.usedModel;
  return { result, model: usedModel };
}

async function createInteractionWithFallback(client, input, schema, maxOutputTokens) {
  const models = [...new Set([model, fallbackModel].filter(Boolean))];
  let lastError;
  for (const candidate of models) {
    try {
      const response = await client.interactions.create({
        model: candidate,
        store: false,
        input,
        generation_config: { max_output_tokens: maxOutputTokens, thinking_level: 'low' },
        response_format: { type: 'text', mime_type: 'application/json', schema },
      }, { timeout: 60000 });
      return { response, usedModel: candidate };
    } catch (error) {
      lastError = error;
      const status = Number(error?.status || error?.statusCode || error?.response?.status || error?.error?.code || 0);
      const providerCode = String(error?.error?.status || error?.code || '').toUpperCase();
      const canRetryWithFallback = status === 404 || status === 429 || (status >= 500 && status <= 599) ||
        ['NOT_FOUND', 'RESOURCE_EXHAUSTED', 'UNAVAILABLE', 'INTERNAL', 'DEADLINE_EXCEEDED'].includes(providerCode);
      if (!canRetryWithFallback || candidate === models.at(-1)) throw error;
    }
  }
  throw lastError || new Error('Không gọi được Gemini.');
}

async function createFeedbackDraftBatch(items, classContext) {
  if (!configured()) {
    const error = new Error('Gemini API key chưa được cấu hình cho backend.');
    error.code = 'gemini_not_configured';
    throw error;
  }
  if (!Array.isArray(items) || items.length > 20 || !classContext?.lesson) throw new Error('Batch cần tối đa 20 học viên và nội dung buổi học cho nhận xét chung.');
  const { GoogleGenAI } = await import('@google/genai');
  const client = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY });
  const input = `Bạn là trợ lý soạn nhận xét giáo dục bằng tiếng Việt. Tạo nhận xét RIÊNG cho từng mã học viên bên dưới và một thông báo CHUNG dành cho phụ huynh của cả lớp.

Quy tắc:
- Tất cả các trường văn bản phải viết tiếng Việt chuẩn có dấu Unicode đầy đủ. Không phiên âm tiếng Việt bằng chữ Latin không dấu, kể cả trong class_message.
- Chỉ dùng căn cứ nằm trong đúng mục của từng học viên. Tên và danh tính đã được loại bỏ.
- Giáo trình là nội dung của buổi hiện tại. Bắt buộc tạo nhận xét gắn với lesson.topics cụ thể và căn cứ riêng của học viên; ít nhất hai trong ba mục strengths/improvements/advice phải liên hệ trực tiếp với chủ đề. Mục advice luôn phải nêu một chủ đề/hoạt động cụ thể của buổi này cùng một cách luyện tập có thể thực hiện.
- Nếu lesson.topics trống thì không tự tạo chủ đề; khi đó chỉ dùng quan sát/điểm/đặc điểm của học viên và nói rõ lời khuyên thực hành chung, không bịa nội dung bài.
- Không suy diễn rằng học viên đã làm/đạt hoạt động trong giáo trình nếu quan sát/điểm không xác nhận. Khi thiếu bằng chứng, dùng cách diễn đạt hướng dẫn như “Khi thực hành ..., con hãy thử ...”. Không biến workshop của buổi hiện tại thành hoạt động “các buổi tới”; không nhắc nội dung buổi sau.
- Dùng lịch sử đã lưu để so sánh theo thời gian, không biến dữ liệu cũ thành bằng chứng của buổi hiện tại. Trường currentTraitsReviewed=true nghĩa là giảng viên đã rà soát trạng thái từng em trong buổi này: selectedTraits liệt kê đặc điểm đang được ghi nhận; đặc điểm không có trong danh sách được xác nhận là không còn được ghi nhận ở buổi này.
- previousSavedFeedback chứa tối đa sáu nhận xét đã duyệt gần nhất của đúng học viên trong đúng lớp, sắp từ buổi mới nhất; buổi không có nhận xét sẽ không xuất hiện. Nếu buổi liền trước không có nhận xét, dùng mục gần nhất còn có trong danh sách để đối chiếu và nêu đúng số buổi của căn cứ đó.
- So sánh selectedTraits và previousTraitSnapshots với các nhận xét đã lưu. Nếu một khó khăn cũ tiếp tục được tick hôm nay, nêu rõ đây là biểu hiện còn được ghi nhận; nếu trước đây được ghi nhận nhưng hôm nay đã bỏ tick sau khi rà soát, có thể khen chuyển biến trong buổi này, không tuyên bố đã khắc phục lâu dài. Nếu một điểm mạnh cũ tiếp tục được tick, tuyên dương sự duy trì; nếu hôm nay không còn được ghi nhận, nhắc em duy trì lại bằng lời khuyên hỗ trợ, không kết luận sa sút chỉ từ một buổi.
- Chỉ gọi một hành vi là lặp lại/thường xuyên khi nhiều buổi trong lịch sử cùng ghi nhận điều đó. Nếu lịch sử chỉ có một nhận xét, nêu đúng một lần trước hoặc một buổi trước. Đặc điểm được trích từ nhận xét nhập tay nhưng không có snapshot cấu trúc chỉ là ghi nhận lịch sử, không phải trạng thái đã xác minh cho buổi này.
- Nếu currentTraitsReviewed không phải true, không suy luận rằng đặc điểm bị thiếu trong danh sách là đã cải thiện; khi đó chỉ dùng đặc điểm đang có, quan sát hiện tại hoặc điểm.
- Không nêu ngày cụ thể, không bịa dữ kiện, không chẩn đoán. Không lặp máy móc câu chữ giữa học viên.
- Nếu các đặc điểm hiện tại được tick mâu thuẫn nhau (ví dụ tập trung và mất tập trung), không khẳng định đồng thời cả hai; ưu tiên quan sát/điểm buổi này hoặc lược bỏ kết luận chưa rõ.
- Mỗi mục strengths, improvements, advice tối đa hai câu ngắn; tổng hợp dữ liệu cá nhân, không liệt kê lại nguyên danh sách đặc điểm. Không được để nhận xét của các học viên giống nhau chỉ vì cùng được chọn một đặc điểm; dùng đúng quan sát/điểm riêng và chọn khía cạnh bài học phù hợp với em đó.
- class_message dành cho nhóm phụ huynh: viết tiếng Việt chuẩn mực, 2–4 câu ngắn, giọng trung tính và thân thiện. Chỉ tóm tắt chủ đề/nội dung/kỹ năng được cung cấp trong class_context.lesson; không dùng bất kỳ nhận xét, điểm, quan sát hay đặc điểm riêng nào của học viên. Không nêu tên, không nhận xét/xếp loại/khen chê cả lớp hoặc một cá nhân, không đưa thông tin tiêu cực, không khẳng định học sinh đã làm tốt/đạt được điều gì nếu căn cứ chỉ là giáo trình. Có thể kết thúc bằng câu hỏi gợi ý phụ huynh trò chuyện với con về chủ đề buổi học; không giao bài hoặc tự đặt yêu cầu.
- Nếu lesson.title, lesson.topics và lesson.curriculumContent đều trống, không bịa nội dung: class_message phải là câu ngắn đề nghị giảng viên bổ sung chủ đề buổi học.
- Trả JSON đúng schema. Phải có đúng một phần tử cho mỗi student_ref, giữ nguyên mã và không thêm mã khác; kể cả khi không có học viên đủ căn cứ, vẫn trả class_message.

Dữ liệu học viên:
${JSON.stringify(items, null, 2)}

Ngữ cảnh riêng để viết class_message (chỉ lấy dữ liệu trong phần này, không trộn với dữ liệu học viên):
${JSON.stringify(classContext, null, 2)}`;
  const schema = {
    type: 'object',
    properties: {
      class_message: { type: 'string' },
      comments: {
        type: 'array',
        items: {
          type: 'object',
          properties: {
            student_ref: { type: 'string' },
            strengths: { type: 'string' },
            improvements: { type: 'string' },
            advice: { type: 'string' },
          },
          required: ['student_ref', 'strengths', 'improvements', 'advice'],
        },
      },
    },
    required: ['class_message', 'comments'],
  };
  let { response, usedModel } = await createInteractionWithFallback(client, input, schema, 6000);
  if (response.status === 'incomplete') {
    const error = new Error('Gemini dừng trước khi hoàn thành batch. Hãy giảm số học viên trong một lượt hoặc thử lại.');
    error.code = 'ai_response_incomplete';
    throw error;
  }
  let parsed;
  try { parsed = JSON.parse(response.output_text || 'null'); }
  catch {
    const error = new Error('Gemini trả về batch chưa hoàn chỉnh hoặc sai định dạng.');
    error.code = 'invalid_ai_response';
    throw error;
  }
  if (!Array.isArray(parsed?.comments)) {
    const error = new Error('Gemini không trả về danh sách nhận xét hợp lệ.');
    error.code = 'invalid_ai_response';
    throw error;
  }
  if (typeof parsed.class_message !== 'string' || !parsed.class_message.trim()) {
    const error = new Error('Gemini chưa trả nội dung nhận xét chung hợp lệ.');
    error.code = 'invalid_ai_response';
    throw error;
  }
  const corrected = await ensureVietnameseDiacritics(client, parsed, schema, 6000, value =>
    value && outputHasVietnameseDiacritics(value.class_message) && Array.isArray(value.comments) &&
    value.comments.every(comment => ['strengths', 'improvements', 'advice'].every(key => outputHasVietnameseDiacritics(comment?.[key]))));
  parsed = corrected.output;
  if (corrected.usedModel) usedModel = corrected.usedModel;
  return { comments: parsed.comments, classMessage: parsed.class_message.trim(), model: usedModel };
}

module.exports = { configured, createFeedbackDraft, createFeedbackDraftBatch, model, fallbackModel };
