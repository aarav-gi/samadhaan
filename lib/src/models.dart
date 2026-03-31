// ─── User Preferences ─────────────────────────────────────────────────────────
class UserPreferences {
  final String className;
  final String board;
  final String language;
  final String examGoal;
  final List<String> favoriteSubjects;

  const UserPreferences({
    this.className = '10',
    this.board = 'CBSE',
    this.language = 'English',
    this.examGoal = 'Board Exam',
    this.favoriteSubjects = const [],
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      className: (json['className'] ?? '10').toString(),
      board: (json['board'] ?? 'CBSE').toString(),
      language: (json['language'] ?? 'English').toString(),
      examGoal: (json['examGoal'] ?? 'Board Exam').toString(),
      favoriteSubjects: List<String>.from(json['favoriteSubjects'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'className': className,
        'board': board,
        'language': language,
        'examGoal': examGoal,
        'favoriteSubjects': favoriteSubjects,
      };

  UserPreferences copyWith({
    String? className,
    String? board,
    String? language,
    String? examGoal,
    List<String>? favoriteSubjects,
  }) =>
      UserPreferences(
        className: className ?? this.className,
        board: board ?? this.board,
        language: language ?? this.language,
        examGoal: examGoal ?? this.examGoal,
        favoriteSubjects: favoriteSubjects ?? this.favoriteSubjects,
      );
}

// ─── Study Material ────────────────────────────────────────────────────────────
class StudyMaterial {
  final String id;
  final String title;
  final String subject;
  final String className;
  final String type;
  final String description;
  final String? fileUrl;
  final DateTime? uploadedAt;
  final int? downloadCount;
  final bool isBookmarked;
  final bool isRecentlyViewed;

  const StudyMaterial({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    required this.type,
    required this.description,
    this.fileUrl,
    this.uploadedAt,
    this.downloadCount,
    this.isBookmarked = false,
    this.isRecentlyViewed = false,
  });

  factory StudyMaterial.fromJson(Map<String, dynamic> json) {
    DateTime? parsed;
    try {
      final ts = json['uploadedAt'] ?? json['createdAt'];
      if (ts != null) parsed = DateTime.parse(ts.toString());
    } catch (_) {}

    return StudyMaterial(
      id: (json['id'] ?? json['docId'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      className: (json['className'] ?? json['class'] ?? 'General').toString(),
      type: (json['type'] ?? json['materialType'] ?? 'FILE')
          .toString()
          .toUpperCase(),
      description: (json['description'] ?? '').toString(),
      fileUrl: json['fileUrl']?.toString(),
      uploadedAt: parsed,
      downloadCount: json['downloadCount'] as int?,
    );
  }

  StudyMaterial copyWith({bool? isBookmarked, bool? isRecentlyViewed}) =>
      StudyMaterial(
        id: id,
        title: title,
        subject: subject,
        className: className,
        type: type,
        description: description,
        fileUrl: fileUrl,
        uploadedAt: uploadedAt,
        downloadCount: downloadCount,
        isBookmarked: isBookmarked ?? this.isBookmarked,
        isRecentlyViewed: isRecentlyViewed ?? this.isRecentlyViewed,
      );

  String get typeIcon {
    switch (type.toUpperCase()) {
      case 'PDF':
        return '📄';
      case 'VIDEO':
        return '🎬';
      case 'IMAGE':
        return '🖼️';
      case 'LINK':
        return '🔗';
      default:
        return '📁';
    }
  }

  String get typeLabel {
    switch (type.toUpperCase()) {
      case 'PDF':
        return 'PDF';
      case 'VIDEO':
        return 'Video';
      case 'IMAGE':
        return 'Image';
      case 'LINK':
        return 'Link';
      default:
        return 'File';
    }
  }
}

// ─── User Profile ──────────────────────────────────────────────────────────────
class AppUserProfile {
  final String uid;
  final String email;
  final String name;
  final String? avatarUrl;
  final String? className;
  final String? school;
  final int? studyStreak;
  final int? questionsAttempted;
  final int? materialsViewed;
  final Map<String, dynamic> raw;

  const AppUserProfile({
    required this.uid,
    required this.email,
    required this.name,
    this.avatarUrl,
    this.className,
    this.school,
    this.studyStreak,
    this.questionsAttempted,
    this.materialsViewed,
    required this.raw,
  });

  factory AppUserProfile.fromJson(Map<String, dynamic> json) {
    return AppUserProfile(
      uid: (json['uid'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? json['displayName'] ?? '').toString(),
      avatarUrl:
          json['avatarUrl']?.toString() ?? json['photoURL']?.toString(),
      className: json['className']?.toString() ?? json['class']?.toString(),
      school: json['school']?.toString(),
      studyStreak: json['studyStreak'] as int?,
      questionsAttempted: json['questionsAttempted'] as int?,
      materialsViewed: json['materialsViewed'] as int?,
      raw: json,
    );
  }

  String get initials {
    final parts = name.trim().split(' ').where((w) => w.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  AppUserProfile copyWith({
    String? name,
    String? className,
    String? school,
    int? studyStreak,
  }) =>
      AppUserProfile(
        uid: uid,
        email: email,
        name: name ?? this.name,
        avatarUrl: avatarUrl,
        className: className ?? this.className,
        school: school ?? this.school,
        studyStreak: studyStreak ?? this.studyStreak,
        questionsAttempted: questionsAttempted,
        materialsViewed: materialsViewed,
        raw: raw,
      );
}

// ─── Chat Message ──────────────────────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime timestamp;
  final ChatMessageStatus status;
  final String? subject;
  final String? answerStyle;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.status = ChatMessageStatus.sent,
    this.subject,
    this.answerStyle,
  });

  factory ChatMessage.user(String text, {String? subject, String? answerStyle}) =>
      ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timestamp: DateTime.now(),
        status: ChatMessageStatus.sent,
        subject: subject,
        answerStyle: answerStyle,
      );

  factory ChatMessage.ai(String text, {ChatMessageStatus status = ChatMessageStatus.sent}) =>
      ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        isMe: false,
        timestamp: DateTime.now(),
        status: status,
      );

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final statusRaw = (json['status'] ?? 'sent').toString();
    final parsedStatus = ChatMessageStatus.values.firstWhere(
      (value) => value.name == statusRaw,
      orElse: () => ChatMessageStatus.sent,
    );

    return ChatMessage(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString()).toString(),
      text: (json['text'] ?? '').toString(),
      isMe: json['isMe'] == true,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ?? DateTime.now(),
      status: parsedStatus,
      subject: json['subject']?.toString(),
      answerStyle: json['answerStyle']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isMe': isMe,
        'timestamp': timestamp.toIso8601String(),
        'status': status.name,
        'subject': subject,
        'answerStyle': answerStyle,
      };

  ChatMessage copyWith({
    String? text,
    ChatMessageStatus? status,
    DateTime? timestamp,
  }) =>
      ChatMessage(
        id: id,
        text: text ?? this.text,
        isMe: isMe,
        timestamp: timestamp ?? this.timestamp,
        status: status ?? this.status,
        subject: subject,
        answerStyle: answerStyle,
      );
}

enum ChatMessageStatus { sending, sent, failed, cancelled }

// ─── Chat Session ──────────────────────────────────────────────────────────────
class ChatSession {
  final String id;
  final String title;
  final DateTime lastUpdated;
  final List<ChatMessage> messages;

  const ChatSession({
    required this.id,
    required this.title,
    required this.lastUpdated,
    required this.messages,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] as List?) ?? const [];
    return ChatSession(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'New Chat').toString(),
      lastUpdated: DateTime.tryParse((json['lastUpdated'] ?? '').toString()) ?? DateTime.now(),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'lastUpdated': lastUpdated.toIso8601String(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  ChatSession copyWith({
    String? title,
    DateTime? lastUpdated,
    List<ChatMessage>? messages,
  }) =>
      ChatSession(
        id: id,
        title: title ?? this.title,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        messages: messages ?? this.messages,
      );
}

// ─── Study Group ──────────────────────────────────────────────────────────────
class StudyGroup {
  final String id;
  final String name;
  final String description;
  final String subject;
  final int memberCount;
  final String lastMessage;
  final DateTime? lastActivity;
  final bool isJoined;

  const StudyGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.subject,
    required this.memberCount,
    required this.lastMessage,
    this.lastActivity,
    this.isJoined = false,
  });

  factory StudyGroup.fromJson(Map<String, dynamic> json) {
    DateTime? parsed;
    try {
      if (json['lastActivity'] != null) {
        parsed = DateTime.parse(json['lastActivity'].toString());
      }
    } catch (_) {}

    return StudyGroup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Group').toString(),
      description: (json['description'] ?? '').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      memberCount: (json['memberCount'] ?? json['members'] ?? 0) as int,
      lastMessage: (json['lastMessage'] ?? '').toString(),
      lastActivity: parsed,
      isJoined: json['isJoined'] == true,
    );
  }

