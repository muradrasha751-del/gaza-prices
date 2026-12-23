/// Failures shown to the user, already in Arabic.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure() : super('ما في إنترنت أو السيرفر مش راد. جرّب كمان شوي.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure() : super('الطلب أخد وقت طويل. جرّب مرة ثانية.');
}

class ServerFailure extends Failure {
  final String code;
  const ServerFailure(this.code, String message) : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('صار خطأ غير متوقع.');
}

/// Turns the server's error codes into messages a shopper understands.
Failure failureFromCode(int status, String code) {
  const messages = {
    'ai_limit_user': 'وصلت الحد اليومي لاستخدام الذكاء الاصطناعي. اكتب السعر بإيدك.',
    'ai_limit_total': 'خدمة الذكاء الاصطناعي متوقفة لليوم. اكتب السعر بإيدك.',
    'ai_timeout': 'الذكاء الاصطناعي ما رد بالوقت. اكتب السعر بإيدك.',
    'ai_not_configured': 'الذكاء الاصطناعي مش مفعّل حالياً. اكتب السعر بإيدك.',
    'write_limit_user': 'وصلت الحد اليومي للتحديثات. شكراً إلك!',
    'bad_price': 'السعر مش منطقي. تأكد منه.',
    'bad_text': 'اكتب جملة قصيرة فيها المادة والسعر.',
    'shop_not_found': 'المحل مش موجود.',
  };
  return ServerFailure(code, messages[code] ?? 'صار خطأ بالسيرفر ($status).');
}
