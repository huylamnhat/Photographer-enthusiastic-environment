class CommunityPostModel {
  final String postId;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final String authorBadge;
  final String title;
  final String content;
  final String category;
  final String imageUrl;
  int likesCount;
  bool isLiked;
  int commentsCount;
  final String createdAt;
  final List<CommentModel> comments;

  CommunityPostModel({
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.authorBadge,
    required this.title,
    required this.content,
    required this.category,
    required this.imageUrl,
    required this.likesCount,
    this.isLiked = false,
    required this.commentsCount,
    required this.createdAt,
    this.comments = const [],
  });

  factory CommunityPostModel.fromJson(Map<String, dynamic> json) {
    return CommunityPostModel(
      postId: json['post_id'] ?? '',
      authorId: json['author_id'] ?? '',
      authorName: json['author_name'] ?? 'Tác giả',
      authorAvatar: json['author_avatar'] ?? '',
      authorBadge: json['author_badge'] ?? 'Thành viên',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? 'Thảo luận',
      imageUrl: json['image_url'] ?? '',
      likesCount: json['likes_count'] ?? 0,
      isLiked: json['is_liked'] == true,
      commentsCount: json['comments_count'] ?? 0,
      createdAt: json['created_at'] ?? '',
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => CommentModel.fromJson(c))
              .toList() ??
          [],
    );
  }
}

class CommentModel {
  final String commentId;
  final String userName;
  final String avatarUrl;
  final String content;
  final String createdAt;

  CommentModel({
    required this.commentId,
    required this.userName,
    required this.avatarUrl,
    required this.content,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      commentId: json['comment_id'] ?? '',
      userName: json['user_name'] ?? 'Người dùng',
      avatarUrl: json['avatar_url'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class EventRegistrationModel {
  final String registrationId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String status;
  final String registeredAt;

  EventRegistrationModel({
    required this.registrationId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.status,
    required this.registeredAt,
  });

  factory EventRegistrationModel.fromJson(Map<String, dynamic> json) {
    return EventRegistrationModel(
      registrationId: (json['registration_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      fullName: (json['full_name'] ?? 'Thành viên MiniLab').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      avatarUrl: (json['avatar_url'] ?? '').toString(),
      status: (json['status'] ?? 'REGISTERED').toString(),
      registeredAt: (json['registered_at'] ?? '').toString(),
    );
  }
}

class EventModel {
  final String eventId;
  final String hostId;
  final String organizerName;
  final String type;
  final String title;
  final String date;
  final String location;
  int registeredCount;
  final int maxSlots;
  final String fee;
  final String coverImage;
  final String description;
  bool isRegistered;
  final bool isHost;
  final bool canViewRegistrations;
  List<EventRegistrationModel> registrations;

  EventModel({
    required this.eventId,
    this.hostId = '',
    required this.organizerName,
    this.type = 'PHOTOWALK',
    required this.title,
    required this.date,
    required this.location,
    required this.registeredCount,
    required this.maxSlots,
    required this.fee,
    required this.coverImage,
    required this.description,
    required this.isRegistered,
    this.isHost = false,
    this.canViewRegistrations = false,
    this.registrations = const [],
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final rawFee = json['fee'];
    final feeStr = (rawFee == null || rawFee == 0 || rawFee == '0')
        ? 'MIỄN PHÍ'
        : (rawFee is num ? '${rawFee.toInt()}đ / người' : rawFee.toString());
    final regList = (json['registrations'] as List<dynamic>?)
            ?.map((r) => EventRegistrationModel.fromJson(Map<String, dynamic>.from(r as Map)))
            .toList() ??
        [];
    final rawRegistered = json['registered_count'] ?? json['current_participants'] ?? regList.length;
    final rawMax = json['max_slots'] ?? json['max_participants'] ?? 30;
    final hostFlag = json['is_host'] == true;
    return EventModel(
      eventId: (json['event_id'] ?? '').toString(),
      hostId: (json['host_id'] ?? '').toString(),
      organizerName: (json['organizer_name'] ?? json['host_name'] ?? '').toString(),
      type: (json['type'] ?? 'PHOTOWALK').toString(),
      title: (json['title'] ?? '').toString(),
      date: (json['date'] ?? '').toString().split('T').first,
      location: (json['location'] ?? '').toString(),
      registeredCount: (rawRegistered is num) ? rawRegistered.toInt() : int.tryParse('$rawRegistered') ?? 0,
      maxSlots: (rawMax is num) ? rawMax.toInt() : int.tryParse('$rawMax') ?? 30,
      fee: feeStr,
      coverImage: (json['cover_image'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      isRegistered: json['is_registered'] == true,
      isHost: hostFlag,
      canViewRegistrations: json['can_view_registrations'] == true || hostFlag,
      registrations: regList,
    );
  }
}