  StudyGroup copyWith({bool? isJoined}) => StudyGroup(
        id: id,
        name: name,
        description: description,
        subject: subject,
        memberCount: memberCount,
        lastMessage: lastMessage,
        lastActivity: lastActivity,
        isJoined: isJoined ?? this.isJoined,
      );
}

// ─── Test Paper ────────────────────────────────────────────────────────────────
class TestPaper {
  final String id;
  final String title;
  final String subject;
  final String className;
  final int durationMinutes;
  final int totalMarks;
  final int questionCount;
  final TestDifficulty difficulty;
  final bool isAttempted;
  final int? lastScore;

  const TestPaper({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    required this.durationMinutes,
    required this.totalMarks,
    required this.questionCount,
    required this.difficulty,
    this.isAttempted = false,
    this.lastScore,
  });

  factory TestPaper.fromJson(Map<String, dynamic> json) {
    return TestPaper(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Test').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      className: (json['className'] ?? json['class'] ?? '').toString(),
      durationMinutes: (json['durationMinutes'] ?? 60) as int,
      totalMarks: (json['totalMarks'] ?? 100) as int,
      questionCount: (json['questionCount'] ?? 20) as int,
      difficulty: TestDifficulty.fromString(
          (json['difficulty'] ?? 'medium').toString()),
      isAttempted: json['isAttempted'] == true,
      lastScore: json['lastScore'] as int?,
    );
  }
}

enum TestDifficulty {
  easy,
  medium,
  hard;

  static TestDifficulty fromString(String s) {
    switch (s.toLowerCase()) {
      case 'easy':
        return TestDifficulty.easy;
      case 'hard':
        return TestDifficulty.hard;
      default:
        return TestDifficulty.medium;
    }
  }

  String get label => name[0].toUpperCase() + name.substring(1);
}

// ─── MCQ Question ──────────────────────────────────────────────────────────────
class McqQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String? explanation;
  final String? subject;
  final QuestionDifficulty difficulty;

  const McqQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    this.explanation,
    this.subject,
    this.difficulty = QuestionDifficulty.medium,
  });

  factory McqQuestion.fromJson(Map<String, dynamic> json) {
    return McqQuestion(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      options: List<String>.from(json['options'] ?? []),
      correctAnswerIndex:
          (json['correctAnswerIndex'] ?? json['answer'] ?? 0) as int,
      explanation: json['explanation']?.toString(),
      subject: json['subject']?.toString(),
      difficulty: QuestionDifficulty.fromString(
          (json['difficulty'] ?? 'medium').toString()),
    );
  }
}

enum QuestionDifficulty {
  easy,
  medium,
  hard;

  static QuestionDifficulty fromString(String s) {
    switch (s.toLowerCase()) {
      case 'easy':
        return QuestionDifficulty.easy;
      case 'hard':
        return QuestionDifficulty.hard;
      default:
        return QuestionDifficulty.medium;
    }
  }
}

// ─── MCQ Attempt Result ────────────────────────────────────────────────────────
class McqAttemptResult {
  final int score;
  final int total;
  final Duration timeTaken;
  final List<McqAnswerRecord> answers;

  const McqAttemptResult({
    required this.score,
    required this.total,
    required this.timeTaken,
    required this.answers,
  });

  double get percentage => total > 0 ? (score / total) * 100 : 0;
  bool get isPassed => percentage >= 60;
}

class McqAnswerRecord {
  final McqQuestion question;
  final int? selectedIndex;
  final bool isCorrect;

  const McqAnswerRecord({
    required this.question,
    required this.selectedIndex,
    required this.isCorrect,
  });
}

// ─── App Stats ─────────────────────────────────────────────────────────────────
class AppStats {
  final int studyStreak;
  final int materialsViewed;
  final int questionsAttempted;
  final int groupsJoined;
  final int testsCompleted;
  final double avgScore;

  const AppStats({
    this.studyStreak = 0,
    this.materialsViewed = 0,
    this.questionsAttempted = 0,
    this.groupsJoined = 0,
    this.testsCompleted = 0,
    this.avgScore = 0,
  });
}

// ─── Network Status ────────────────────────────────────────────────────────────
enum NetworkStatus { online, offline, unknown }


// ─── Direct Chat Models ───────────────────────────────────────────────────────
enum DeliveryState { sending, sent, delivered, read, failed }

class DirectMessage {
  final String id;
  final String text;
  final bool isMe;
  final DateTime timestamp;
  final DeliveryState deliveryState;

  const DirectMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timestamp,
    this.deliveryState = DeliveryState.sent,
  });

  factory DirectMessage.fromJson(Map<String, dynamic> json) {
    final rawState = (json['deliveryState'] ?? 'sent').toString();
    return DirectMessage(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString()).toString(),
      text: (json['text'] ?? '').toString(),
      isMe: json['isMe'] == true,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ?? DateTime.now(),
      deliveryState: DeliveryState.values.firstWhere(
        (e) => e.name == rawState,
        orElse: () => DeliveryState.sent,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isMe': isMe,
        'timestamp': timestamp.toIso8601String(),
        'deliveryState': deliveryState.name,
      };

  DirectMessage copyWith({
    String? text,
    DeliveryState? deliveryState,
    DateTime? timestamp,
  }) =>
      DirectMessage(
        id: id,
        text: text ?? this.text,
        isMe: isMe,
        timestamp: timestamp ?? this.timestamp,
        deliveryState: deliveryState ?? this.deliveryState,
      );
}

class DirectChatThread {
  final String id;
  final String peerName;
  final String subject;
  final bool isOnline;
  final int unreadCount;
  final bool isPinned;
  final DateTime updatedAt;
  final List<DirectMessage> messages;

  const DirectChatThread({
    required this.id,
    required this.peerName,
    required this.subject,
    required this.isOnline,
    required this.unreadCount,
    required this.isPinned,
    required this.updatedAt,
    required this.messages,
  });

  factory DirectChatThread.fromJson(Map<String, dynamic> json) {
    final rawMessages = (json['messages'] as List?) ?? const [];
    return DirectChatThread(
      id: (json['id'] ?? '').toString(),
      peerName: (json['peerName'] ?? 'Student').toString(),
      subject: (json['subject'] ?? 'General').toString(),
      isOnline: json['isOnline'] == true,
      unreadCount: (json['unreadCount'] ?? 0) as int,
      isPinned: json['isPinned'] == true,
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ?? DateTime.now(),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(DirectMessage.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'peerName': peerName,
        'subject': subject,
        'isOnline': isOnline,
        'unreadCount': unreadCount,
        'isPinned': isPinned,
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((e) => e.toJson()).toList(),
      };

  String get lastMessage => messages.isNotEmpty ? messages.last.text : 'No messages yet';

  DirectChatThread copyWith({
    bool? isOnline,
    int? unreadCount,
    bool? isPinned,
    DateTime? updatedAt,
    List<DirectMessage>? messages,
  }) =>
      DirectChatThread(
        id: id,
        peerName: peerName,
        subject: subject,
        isOnline: isOnline ?? this.isOnline,
        unreadCount: unreadCount ?? this.unreadCount,
        isPinned: isPinned ?? this.isPinned,
        updatedAt: updatedAt ?? this.updatedAt,
        messages: messages ?? this.messages,
      );
}

// ─── Notifications / Dashboard ────────────────────────────────────────────────
enum AppNotificationType { reminder, achievement, message, insight, system }

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String ctaLabel;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    required this.ctaLabel,
    this.isRead = false,
  });

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? 'system').toString();
    return AppNotificationItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: AppNotificationType.values.firstWhere(
        (e) => e.name == rawType,
        orElse: () => AppNotificationType.system,
      ),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ?? DateTime.now(),
      isRead: json['isRead'] == true,
      ctaLabel: (json['ctaLabel'] ?? 'Open').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
        'ctaLabel': ctaLabel,
      };

  AppNotificationItem copyWith({bool? isRead}) => AppNotificationItem(
        id: id,
        title: title,
        body: body,
        type: type,
        timestamp: timestamp,
        ctaLabel: ctaLabel,
        isRead: isRead ?? this.isRead,
      );
}

class ProgressSnapshot {
  final int weeklyStudyMinutes;
  final int weeklyGoalMinutes;
  final double accuracy;
  final String strongestSubject;
  final String weakestSubject;
  final int revisionDueCount;

  const ProgressSnapshot({
    required this.weeklyStudyMinutes,
    required this.weeklyGoalMinutes,
    required this.accuracy,
    required this.strongestSubject,
    required this.weakestSubject,
    required this.revisionDueCount,
  });

  factory ProgressSnapshot.fromJson(Map<String, dynamic> json) => ProgressSnapshot(
        weeklyStudyMinutes: (json['weeklyStudyMinutes'] ?? 0) as int,
        weeklyGoalMinutes: (json['weeklyGoalMinutes'] ?? 0) as int,
        accuracy: ((json['accuracy'] ?? 0) as num).toDouble(),
        strongestSubject: (json['strongestSubject'] ?? 'Mathematics').toString(),
        weakestSubject: (json['weakestSubject'] ?? 'Physics').toString(),
        revisionDueCount: (json['revisionDueCount'] ?? 0) as int,
      );

  Map<String, dynamic> toJson() => {
        'weeklyStudyMinutes': weeklyStudyMinutes,
        'weeklyGoalMinutes': weeklyGoalMinutes,
        'accuracy': accuracy,
        'strongestSubject': strongestSubject,
        'weakestSubject': weakestSubject,
        'revisionDueCount': revisionDueCount,
      };
}

class AppPermissionStatus {
  final bool notifications;
  final bool contacts;
  final bool microphone;
  final bool camera;
  final bool media;

  const AppPermissionStatus({
    this.notifications = false,
    this.contacts = false,
    this.microphone = false,
    this.camera = false,
    this.media = false,
  });

  factory AppPermissionStatus.fromJson(Map<String, dynamic> json) => AppPermissionStatus(
        notifications: json['notifications'] == true,
        contacts: json['contacts'] == true,
        microphone: json['microphone'] == true,
        camera: json['camera'] == true,
        media: json['media'] == true,
      );

  Map<String, dynamic> toJson() => {
        'notifications': notifications,
        'contacts': contacts,
        'microphone': microphone,
        'camera': camera,
        'media': media,
      };

  AppPermissionStatus copyWith({
    bool? notifications,
    bool? contacts,
    bool? microphone,
    bool? camera,
    bool? media,
  }) => AppPermissionStatus(
        notifications: notifications ?? this.notifications,
        contacts: contacts ?? this.contacts,
        microphone: microphone ?? this.microphone,
        camera: camera ?? this.camera,
        media: media ?? this.media,
      );
}
